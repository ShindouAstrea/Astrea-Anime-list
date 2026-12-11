import 'dart:io';

import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/features/details/anime_details_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeMalApi api;
  var now = DateTime.utc(2026, 12, 1);

  setUp(() {
    db = memoryDatabase();
    api = FakeMalApi()..fullDetailsById[7] = detailsJson(7, title: 'Frieren', mean: 9.31);
    now = DateTime.utc(2026, 12, 1);
  });

  tearDown(() => db.close());

  test('descarga la ficha, la guarda y actualiza los datos básicos', () async {
    await db.upsertAnimes([anime(7)]);
    final service = AnimeDetailsService(db, api, clock: () => now);

    final details = await service.fetch(7);
    expect(details.genres, contains('Fantasy'));

    final row = await db.anime(7);
    expect(row!.title, 'Frieren');
    expect(row.mean, 9.31);

    final cached = await service.cached(7);
    expect(cached!.details.synopsis, details.synopsis);
    expect(service.isStale(cached), isFalse);

    now = now.add(const Duration(days: 4));
    expect(service.isStale(cached), isTrue);
  });

  test('sin Client ID solo muestra lo guardado', () async {
    await AnimeDetailsService(db, api).fetch(7);
    final offline = AnimeDetailsService(db, null);

    expect(offline.canFetch, isFalse);
    expect((await offline.cached(7))!.details.anime.title, 'Frieren');
    expect(await offline.cached(8), isNull);
    expect(() => offline.fetch(8), throwsStateError);
  });

  test('una ficha guardada con otro formato se ignora', () async {
    await db.saveAnimeDetails(7, '{"id": "no es un número"}', now);
    expect(await AnimeDetailsService(db, api).cached(7), isNull);
  });

  test('agregar como Completado marca todos los episodios', () async {
    await db.upsertAnimes([anime(7, episodes: 28)]);
    await MyListRepository(db).addById(7, status: ListStatus.completed);
    expect((await db.entry(7))!.episodesWatched, 28);
  });

  test('una base de la versión 1 se actualiza sin perder datos', () async {
    final dir = Directory.systemTemp.createTempSync('astrea_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/astrea.sqlite');

    // Base con el esquema de la versión 1: sin la caché de fichas ni los
    // géneros y la popularidad de cada anime.
    final v1 = AppDatabase(NativeDatabase(file));
    await v1.upsertAnimes([anime(7)]);
    await v1.setDate('list.lastFullSync', now);
    await v1.setDate('season.2026.fall', now);
    await v1.setValue('ui.themeMode', 'dark');
    await v1.customStatement('DROP TABLE anime_details_cache');
    await v1.customStatement('ALTER TABLE animes DROP COLUMN genres');
    await v1.customStatement('ALTER TABLE animes DROP COLUMN members');
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    try {
      expect((await upgraded.anime(7))!.genres, isEmpty);
      await upgraded.saveAnimeDetails(7, '{}', now);
      expect(await upgraded.animeDetails(7), isNotNull);

      // Se fuerza a bajar de nuevo lista y temporadas para llenar los géneros.
      expect(await upgraded.getValue('list.lastFullSync'), isNull);
      expect(await upgraded.getValue('season.2026.fall'), isNull);
      expect(await upgraded.getValue('ui.themeMode'), 'dark');
    } finally {
      await upgraded.close();
    }
  });
}
