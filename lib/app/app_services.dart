import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import '../core/db/database.dart';
import '../core/mal/mal_api.dart';
import '../core/mal/mal_auth.dart';
import '../features/announcements/announcement_service.dart';
import '../features/list/list_sync_service.dart';
import '../features/list/my_list_repository.dart';
import '../features/news/data/mal_news_feed.dart';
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
  }) : themeMode = themeMode ?? ThemeModeController(db);

  static Future<AppServices> create() async {
    final db = AppDatabase();
    final list = MyListRepository(db);
    final news = MalNewsFeed();
    final themeMode = await ThemeModeController.load(db);
    if (!AppConfig.hasMalClientId) return AppServices(db: db, list: list, news: news, themeMode: themeMode);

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
    );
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
