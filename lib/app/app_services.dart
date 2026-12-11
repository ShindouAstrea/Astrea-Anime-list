import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../core/db/database.dart';
import '../core/mal/mal_api.dart';
import '../core/mal/mal_auth.dart';
import '../features/announcements/announcement_service.dart';
import '../features/details/anime_details_service.dart';
import '../features/details/streaming_links.dart';
import '../features/list/list_sync_service.dart';
import '../features/list/my_list_repository.dart';
import '../features/news/data/mal_news_feed.dart';
import '../features/notifications/announcement_notifications.dart';
import '../features/notifications/background_check.dart';
import '../features/notifications/local_notifier.dart';
import '../features/seasons/catalog_service.dart';
import 'config.dart';
import 'theme.dart';

/// Servicios de la app. Los que dependen de MAL son null si no se configuró
/// el Client ID.
class AppServices {
  AppServices({
    required this.db,
    required this.list,
    required this.news,
    this.auth,
    this.api,
    this.sync,
    this.announcements,
    this.catalog,
    ThemeModeController? themeMode,
    AnimeDetailsService? details,
    StreamingLinksService? streaming,
    AnnouncementNotifications? notifications,
    OpenAnnouncementsRequest? openAnnouncements,
  }) : themeMode = themeMode ?? ThemeModeController(db),
       details = details ?? AnimeDetailsService(db, api),
       streaming = streaming ?? StreamingLinksService(db),
       notifications =
           notifications ??
           AnnouncementNotifications(db, notifier: const _NoNotifier(), scheduler: const _NoScheduler()),
       openAnnouncements = openAnnouncements ?? OpenAnnouncementsRequest();

  static Future<AppServices> create() async {
    final db = AppDatabase();
    final list = MyListRepository(db);
    final news = MalNewsFeed();
    final themeMode = await ThemeModeController.load(db);
    if (!AppConfig.hasMalClientId) return AppServices(db: db, list: list, news: news, themeMode: themeMode);

    final openAnnouncements = OpenAnnouncementsRequest();
    final notifications = await _loadNotifications(db, openAnnouncements);

    final auth = MalAuth(
      clientId: AppConfig.malClientId,
      redirectUri: AppConfig.malRedirectUri,
      store: SecureTokenStore(),
      browser: _openBrowser,
    );
    await auth.load();
    final api = MalApi(clientId: AppConfig.malClientId, auth: auth);

    return AppServices(
      db: db,
      list: list,
      news: news,
      auth: auth,
      api: api,
      sync: ListSyncService(db, api),
      announcements: AnnouncementService(db, api),
      catalog: CatalogService(db, api),
      themeMode: themeMode,
      notifications: notifications,
      openAnnouncements: openAnnouncements,
    );
  }

  /// Si algo falla al preparar las notificaciones, la app abre igual, sin ellas.
  static Future<AnnouncementNotifications?> _loadNotifications(
    AppDatabase db,
    OpenAnnouncementsRequest openAnnouncements,
  ) async {
    try {
      final notifier = LocalNotifier(onOpen: openAnnouncements.request);
      await notifier.initialize();
      if (await notifier.launchedFromNotification()) openAnnouncements.request();
      await WorkmanagerScheduler.initialize();
      return await AnnouncementNotifications.load(db, notifier: notifier, scheduler: const WorkmanagerScheduler());
    } catch (e) {
      debugPrint('No se pudieron preparar las notificaciones: $e');
      return null;
    }
  }

  final AppDatabase db;
  final MyListRepository list;
  final MalNewsFeed news;
  final MalAuth? auth;
  final MalApi? api;
  final ListSyncService? sync;
  final AnnouncementService? announcements;
  final CatalogService? catalog;
  final ThemeModeController themeMode;

  /// Fichas completas. Sin Client ID solo muestra las ya guardadas.
  final AnimeDetailsService details;

  /// Dónde ver cada anime (según MAL, vía Jikan).
  final StreamingLinksService streaming;

  /// Avisos que llegan como notificación con la app cerrada.
  final AnnouncementNotifications notifications;

  /// Se activa al tocar una notificación: la app abre la pestaña Avisos.
  final OpenAnnouncementsRequest openAnnouncements;

  bool get isLoggedIn => auth?.isLoggedIn ?? false;

  /// Al abrir la app o volver a ella: sincroniza la lista y revisa anuncios
  /// (como mucho cada 12 h). Los errores no interrumpen el uso offline.
  Future<void> refreshInBackground() async {
    if (isLoggedIn) {
      try {
        await sync!.sync();
      } catch (e) {
        debugPrint('Sync falló: $e');
      }
    }
    try {
      await announcements?.refresh();
      // Lo que se detectó con la app abierta ya se ve en Avisos.
      await notifications.markAllNotified();
    } catch (e) {
      debugPrint('Revisión de anuncios falló: $e');
    }
  }

  static Future<Uri> _openBrowser(Uri url, String callbackScheme) async {
    try {
      return Uri.parse(await FlutterWebAuth2.authenticate(url: url.toString(), callbackUrlScheme: callbackScheme));
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') throw MalAuthException('Login cancelado.');
      rethrow;
    }
  }
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}

/// Sin notificaciones (sin Client ID, o si el sistema no las permite).
class _NoNotifier implements Notifier {
  const _NoNotifier();

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> show(NotificationContent content) async {}
}

class _NoScheduler implements BackgroundScheduler {
  const _NoScheduler();

  @override
  bool get isSupported => false;

  @override
  Future<void> schedule() async {}

  @override
  Future<void> cancel() async {}
}
