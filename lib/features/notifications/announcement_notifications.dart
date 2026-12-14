import 'package:flutter/foundation.dart';

import '../../core/db/database.dart';
import '../announcements/announcement_service.dart';

/// Qué avisos llegan como notificación.
enum NotificationMode {
  off('Desactivadas', 'No se revisa nada en segundo plano.'),
  myList('De mi lista', 'Secuelas de animes de tu lista y cambios de fecha de los que ya agregaste.'),
  all('Todos', 'También cada anime nuevo que se anuncie.');

  const NotificationMode(this.label, this.description);

  final String label;
  final String description;

  static NotificationMode parse(String? value) => values.where((m) => m.name == value).firstOrNull ?? off;
}

/// Muestra notificaciones del sistema.
abstract interface class Notifier {
  /// Pide permiso para notificar (Android 13+). Devuelve si se concedió.
  Future<bool> requestPermission();

  Future<void> show(NotificationContent content);
}

/// Programa la revisión periódica de avisos con la app cerrada.
abstract interface class BackgroundScheduler {
  bool get isSupported;

  Future<void> schedule();

  Future<void> cancel();
}

typedef NotificationContent = ({String title, String body, List<String> lines});

const _backgroundPrefix = 'background.';

/// La revisión en segundo plano la usan los avisos de anuncios y los de
/// episodios: queda programada mientras alguno la necesite. Cada uno marca en
/// la base si la necesita, así ninguno la cancela mientras el otro la usa.
Future<void> setBackgroundNeed(
  AppDatabase db,
  BackgroundScheduler scheduler,
  String name, {
  required bool needed,
}) async {
  await db.setValue('$_backgroundPrefix$name', needed ? 'true' : null);
  if (await db.hasValuesWithPrefix(_backgroundPrefix)) {
    await scheduler.schedule();
  } else {
    await scheduler.cancel();
  }
}

/// Pedido de abrir la ficha de un anime, al tocar una notificación de episodios.
class OpenAnimeRequest extends ChangeNotifier {
  int? _animeId;

  bool get isPending => _animeId != null;

  void request(int animeId) {
    _animeId = animeId;
    notifyListeners();
  }

  /// Devuelve el anime pedido, si había, y da el pedido por atendido.
  int? take() {
    final animeId = _animeId;
    _animeId = null;
    return animeId;
  }
}

/// Pedido de abrir la pestaña Avisos, al tocar una notificación.
class OpenAnnouncementsRequest extends ChangeNotifier {
  bool _pending = false;

  void request() {
    _pending = true;
    notifyListeners();
  }

  /// Devuelve si había un pedido y lo da por atendido.
  bool take() {
    final pending = _pending;
    _pending = false;
    return pending;
  }
}

/// La revisión que corre con la app cerrada: busca avisos y notifica lo nuevo.
Future<int> checkAnnouncementsInBackground({
  required AnnouncementService announcements,
  required AnnouncementNotifications notifications,
}) async {
  if (await notifications.savedMode() == NotificationMode.off) return 0;
  await announcements.refresh();
  return notifications.notifyNew();
}

/// Decide qué avisos se notifican y cuándo.
///
/// Se notifica solo lo que apareció desde la última vez ("cursor"), y lo que la
/// app detectó estando abierta no se notifica después: ya se ve en Avisos.
class AnnouncementNotifications extends ValueNotifier<NotificationMode> {
  AnnouncementNotifications(
    this._db, {
    required this._notifier,
    required this._scheduler,
    NotificationMode mode = NotificationMode.off,
  }) : super(mode);

  static const modeKey = 'notifications.mode';
  static const cursorKey = 'notifications.lastAnnouncementId';
  static const _backgroundNeed = 'announcements';

  final AppDatabase _db;
  final Notifier _notifier;
  final BackgroundScheduler _scheduler;

  /// Lee el modo guardado y, si está activo, vuelve a programar la revisión
  /// (por si el sistema la descartó, por ejemplo al reinstalar).
  static Future<AnnouncementNotifications> load(
    AppDatabase db, {
    required Notifier notifier,
    required BackgroundScheduler scheduler,
  }) async {
    final mode = scheduler.isSupported ? NotificationMode.parse(await db.getValue(modeKey)) : NotificationMode.off;
    if (scheduler.isSupported) {
      await setBackgroundNeed(db, scheduler, _backgroundNeed, needed: mode != NotificationMode.off);
    }
    return AnnouncementNotifications(db, notifier: notifier, scheduler: scheduler, mode: mode);
  }

  bool get isSupported => _scheduler.isSupported;

  /// El modo guardado en la base (en segundo plano no hay otra fuente).
  Future<NotificationMode> savedMode() async => NotificationMode.parse(await _db.getValue(modeKey));

  /// Cambia el modo. Para activarlas pide permiso; si se niega, no cambia
  /// nada y devuelve false.
  Future<bool> select(NotificationMode mode) async {
    if (mode != NotificationMode.off && !await _notifier.requestPermission()) return false;
    if (mode != NotificationMode.off) await markAllNotified(); // lo anterior ya se puede ver en Avisos
    await setBackgroundNeed(_db, _scheduler, _backgroundNeed, needed: mode != NotificationMode.off);
    await _db.setValue(modeKey, mode.name);
    value = mode;
    return true;
  }

  /// Lo detectado hasta ahora ya no se notifica.
  Future<void> markAllNotified() async => _db.setValue(cursorKey, '${await _db.maxAnnouncementId()}');

  /// Notifica si hay avisos nuevos desde la última vez. La notificación
  /// resume todos los que siguen sin verse, así reemplaza a la anterior.
  /// Devuelve cuántos avisos nuevos hubo.
  Future<int> notifyNew() async {
    final mode = await savedMode();
    final cursor = int.tryParse(await _db.getValue(cursorKey) ?? '') ?? 0;
    final unseen = [
      for (final item in await _db.unseenAnnouncements())
        if (wants(mode, item)) item,
    ];
    await markAllNotified();

    final fresh = unseen.where((item) => item.announcement.id > cursor).length;
    if (fresh > 0) await _notifier.show(describe(unseen));
    return fresh;
  }

  static bool wants(NotificationMode mode, AnnouncementItem item) => switch (mode) {
    NotificationMode.off => false,
    NotificationMode.all => true,
    NotificationMode.myList => item.announcement.kind == AnnouncementKind.sequel || item.entry != null,
  };

  /// Texto de la notificación. [items] va del más nuevo al más antiguo.
  static NotificationContent describe(List<AnnouncementItem> items, {int maxLines = 6}) {
    String line(AnnouncementItem item) =>
        '${_shortLabel(item.announcement.kind)}: ${item.anime.title} (${item.announcement.detail})';

    if (items.length == 1) {
      final (:announcement, :anime, :related, entry: _) = items.single;
      return (
        title: '${announcement.kind.label}: ${anime.title}',
        body: [announcement.detail, if (related != null) 'Continuación de ${related.title}'].join(' · '),
        lines: const [],
      );
    }
    final lines = [for (final item in items.take(maxLines)) line(item)];
    if (items.length > maxLines) lines.add('y ${items.length - maxLines} más');
    return (
      title: '${items.length} avisos sin ver',
      body: items.take(3).map((item) => item.anime.title).join(', '),
      lines: lines,
    );
  }

  static String _shortLabel(AnnouncementKind kind) => switch (kind) {
    AnnouncementKind.newAnime => 'Anunciado',
    AnnouncementKind.sequel => 'Secuela',
    AnnouncementKind.releaseDate => 'Fecha',
  };
}
