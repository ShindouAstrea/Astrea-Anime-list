import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/features/notifications/announcement_notifications.dart';
import 'package:astrea_animelist/features/notifications/episode_alerts.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late MyListRepository list;
  late FakeEpisodeNotifier notifier;
  late FakeScheduler scheduler;
  late FakeAniListSchedule aniList;
  late EpisodeAlerts alerts;
  late DateTime now;

  DateTime inHours(int hours) => now.add(Duration(hours: hours));

  /// Un anime de tu lista con [status], que según MAL está en emisión.
  Future<void> inList(int id, ListStatus status, {String? title, AiringStatus airing = AiringStatus.airing}) async {
    await db.upsertAnimes([MalAnime(id: id, title: title ?? 'Anime $id', mediaType: 'tv', status: airing)]);
    await list.addById(id, status: status);
  }

  setUp(() {
    db = memoryDatabase();
    list = MyListRepository(db);
    notifier = FakeEpisodeNotifier();
    scheduler = FakeScheduler();
    aniList = FakeAniListSchedule();
    now = DateTime.utc(2026, 12, 14, 12);
    alerts = EpisodeAlerts(db, notifier: notifier, scheduler: scheduler, schedule: aniList.client(), clock: () => now);
  });

  tearDown(() => db.close());

  test('activarlos pide permiso y la revisión en segundo plano sigue mientras los use', () async {
    notifier.grantPermission = false;
    expect(await alerts.setEpisodes(true), isFalse);
    expect(alerts.episodes, isFalse);
    expect(scheduler.scheduled, isFalse);

    notifier.grantPermission = true;
    expect(await alerts.setEpisodes(true), isTrue);
    expect(scheduler.scheduled, isTrue);

    // Apagar los avisos de anuncios no cancela la revisión que usan los episodios.
    final announcements = AnnouncementNotifications(db, notifier: FakeNotifier(), scheduler: scheduler);
    await announcements.select(NotificationMode.all);
    await announcements.select(NotificationMode.off);
    expect(scheduler.scheduled, isTrue);

    final reloaded = await EpisodeAlerts.load(db, notifier: notifier, scheduler: FakeScheduler());
    expect((reloaded.episodes, reloaded.finished), (true, false));

    await alerts.setEpisodes(false);
    expect(scheduler.scheduled, isFalse);
  });

  test('programa los próximos episodios de lo que estás viendo, a la hora en que se emiten', () async {
    await inList(1, ListStatus.watching, title: 'Sousou no Frieren');
    await inList(2, ListStatus.planToWatch);
    await inList(3, ListStatus.watching, airing: AiringStatus.finished);
    aniList.set(1, episodes: 28, upcoming: [(5, inHours(2)), (6, inHours(170)), (7, inHours(338))]);
    aniList.set(2, upcoming: [(1, inHours(5))]);
    aniList.set(3, upcoming: [(9, inHours(5))]); // MAL lo da por terminado: no se avisa

    await alerts.setEpisodes(true);

    // El 7 queda fuera de las próximas 2 semanas: se programa en otra revisión.
    expect(notifier.scheduled.values.map((a) => (a.animeId, a.episode, a.at)), [
      (1, 5, inHours(2)),
      (1, 6, inHours(170)),
    ]);
    final alert = notifier.scheduled.values.first;
    expect(alert.title, 'Nuevo episodio: Sousou no Frieren');
    expect(alert.body, startsWith('Episodio 5 recién emitido en Japón.'));
    expect(EpisodeAlert.animeIdOf(alert.payload), 1);
    expect(EpisodeAlert.animeIdOf('announcements'), isNull);
    expect(notifier.shown, isEmpty);
  });

  test('no avisa los episodios que ya viste y marca el último', () async {
    await inList(1, ListStatus.watching);
    await list.update(1, episodesWatched: 11);
    aniList.set(1, episodes: 12, upcoming: [(11, inHours(1)), (12, inHours(169))]);

    await alerts.setEpisodes(true);

    expect(notifier.scheduled.values.single.body, startsWith('Episodio 12 (el último) recién emitido en Japón.'));
  });

  test('si un episodio se atrasa se reprograma, y si dejas de verlo se cancela', () async {
    await inList(1, ListStatus.watching);
    aniList.set(1, upcoming: [(5, inHours(2)), (6, inHours(170))]);
    await alerts.setEpisodes(true);
    expect(notifier.scheduleCalls, 2);

    await alerts.refresh(); // sin cambios: no se vuelve a programar
    expect(notifier.scheduleCalls, 2);

    // Una semana de pausa: todo se corre 7 días.
    aniList.set(1, upcoming: [(5, inHours(170)), (6, inHours(338))]);
    await alerts.refresh();
    expect(notifier.scheduled.values.map((a) => (a.episode, a.at)), [(5, inHours(170))]);

    await list.update(1, status: ListStatus.completed);
    await alerts.refresh();
    expect(notifier.scheduled, isEmpty);
  });

  test('avisa una sola vez que terminó un anime pendiente, a la hora del último episodio', () async {
    await inList(2, ListStatus.planToWatch, title: 'Kusuriya no Hitorigoto');
    await inList(1, ListStatus.watching); // a los que estás viendo no les llega este aviso
    final finale = inHours(72);
    aniList.set(2, episodes: 12, upcoming: [(12, finale)]);
    aniList.set(1, status: 'FINISHED');

    await alerts.setFinished(true);

    final alert = notifier.scheduled.values.single;
    expect((alert.animeId, alert.at, alert.title), (2, finale, 'Ya terminó: Kusuriya no Hitorigoto'));
    expect(alert.body, 'Sus 12 episodios ya se emitieron: puedes verlo completo.');

    now = finale.add(const Duration(hours: 8));
    notifier.deliverUntil(now);
    expect(notifier.shown, hasLength(1));

    // AniList tarda en marcarlo como terminado, y después lo marca: no se repite.
    aniList.set(2, episodes: 12);
    await alerts.refresh();
    aniList.set(2, status: 'FINISHED', episodes: 12);
    await alerts.refresh();
    expect(notifier.shown, hasLength(1));
    expect(notifier.scheduled, isEmpty);
  });

  test('si AniList ya lo da por terminado, avisa en la revisión siguiente, una vez', () async {
    await inList(2, ListStatus.planToWatch);
    await inList(3, ListStatus.planToWatch, title: 'Una película');
    aniList.set(2, status: 'FINISHED', episodes: 24);
    aniList.set(3, status: 'FINISHED', episodes: 1);

    await alerts.setFinished(true);
    await alerts.refresh();

    expect(notifier.shown.map((a) => a.title), ['Ya terminó: Anime 2', 'Ya se estrenó: Una película']);
  });

  test('si AniList falla no cambia nada, y al desactivarlos se cancela lo programado', () async {
    await inList(1, ListStatus.watching);
    aniList.set(1, upcoming: [(5, inHours(2))]);
    await alerts.setEpisodes(true);

    aniList.failWith = 500;
    await expectLater(alerts.refresh(), throwsA(isA<Exception>()));
    expect(notifier.scheduled, hasLength(1));

    aniList.failWith = null;
    final requests = aniList.requests;
    await alerts.setEpisodes(false);
    expect(notifier.scheduled, isEmpty);
    expect(aniList.requests, requests); // sin avisos activos no se consulta AniList
  });

  test('consulta AniList de a 50 animes', () async {
    for (var id = 1; id <= 120; id++) {
      await inList(id, ListStatus.watching);
    }
    await alerts.setEpisodes(true);
    expect(aniList.requests, 3);
  });
}
