import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/theme.dart';
import 'announcement_notifications.dart';
import 'episode_alerts.dart';

/// Notificaciones del sistema con flutter_local_notifications.
class LocalNotifier implements Notifier, EpisodeNotifier {
  LocalNotifier({this.onOpen});

  /// Al tocar una notificación con la app abierta o en segundo plano. Recibe
  /// el payload, que dice qué abrir.
  final void Function(String? payload)? onOpen;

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
      onDidReceiveNotificationResponse: (response) => onOpen?.call(response.payload),
    );
  }

  /// Si la app se abrió (estando cerrada) al tocar una notificación, su
  /// payload. Si no, null.
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false ? details!.notificationResponse?.payload : null;
  }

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

  // ---------------------------------------------------------------- Episodios

  @override
  Future<List<({int id, String? payload})>> pendingAlerts() async => [
    for (final request in await _plugin.pendingNotificationRequests()) (id: request.id, payload: request.payload),
  ];

  /// Sin alarma exacta (que en Android 14 exige un permiso aparte): Android
  /// puede atrasarla unos minutos si el teléfono está en reposo.
  @override
  Future<void> scheduleAlert(EpisodeAlert alert) => _plugin.zonedSchedule(
    id: alert.id,
    title: alert.title,
    body: alert.body,
    payload: alert.payload,
    scheduledDate: tz.TZDateTime.from(alert.at, tz.UTC),
    notificationDetails: _details(alert),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> showAlert(EpisodeAlert alert) => _plugin.show(
    id: alert.id,
    title: alert.title,
    body: alert.body,
    payload: alert.payload,
    notificationDetails: _details(alert),
  );

  @override
  Future<void> cancelAlert(int id) => _plugin.cancel(id: id);

  /// Un canal por tipo, para silenciarlos por separado desde Android.
  static NotificationDetails _details(EpisodeAlert alert) => NotificationDetails(
    android: switch (alert.kind) {
      EpisodeAlertKind.episode => AndroidNotificationDetails(
        'episodes',
        'Episodios nuevos',
        channelDescription: 'Cuando sale un episodio de un anime que estás viendo.',
        icon: _icon,
        color: AppTheme.seed,
        styleInformation: BigTextStyleInformation(alert.body),
      ),
      EpisodeAlertKind.finished => AndroidNotificationDetails(
        'finished',
        'Animes terminados',
        channelDescription: 'Cuando termina de emitirse un anime que tienes pendiente.',
        icon: _icon,
        color: AppTheme.seed,
        styleInformation: BigTextStyleInformation(alert.body),
      ),
    },
    iOS: const DarwinNotificationDetails(),
  );
}
