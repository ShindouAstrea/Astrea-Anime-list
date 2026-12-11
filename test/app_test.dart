import 'package:astrea_animelist/app/app_services.dart';
import 'package:astrea_animelist/app/theme.dart';
import 'package:astrea_animelist/app/widgets.dart';
import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_auth.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/announcements/announcement_service.dart';
import 'package:astrea_animelist/features/list/list_sync_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:astrea_animelist/features/seasons/catalog_service.dart';
import 'package:astrea_animelist/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

void main() {
  late AppDatabase db;
  late FakeMalApi api;

  final current = AnimeSeason.of(DateTime.now());

  setUp(() {
    db = memoryDatabase();
    api = FakeMalApi()
      ..seasons[current] = [
        MalAnime(id: 10, title: 'Sousou no Frieren', mediaType: 'tv', numEpisodes: 28, startSeason: current, mean: 9.3),
        MalAnime(id: 11, title: 'Promo musical', mediaType: 'music', startSeason: current),
      ];
  });

  AppServices services({bool withMal = true}) {
    final news = MalNewsFeed(client: MockClient((_) async => http.Response('<rss><channel></channel></rss>', 200)));
    final list = MyListRepository(db);
    if (!withMal) return AppServices(db: db, list: list, news: news);
    return AppServices(
      db: db,
      list: list,
      news: news,
      auth: MalAuth(
        clientId: 'test',
        redirectUri: Uri.parse('astrea-animelist://oauth'),
        store: MemoryTokenStore(),
        browser: (_, _) async => throw UnimplementedError(),
      ),
      api: api,
      sync: ListSyncService(db, api),
      announcements: AnnouncementService(db, api),
      catalog: CatalogService(db, api),
    );
  }

  Future<void> pumpApp(WidgetTester tester, AppServices services) async {
    await tester.pumpWidget(AstreaApp(services: services));
    await tester.pumpAndSettle();
  }

  /// Desmonta la app y deja correr la limpieza de drift antes de cerrar la base.
  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('agregar desde Temporadas lo deja en Mi lista como Pendiente', (tester) async {
    await pumpApp(tester, services());

    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    expect(find.text('Sousou no Frieren'), findsOneWidget);
    expect(find.text('Promo musical'), findsNothing); // videos musicales ocultos

    await tester.tap(find.byTooltip('Agregar a Pendientes'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AccentLabel, 'Pendiente'), findsOneWidget);

    await tester.tap(find.text('Mi lista'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Pendiente'));
    await tester.pumpAndSettle();
    expect(find.text('Sousou no Frieren'), findsOneWidget);
    expect(find.byTooltip('Sin sincronizar'), findsOneWidget); // modo local

    await closeApp(tester);
  });

  testWidgets('los avisos detectados aparecen con un contador', (tester) async {
    final app = services();
    await app.announcements!.refresh(); // primera revisión: estado inicial
    api.upcoming.add(MalAnime(id: 20, title: 'Kusuriya no Hitorigoto 3rd Season', mediaType: 'tv'));
    await app.announcements!.refresh(force: true);

    await pumpApp(tester, app);
    expect(find.text('1'), findsOneWidget); // badge en "Avisos"

    await tester.tap(find.text('Avisos').last);
    await tester.pumpAndSettle();
    expect(find.text('Kusuriya no Hitorigoto 3rd Season'), findsOneWidget);
    expect(find.textContaining('Anime anunciado'), findsOneWidget);

    // Al salir de Avisos se marcan como vistos y el contador desaparece.
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.text('Conectar con MyAnimeList'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('sin Client ID funciona en modo local y explica cómo configurarlo', (tester) async {
    await pumpApp(tester, services(withMal: false));

    expect(find.textContaining('Nada en "Viendo"'), findsOneWidget);
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Falta el Client ID de MAL'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('el selector de temporada salta directo a cualquier año', (tester) async {
    const spring2024 = AnimeSeason(2024, Season.spring);
    api.seasons[spring2024] = [
      MalAnime(id: 30, title: 'Kaijuu 8-gou', mediaType: 'tv', numEpisodes: 12, startSeason: spring2024),
    ];
    await pumpApp(tester, services());

    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('season-picker')));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AccentChoiceChip, 'Primavera'));
    await tester.pump();
    await tester.tap(find.text('2024'));
    await tester.pump();
    await tester.tap(find.text('Ver Primavera 2024'));
    await tester.pumpAndSettle();

    expect(find.text('Primavera 2024'), findsOneWidget);
    expect(api.calls, contains('season:Primavera 2024'));
    expect(find.text('Kaijuu 8-gou'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('el modo oscuro se elige en Ajustes y se guarda', (tester) async {
    await pumpApp(tester, services());
    ThemeMode currentMode() => tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;
    expect(currentMode(), ThemeMode.system);

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    expect(currentMode(), ThemeMode.dark);
    expect(Theme.of(tester.element(find.text('Apariencia'))).brightness, Brightness.dark);
    expect(await db.getValue(ThemeModeController.key), 'dark');

    await closeApp(tester);
  });
}
