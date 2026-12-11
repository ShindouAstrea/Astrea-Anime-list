import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/list/list_sync_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeMalApi api;
  late DateTime now;
  late ListSyncService sync;
  late MyListRepository repo;

  setUp(() {
    db = memoryDatabase();
    now = DateTime.utc(2026, 12, 11, 12);
    api = FakeMalApi(serverClock: () => now);
    sync = ListSyncService(db, api, clock: () => now);
    repo = MyListRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  void remote(int id, ListStatus s, DateTime updatedAt, {int episodes = 0}) =>
      api.remoteList[id] = (anime: anime(id), status: status(s, updatedAt, episodes: episodes));

  test('la primera sincronización trae toda la lista', () async {
    remote(1, ListStatus.watching, now.subtract(const Duration(days: 2)), episodes: 3);
    remote(2, ListStatus.completed, now.subtract(const Duration(days: 1)), episodes: 12);

    final result = await sync.sync();

    expect(result.full, isTrue);
    expect(result.pulled, 2);
    final entry = await db.entry(1);
    expect(entry!.status, ListStatus.watching);
    expect(entry.episodesWatched, 3);
    expect(entry.pendingSync, isFalse);
  });

  test('la sincronización incremental se detiene en lo ya sincronizado', () async {
    for (var i = 1; i <= 150; i++) {
      remote(i, ListStatus.completed, now.subtract(Duration(days: 200 - i)));
    }
    await sync.sync();
    api.calls.clear();

    now = now.add(const Duration(hours: 1));
    remote(7, ListStatus.dropped, now);

    final result = await sync.sync();

    expect(result.full, isFalse);
    expect(result.pulled, 1);
    expect(api.calls, ['list:0']); // una sola petición aunque la lista tenga 150
    expect((await db.entry(7))!.status, ListStatus.dropped);
  });

  test('los cambios locales se envían a MAL', () async {
    remote(1, ListStatus.watching, now.subtract(const Duration(days: 1)), episodes: 3);
    await sync.sync();

    now = now.add(const Duration(minutes: 5));
    await repo.incrementEpisode(1);
    await repo.add(anime(99));
    expect((await db.entry(1))!.pendingSync, isTrue);

    final result = await sync.sync();

    expect(result.pushed, 2);
    expect(api.remoteList[1]!.status.episodesWatched, 4);
    expect(api.remoteList[99]!.status.status, ListStatus.planToWatch);
    expect(await db.pendingEntries(), isEmpty);
  });

  test('si hay conflicto gana el cambio más reciente', () async {
    remote(1, ListStatus.watching, now.subtract(const Duration(days: 1)), episodes: 3);
    remote(2, ListStatus.watching, now.subtract(const Duration(days: 1)), episodes: 3);
    await sync.sync();

    // Anime 1: editado en el teléfono DESPUÉS que en la web → gana el teléfono.
    remote(1, ListStatus.onHold, now.add(const Duration(minutes: 1)));
    now = now.add(const Duration(minutes: 2));
    await repo.update(1, episodesWatched: 5);

    // Anime 2: editado en el teléfono ANTES que en la web → gana la web.
    await repo.update(2, episodesWatched: 9);
    remote(2, ListStatus.completed, now.add(const Duration(minutes: 1)), episodes: 12);

    now = now.add(const Duration(minutes: 3));
    await sync.sync();

    expect(api.remoteList[1]!.status.status, ListStatus.watching);
    expect(api.remoteList[1]!.status.episodesWatched, 5);
    final second = await db.entry(2);
    expect(second!.status, ListStatus.completed);
    expect(second.pendingSync, isFalse);
  });

  test('quitar de la lista borra en MAL', () async {
    remote(1, ListStatus.watching, now.subtract(const Duration(days: 1)));
    await sync.sync();

    await repo.remove(1);
    expect(await db.listAnimeIds(), isEmpty); // desaparece al instante

    await sync.sync();
    expect(api.calls, contains('delete:1'));
    expect(await db.entry(1), isNull);
    expect(api.remoteList, isEmpty);
  });

  test('la sincronización completa detecta lo borrado desde la web', () async {
    remote(1, ListStatus.watching, now.subtract(const Duration(days: 1)));
    remote(2, ListStatus.watching, now.subtract(const Duration(days: 1)));
    await sync.sync();
    await repo.add(anime(3)); // agregado en el teléfono, sin enviar todavía

    api.remoteList.remove(2);
    now = now.add(const Duration(days: 8));
    final result = await sync.sync();

    expect(result.full, isTrue);
    expect(result.removed, 1);
    expect(await db.entry(2), isNull);
    expect(api.remoteList.keys, containsAll([1, 3]));
  });

  test('en modo local los cambios quedan pendientes para cuando conectes la cuenta', () async {
    await repo.add(anime(5, episodes: 2));
    await repo.incrementEpisode(5);
    await repo.incrementEpisode(5);

    final entry = await db.entry(5);
    expect(entry!.status, ListStatus.completed); // último episodio → Completado
    expect(entry.pendingSync, isTrue);

    await sync.sync();
    expect(api.remoteList[5]!.status.status, ListStatus.completed);
  });

  test('la sincronización completa actualiza las pantallas una vez por página, no una por anime', () async {
    for (var i = 1; i <= 300; i++) {
      remote(i, ListStatus.completed, now.subtract(Duration(days: i)));
    }
    var updates = -1; // la primera emisión es el estado inicial
    final subscription = db.watchList(ListStatus.completed).listen((_) => updates++);
    addTearDown(subscription.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    await sync.sync();
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(await db.listAnimeIds(), hasLength(300));
    // Antes eran dos por anime (600), lo que hacía parpadear la app.
    expect(updates, 1);
  });

  test('lo quitado de tu lista sigue en la temporada, como no agregado', () async {
    final season = AnimeSeason(2026, Season.fall);
    await db.upsertAnimes([anime(1, season: season)]);
    await repo.addById(1);
    expect((await db.watchSeason(season).first).single.entry, isNotNull);

    await repo.remove(1); // queda pendiente de borrar en MAL
    final items = await db.watchSeason(season).first;
    expect(items.single.anime.id, 1);
    expect(items.single.entry, isNull);
  });
}
