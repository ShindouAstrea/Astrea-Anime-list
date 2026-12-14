import 'dart:convert';
import 'dart:io';

import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_api.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/notifications/airing_schedule.dart';
import 'package:astrea_animelist/features/notifications/announcement_notifications.dart';
import 'package:astrea_animelist/features/notifications/episode_alerts.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Carga Roboto y los íconos de Material desde el SDK de Flutter, para que
/// las pruebas de diseño midan el texto como en el teléfono. Sin esto, las
/// pruebas usan una fuente de bloques bastante más ancha. Devuelve false si
/// no encuentra el SDK.
Future<bool> loadRealFonts(WidgetTester tester) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return false;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  if (!File('$dir/roboto-regular.ttf').existsSync()) return false;

  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(File('$dir/$file').readAsBytes().then((bytes) => ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await tester.runAsync(() async {
    await load('Roboto', ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']);
    await load('MaterialIcons', ['materialicons-regular.otf']);
  });
  return true;
}

/// Simula un teléfono de [width] dp de ancho con el texto agrandado en
/// [textScale] (ajuste de accesibilidad).
void setPhoneSize(WidgetTester tester, {required double width, double height = 780, double textScale = 1}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// SQLite en memoria. Los streams se cierran de forma síncrona para que no
/// queden timers pendientes en las pruebas de widgets (tiempo simulado).
/// Respuesta de AniList con esas plataformas de streaming (más un enlace que
/// no es de streaming, que la app ignora).
String aniListLinksJson(List<(String site, String url)> links) => jsonEncode({
  'data': {
    'Media': {
      'externalLinks': [
        {'site': 'Twitter', 'url': 'https://twitter.com/anime', 'type': 'SOCIAL', 'language': 'Japanese'},
        for (final (site, url) in links) {'site': site, 'url': url, 'type': 'STREAMING', 'language': null},
      ],
    },
  },
});

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
}

MalAnime anime(
  int id, {
  AnimeSeason? season,
  String mediaType = 'tv',
  int? episodes = 12,
  List<RelatedAnime> related = const [],
}) => MalAnime(
  id: id,
  title: 'Anime $id',
  mediaType: mediaType,
  numEpisodes: episodes,
  startSeason: season,
  status: AiringStatus.notYetAired,
  related: related,
);

/// Ficha completa tal como la entrega `GET /anime/{id}`, sin imágenes (las
/// pruebas no tienen red).
Map<String, dynamic> detailsJson(
  int id, {
  String? title,
  AnimeSeason? season,
  String mediaType = 'tv',
  int episodes = 28,
  String status = 'currently_airing',
  double mean = 9.3,
  String synopsis = 'Tras derrotar al Rey Demonio, la maga elfa Frieren recorre el mundo.',
  List<String> genres = const ['Adventure', 'Drama', 'Fantasy'],
  List<(int, String, String)> related = const [],
}) => {
  'id': id,
  'title': title ?? 'Anime $id',
  'alternative_titles': {'synonyms': <String>[], 'en': 'Frieren: Beyond Journey\'s End', 'ja': '葬送のフリーレン'},
  'media_type': mediaType,
  'status': status,
  'num_episodes': episodes,
  if (season != null) 'start_season': {'year': season.year, 'season': season.season.apiValue},
  'start_date': '2023-09-29',
  'end_date': '2024-03-22',
  'mean': mean,
  'rank': 1,
  'popularity': 142,
  'num_list_users': 1234567,
  'synopsis': '$synopsis\n\n[Written by MAL Rewrite]',
  'genres': [
    for (final (i, genre) in genres.indexed) {'id': i, 'name': genre},
  ],
  'studios': [
    {'id': 11, 'name': 'Madhouse'},
  ],
  'source': 'manga',
  'rating': 'pg_13',
  'average_episode_duration': 1475,
  'broadcast': {'day_of_the_week': 'friday', 'start_time': '23:00'},
  'related_anime': [
    for (final (relatedId, relatedTitle, type) in related)
      {
        'node': {'id': relatedId, 'title': relatedTitle},
        'relation_type': type,
      },
  ],
};

MyListStatus status(ListStatus status, DateTime updatedAt, {int episodes = 0, int score = 0}) =>
    MyListStatus(status: status, updatedAt: updatedAt.toUtc(), episodesWatched: episodes, score: score);

/// API de MAL falsa, en memoria.
class FakeMalApi implements MalApi {
  FakeMalApi({DateTime Function()? serverClock}) : serverClock = serverClock ?? DateTime.now;

  final DateTime Function() serverClock;

  /// Tu lista en MAL.
  final Map<int, MalListItem> remoteList = {};
  final Map<AnimeSeason, List<MalAnime>> seasons = {};
  final List<MalAnime> upcoming = [];
  final Map<int, MalAnime> detailsById = {};

  final List<String> calls = [];

  @override
  Future<MalPage<MalListItem>> myAnimeList({int limit = 100, int offset = 0}) async {
    calls.add('list:$offset');
    final sorted = remoteList.values.toList()..sort((a, b) => b.status.updatedAt.compareTo(a.status.updatedAt));
    return MalPage(sorted.skip(offset).take(limit).toList(), hasNext: offset + limit < sorted.length);
  }

  @override
  Future<MyListStatus> updateMyListStatus(
    int animeId, {
    required ListStatus status,
    required int score,
    required int episodesWatched,
    required bool isRewatching,
  }) async {
    calls.add('patch:$animeId');
    final result = MyListStatus(
      status: status,
      score: score,
      episodesWatched: episodesWatched,
      isRewatching: isRewatching,
      updatedAt: serverClock().toUtc(),
    );
    remoteList[animeId] = (anime: remoteList[animeId]?.anime ?? anime(animeId), status: result);
    return result;
  }

  @override
  Future<void> deleteMyListStatus(int animeId) async {
    calls.add('delete:$animeId');
    remoteList.remove(animeId);
  }

  @override
  Future<MalPage<MalAnime>> seasonal(AnimeSeason season, {int limit = 500, int offset = 0}) async {
    calls.add('season:$season');
    return MalPage((seasons[season] ?? const []).skip(offset).take(limit).toList(), hasNext: false);
  }

  @override
  Future<MalPage<MalAnime>> ranking(String type, {int limit = 500, int offset = 0}) async {
    calls.add('ranking:$type:$offset');
    return MalPage(upcoming.skip(offset).take(limit).toList(), hasNext: offset + limit < upcoming.length);
  }

  @override
  Future<MalAnime> details(int animeId, {bool withRelated = false}) async {
    calls.add('details:$animeId');
    return detailsById[animeId] ?? anime(animeId);
  }

  /// Fichas completas, en el JSON que entrega MAL (ver [detailsJson]).
  final Map<int, Map<String, dynamic>> fullDetailsById = {};

  @override
  Future<MalAnimeDetails> fullDetails(int animeId) async {
    calls.add('fullDetails:$animeId');
    final json = fullDetailsById[animeId];
    if (json == null) throw MalApiException(404, 'not_found');
    return MalAnimeDetails.fromJson(json);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Notificaciones falsas: guarda lo que se habría mostrado.
class FakeNotifier implements Notifier {
  bool grantPermission = true;
  final List<NotificationContent> shown = [];

  @override
  Future<bool> requestPermission() async => grantPermission;

  @override
  Future<void> show(NotificationContent content) async => shown.add(content);
}

/// Notificaciones de episodios falsas. Como en Android, lo programado queda
/// pendiente hasta su hora ([deliverUntil]) y mostrar una no cancela la
/// programada con el mismo id.
class FakeEpisodeNotifier implements EpisodeNotifier {
  bool grantPermission = true;
  final Map<int, EpisodeAlert> scheduled = {};
  final List<EpisodeAlert> shown = [];
  int scheduleCalls = 0;

  @override
  Future<bool> requestPermission() async => grantPermission;

  @override
  Future<List<({int id, String? payload})>> pendingAlerts() async => [
    for (final alert in scheduled.values) (id: alert.id, payload: alert.payload),
  ];

  @override
  Future<void> scheduleAlert(EpisodeAlert alert) async {
    scheduleCalls++;
    scheduled[alert.id] = alert;
  }

  @override
  Future<void> showAlert(EpisodeAlert alert) async => shown.add(alert);

  @override
  Future<void> cancelAlert(int id) async => scheduled.remove(id);

  /// Muestra lo programado hasta [now].
  void deliverUntil(DateTime now) {
    final due = scheduled.values.where((alert) => !alert.at.isAfter(now)).toList();
    for (final alert in due) {
      scheduled.remove(alert.id);
      shown.add(alert);
    }
  }
}

/// AniList falso para el calendario: responde con lo que hay en [media] para
/// los IDs de MAL que se le piden.
class FakeAniListSchedule {
  final Map<int, Map<String, dynamic>> media = {};
  int requests = 0;

  /// Si no es null, AniList responde con este error.
  int? failWith;

  void set(int malId, {String status = 'RELEASING', int? episodes = 12, List<(int, DateTime)> upcoming = const []}) =>
      media[malId] = {
        'idMal': malId,
        'status': status,
        'episodes': episodes,
        'airingSchedule': {
          'nodes': [
            for (final (episode, at) in upcoming) {'episode': episode, 'airingAt': at.millisecondsSinceEpoch ~/ 1000},
          ],
        },
      };

  AiringScheduleClient client() => AiringScheduleClient(
    client: MockClient((request) async {
      requests++;
      if (failWith case final status?) return http.Response('error', status);
      final ids = (jsonDecode(request.body) as Map<String, dynamic>)['variables']['ids'] as List<dynamic>;
      return http.Response(
        jsonEncode({
          'data': {
            'Page': {
              'media': [for (final id in ids) ?media[id]],
            },
          },
        }),
        200,
      );
    }),
  );
}

class FakeScheduler implements BackgroundScheduler {
  bool scheduled = false;

  @override
  bool get isSupported => true;

  @override
  Future<void> schedule() async => scheduled = true;

  @override
  Future<void> cancel() async => scheduled = false;
}
