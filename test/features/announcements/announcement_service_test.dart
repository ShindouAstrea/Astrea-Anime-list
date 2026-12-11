import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/announcements/announcement_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  const fall2026 = AnimeSeason(2026, Season.fall);
  const winter2027 = AnimeSeason(2027, Season.winter);
  const spring2027 = AnimeSeason(2027, Season.spring);

  late AppDatabase db;
  late FakeMalApi api;
  late DateTime now;
  late AnnouncementService service;

  setUp(() {
    db = memoryDatabase();
    now = DateTime.utc(2026, 12, 11, 12);
    api = FakeMalApi()
      ..seasons[fall2026] = [anime(1, season: fall2026)]
      ..seasons[winter2027] = [anime(2, season: winter2027)]
      ..upcoming.addAll([anime(2, season: winter2027), anime(3)]);
    service = AnnouncementService(db, api, clock: () => now);
  });

  tearDown(() => db.close());

  Future<List<AnnouncementItem>> announcements() => db.watchAnnouncements().first;

  Future<AnnouncementRefreshResult> refreshLater() {
    now = now.add(const Duration(days: 1));
    return service.refresh();
  }

  test('la primera revisión solo guarda el estado inicial', () async {
    final result = await service.refresh();

    expect(result.baseline, isTrue);
    expect(result.checked, 3);
    expect(await announcements(), isEmpty);
    expect(api.calls, ['season:Otoño 2026', 'season:Invierno 2027', 'ranking:upcoming:0']);
  });

  test('avisa de animes nuevos', () async {
    await service.refresh();
    api.upcoming.add(anime(4, season: spring2027));

    final result = await refreshLater();

    expect(result.newAnime, 1);
    final [item] = await announcements();
    expect(item.announcement.kind, AnnouncementKind.newAnime);
    expect(item.anime.id, 4);
    expect(item.announcement.detail, 'Primavera 2027');
  });

  test('avisa cuando sale una secuela de algo de tu lista', () async {
    await service.refresh();
    await MyListRepository(db).add(anime(1));
    api.upcoming.add(anime(5));
    api.detailsById[5] = anime(5, related: [const RelatedAnime(id: 1, title: 'Anime 1', relationType: 'prequel')]);

    final result = await refreshLater();

    expect(result.sequels, 1);
    final [item] = await announcements();
    expect(item.announcement.kind, AnnouncementKind.sequel);
    expect(item.related!.id, 1);
  });

  test('avisa cuando se confirma o cambia la temporada de estreno', () async {
    await service.refresh();
    api.upcoming
      ..[0] = anime(2, season: spring2027) // se atrasó
      ..[1] = anime(3, season: winter2027); // recién confirmado
    api.seasons[winter2027] = [anime(3, season: winter2027)];

    final result = await refreshLater();

    expect(result.releaseDates, 2);
    final details = {for (final a in await announcements()) a.anime.id: a.announcement.detail};
    expect(details, {2: 'Invierno 2027 → Primavera 2027', 3: 'Invierno 2027'});
  });

  test('no repite avisos ni revisa más de lo necesario', () async {
    await service.refresh();
    api.upcoming.add(anime(4));
    await refreshLater();
    await refreshLater();
    expect(await announcements(), hasLength(1));

    api.calls.clear();
    now = now.add(const Duration(hours: 1));
    expect((await service.refresh()).skipped, isTrue);
    expect(api.calls, isEmpty);
  });

  test('ignora videos musicales, comerciales y promos', () async {
    await service.refresh();
    api.upcoming.addAll([anime(6, mediaType: 'music'), anime(7, mediaType: 'cm'), anime(8, mediaType: 'movie')]);

    await refreshLater();

    expect([for (final a in await announcements()) a.anime.id], [8]);
  });

  test('marca los avisos como vistos', () async {
    await service.refresh();
    api.upcoming.add(anime(4));
    await refreshLater();

    expect(await db.watchUnseenAnnouncements().first, 1);
    await db.markAnnouncementsSeen();
    expect(await db.watchUnseenAnnouncements().first, 0);
  });
}
