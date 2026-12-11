import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_api.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';

/// SQLite en memoria. Los streams se cierran de forma síncrona para que no
/// queden timers pendientes en las pruebas de widgets (tiempo simulado).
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

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
