import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../app/theme.dart';
import 'announcement_notifications.dart';

/// Notificaciones del sistema con flutter_local_notifications.
class LocalNotifier implements Notifier {
  LocalNotifier({this.onOpen});

  /// Al tocar una notificación con la app abierta o en segundo plano.
  final VoidCallback? onOpen;

  final _plugin = FlutterLocalNotificationsPlugin();

  /// Ícono monocromo de la barra de estado (res/drawable).
  static const _icon = 'ic_stat_announcement';

  Future<void> initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        // El permiso se pide al activarlas en Ajustes, no al abrir la app.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => onOpen?.call(),
    );
  }

  /// Si la app se abrió (estando cerrada) al tocar una notificación.
  Future<bool> launchedFromNotification() async =>
      (await _plugin.getNotificationAppLaunchDetails())?.didNotificationLaunchApp ?? false;

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  @override
  Future<void> show(NotificationContent content) async {
    final style = content.lines.isEmpty
        ? BigTextStyleInformation(content.body)
        : InboxStyleInformation(content.lines, contentTitle: content.title);
    await _plugin.show(
      // Siempre el mismo id: la notificación nueva reemplaza a la anterior,
      // que ya va incluida en el resumen.
      id: 1,
      title: content.title,
      body: content.body,
      payload: 'announcements',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'announcements',
          'Avisos de anime',
          channelDescription: 'Animes anunciados, secuelas de tu lista y fechas de estreno confirmadas.',
          icon: _icon,
          color: AppTheme.seed,
          styleInformation: style,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}
