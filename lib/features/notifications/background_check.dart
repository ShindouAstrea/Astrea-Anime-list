import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../../app/config.dart';
import '../../core/db/database.dart';
import '../../core/mal/mal_api.dart';
import '../announcements/announcement_service.dart';
import 'announcement_notifications.dart';
import 'episode_alerts.dart';
import 'local_notifier.dart';

const _task = 'astrea.announcements';

/// Punto de entrada de la revisión en segundo plano. Android la ejecuta en
/// un isolate aparte, sin interfaz, aunque la app esté cerrada.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (!AppConfig.hasMalClientId) return true;
    final db = AppDatabase();
    try {
      final notifier = LocalNotifier();
      await notifier.initialize();
      // Una revisión no impide la otra si falla.
      try {
        // Solo datos públicos: sin token, para no renovarlo a la vez que la app.
        final api = MalApi(clientId: AppConfig.malClientId);
        final found = await checkAnnouncementsInBackground(
          announcements: AnnouncementService(db, api),
          notifications: AnnouncementNotifications(db, notifier: notifier, scheduler: const WorkmanagerScheduler()),
        );
        debugPrint('Revisión en segundo plano: $found avisos nuevos.');
      } catch (e, stack) {
        debugPrint('La revisión de anuncios en segundo plano falló: $e\n$stack');
      }
      try {
        final alerts = await EpisodeAlerts.fromDb(db, notifier: notifier, scheduler: const WorkmanagerScheduler());
        if (alerts.isActive) debugPrint('Avisos de episodios: ${await alerts.refresh()} programados o mostrados.');
      } catch (e, stack) {
        debugPrint('La revisión de episodios en segundo plano falló: $e\n$stack');
      }
    } catch (e, stack) {
      debugPrint('La revisión en segundo plano falló: $e\n$stack');
    } finally {
      await db.close();
    }
    // También con error: se vuelve a intentar en la próxima ventana, sin
    // reintentos seguidos que puedan hacer que MAL limite las peticiones.
    return true;
  });
}

/// Revisión periódica con WorkManager de Android. En iOS el sistema decide
/// cuándo (y si) ejecutarla, así que por ahora solo se ofrece en Android.
class WorkmanagerScheduler implements BackgroundScheduler {
  const WorkmanagerScheduler();

  /// Cada cuánto se revisa. MAL solo se consulta si la última revisión
  /// tiene más de 12 h ([AnnouncementService.minInterval]); AniList, para
  /// los episodios, cada vez.
  static const frequency = Duration(hours: 6);

  static Future<void> initialize() async {
    if (const WorkmanagerScheduler().isSupported) await Workmanager().initialize(callbackDispatcher);
  }

  @override
  bool get isSupported => !kIsWeb && Platform.isAndroid;

  @override
  Future<void> schedule() => Workmanager().registerPeriodicTask(
    _task,
    _task,
    frequency: frequency,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );

  @override
  Future<void> cancel() => Workmanager().cancelByUniqueName(_task);
}
