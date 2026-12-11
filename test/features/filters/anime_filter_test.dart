import 'dart:convert';

import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/features/details/streaming_links.dart';
import 'package:astrea_animelist/features/filters/anime_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers.dart';

AnimeRow row(
  String title, {
  double? mean,
  int? members,
  String? startDate,
  String type = 'tv',
  List<String> genres = const [],
}) => AnimeRow(
  id: title.hashCode,
  title: title,
  mediaType: type,
  mean: mean,
  members: members,
  startDate: startDate,
  genres: genres,
  fetchedAt: DateTime(2026),
);

void main() {
  final frieren = row('Frieren', mean: 9.3, members: 1200000, startDate: '2023-09-29', genres: ['Adventure', 'Fantasy']);
  final kusuriya = row('Kusuriya', mean: 8.9, members: 900000, startDate: '2023-10-22', genres: ['Drama', 'Mystery']);
  final spyFamily = row('Spy x Family', mean: 8.5, members: 2000000, startDate: '2022-04-09', genres: ['Action', 'Comedy']);
  final movie = row('Kimi no Na wa', mean: 8.8, type: 'movie', startDate: '2016-08-26', genres: ['Drama', 'Romance']);
  final unknown = row('Sin nota', genres: ['Comedy']);
  final all = [kusuriya, unknown, frieren, spyFamily, movie];

  List<String> titles(AnimeFilter filter) => [for (final a in filter.apply(all, anime: (a) => a)) a.title];

  test('por nota MAL, de mayor a menor; sin nota al final', () {
    expect(titles(const AnimeFilter(sort: AnimeSort.score)), [
      'Frieren',
      'Kusuriya',
      'Kimi no Na wa',
      'Spy x Family',
      'Sin nota',
    ]);
  });

  test('popularidad, estreno y título', () {
    expect(titles(const AnimeFilter(sort: AnimeSort.popularity)).first, 'Spy x Family');
    expect(titles(const AnimeFilter(sort: AnimeSort.newest)).take(2), ['Kusuriya', 'Frieren']);
    expect(titles(const AnimeFilter(sort: AnimeSort.title)).first, 'Frieren');
  });

  test('"Actividad reciente" respeta el orden original', () {
    expect(titles(const AnimeFilter(sort: AnimeSort.recent)), [for (final a in all) a.title]);
  });

  test('con varios géneros deben tenerlos todos', () {
    expect(titles(const AnimeFilter(sort: AnimeSort.score, genres: {'Drama'})), ['Kusuriya', 'Kimi no Na wa']);
    expect(titles(const AnimeFilter(sort: AnimeSort.score, genres: {'Drama', 'Romance'})), ['Kimi no Na wa']);
  });

  test('tipo y nota mínima', () {
    expect(titles(const AnimeFilter(sort: AnimeSort.score, mediaTypes: {'movie'})), ['Kimi no Na wa']);
    expect(titles(const AnimeFilter(sort: AnimeSort.score, minScore: 9)), ['Frieren']);
  });

  test('mi nota usa la nota de tu lista', () {
    final scores = {kusuriya.title: 10, frieren.title: 7};
    final sorted = const AnimeFilter(
      sort: AnimeSort.myScore,
    ).apply(all, anime: (a) => a, myScore: (a) => scores[a.title] ?? 0);
    expect(sorted.take(2).map((a) => a.title), ['Kusuriya', 'Frieren']);
  });

  test('el orden elegido se recuerda; los filtros no', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final controller = AnimeFilterController(sorts: const [AnimeSort.recent, AnimeSort.score], storageKey: 'k', db: db);
    expect(controller.isCustomized, isFalse);
    controller.update(const AnimeFilter(sort: AnimeSort.score, genres: {'Drama'}));
    expect(controller.isCustomized, isTrue);
    await pumpEventQueue();

    final restored = AnimeFilterController(sorts: const [AnimeSort.recent, AnimeSort.score], storageKey: 'k', db: db);
    await restored.restore();
    expect(restored.value, const AnimeFilter(sort: AnimeSort.score));
  });

  group('Dónde verlo', () {
    test('lo pide a AniList con el id de MAL, lo guarda y sin conexión muestra lo último que supo', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      var online = true;
      final requested = <Object?>[];
      var now = DateTime.utc(2026, 12, 1);
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, StreamingLinksService.endpoint);
        requested.add((jsonDecode(request.body) as Map<String, dynamic>)['variables']);
        if (!online) throw http.ClientException('sin conexión');
        return http.Response(aniListLinksJson([('Crunchyroll', 'https://www.crunchyroll.com/series/x')]), 200);
      });
      final service = StreamingLinksService(db, client: client, clock: () => now);

      // Solo los de streaming (no redes sociales).
      final links = await service.forAnime(52991);
      expect(links, [(name: 'Crunchyroll', url: 'https://www.crunchyroll.com/series/x')]);
      await service.forAnime(52991);
      expect(requested, [
        {'idMal': 52991},
      ]); // la segunda vez, desde la caché

      online = false;
      now = now.add(const Duration(days: 8));
      expect((await service.forAnime(52991)).single.name, 'Crunchyroll');
      expect(() => service.forAnime(1), throwsA(isA<http.ClientException>()));
    });

    test('si AniList no tiene el anime no hay plataformas; si no, las principales primero y sin repetir nombres', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final client = MockClient((request) async {
        final id = (jsonDecode(request.body) as Map<String, dynamic>)['variables']['idMal'];
        if (id == 1) return http.Response('{"errors": [{"message": "Not Found.", "status": 404}], "data": {"Media": null}}', 404);
        return http.Response(
          jsonEncode({
            'data': {
              'Media': {
                'externalLinks': [
                  {'site': 'Hulu', 'url': 'http://hulu/x', 'type': 'STREAMING', 'language': null},
                  {'site': 'Funimation', 'url': 'https://fun', 'type': 'STREAMING', 'language': null},
                  {'site': 'YouTube', 'url': 'https://yt/jp', 'type': 'STREAMING', 'language': null},
                  {'site': 'YouTube', 'url': 'https://yt/en', 'type': 'STREAMING', 'language': null},
                  {'site': 'Twitter', 'url': 'https://tw', 'type': 'SOCIAL', 'language': null},
                  {'site': 'Crunchyroll', 'url': 'https://cr/en', 'type': 'STREAMING', 'language': 'English'},
                  {'site': 'Crunchyroll', 'url': 'https://cr/es', 'type': 'STREAMING', 'language': 'Spanish'},
                  {'site': 'Netflix', 'url': 'https://nf', 'type': 'STREAMING', 'language': null},
                  {'site': 'Netflix', 'url': 'https://nf', 'type': 'STREAMING', 'language': null},
                ],
              },
            },
          }),
          200,
        );
      });
      final service = StreamingLinksService(db, client: client);

      expect(await service.forAnime(1), isEmpty);
      final links = await service.forAnime(2);
      expect([for (final link in links) link.name], [
        'Crunchyroll (English)',
        'Crunchyroll (Spanish)',
        'Netflix',
        'YouTube',
        'YouTube 2',
        'Hulu', // las demás, al final; Funimation ya cerró
      ]);
      expect(links.last.url, 'https://hulu/x'); // las apps reconocen mejor https
    });

    test('si la ficha se arma dos veces mientras consulta, pide una sola vez', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      var requests = 0;
      final client = MockClient((_) async {
        requests++;
        return http.Response(aniListLinksJson([('Netflix', 'https://nf')]), 200);
      });
      final service = StreamingLinksService(db, client: client);

      final results = await Future.wait([service.forAnime(5), service.forAnime(5)]);
      expect(requests, 1);
      expect(results.first.single.name, 'Netflix');
    });
  });
}
