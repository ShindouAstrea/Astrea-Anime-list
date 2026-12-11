import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/announcements/announcement_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/features/notifications/announcement_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeMalApi api;
  late FakeNotifier notifier;
  late FakeScheduler scheduler;
  late AnnouncementService announcements;
  late AnnouncementNotifications notifications;
  late DateTime now;

  /// Simula que pasaron 13 h y corre la revisión de segundo plano.
  Future<int> backgroundCheck() {
    now = now.add(const Duration(hours: 13));
    return checkAnnouncementsInBackground(announcements: announcements, notifications: notifications);
  }

  setUp(() async {
    db = memoryDatabase();
    api = FakeMalApi();
    notifier = FakeNotifier();
    scheduler = FakeScheduler();
    now = DateTime.utc(2026, 12, 1);
    announcements = AnnouncementService(db, api, clock: () => now);
    notifications = AnnouncementNotifications(db, notifier: notifier, scheduler: scheduler);
    api.upcoming.add(anime(1000));
    await announcements.refresh(); // primera revisión: estado inicial, sin avisos
  });

  tearDown(() => db.close());

  test('activarlas pide permiso y programa la revisión; si se niega, no cambia nada', () async {
    notifier.grantPermission = false;
    expect(await notifications.select(NotificationMode.all), isFalse);
    expect(notifications.value, NotificationMode.off);
    expect(scheduler.scheduled, isFalse);

    notifier.grantPermission = true;
    expect(await notifications.select(NotificationMode.all), isTrue);
    expect(scheduler.scheduled, isTrue);
    expect(await db.getValue(AnnouncementNotifications.modeKey), 'all');

    final reloaded = await AnnouncementNotifications.load(db, notifier: notifier, scheduler: FakeScheduler());
    expect(reloaded.value, NotificationMode.all);

    await notifications.select(NotificationMode.off);
    expect(scheduler.scheduled, isFalse);
  });

  test('desactivadas no consulta MAL en segundo plano', () async {
    api.calls.clear();
    expect(await backgroundCheck(), 0);
    expect(api.calls, isEmpty);
    expect(notifier.shown, isEmpty);
  });

  test('notifica solo lo nuevo, una vez', () async {
    await notifications.select(NotificationMode.all);
    api.upcoming.add(MalAnime(id: 20, title: 'Kusuriya no Hitorigoto 3rd Season', mediaType: 'tv'));

    expect(await backgroundCheck(), 1);
    expect(notifier.shown.single.title, 'Anime anunciado: Kusuriya no Hitorigoto 3rd Season');

    expect(await backgroundCheck(), 0); // nada nuevo: no se repite
    expect(notifier.shown, hasLength(1));
  });

  test('lo que se detectó con la app abierta no se notifica después', () async {
    await notifications.select(NotificationMode.all);
    api.upcoming.add(anime(21));
    now = now.add(const Duration(hours: 13));
    await announcements.refresh(); // con la app abierta
    await notifications.markAllNotified();

    expect(await backgroundCheck(), 0);
    expect(notifier.shown, isEmpty);
  });

  test('"De mi lista" avisa secuelas y omite animes que no te interesan', () async {
    await db.upsertAnimes([anime(1)]);
    await MyListRepository(db).addById(1, status: ListStatus.completed);
    await notifications.select(NotificationMode.myList);
    api.upcoming.addAll([anime(30), anime(31)]);
    api.detailsById[30] = anime(30, related: const [RelatedAnime(id: 1, title: 'Anime 1', relationType: 'prequel')]);

    expect(await backgroundCheck(), 1);
    final shown = notifier.shown.single;
    expect(shown.title, 'Secuela de tu lista: Anime 30');
    expect(shown.body, contains('Continuación de Anime 1'));
  });

  test('varios avisos se resumen en una notificación', () async {
    await notifications.select(NotificationMode.all);
    api.upcoming.addAll([anime(40), anime(41), anime(42)]);

    expect(await backgroundCheck(), 3);
    final shown = notifier.shown.single;
    expect(shown.title, '3 avisos sin ver');
    expect(shown.lines, hasLength(3));
    expect(shown.lines.first, startsWith('Anunciado: Anime'));
  });
}
