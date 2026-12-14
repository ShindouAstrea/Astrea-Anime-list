import 'package:astrea_animelist/app/app_services.dart';
import 'package:astrea_animelist/app/theme.dart';
import 'package:astrea_animelist/app/widgets.dart';
import 'package:astrea_animelist/core/db/database.dart';
import 'package:astrea_animelist/core/mal/mal_auth.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/announcements/announcement_service.dart';
import 'package:astrea_animelist/features/details/streaming_links.dart';
import 'package:astrea_animelist/features/list/list_sync_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:astrea_animelist/features/notifications/announcement_notifications.dart';
import 'package:astrea_animelist/features/notifications/episode_alerts.dart';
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

  /// AniList falso: todo está en Crunchyroll.
  final aniList = MockClient(
    (_) async => http.Response(aniListLinksJson([('Crunchyroll', 'https://www.crunchyroll.com/series/GG5H5XQX4')]), 200),
  );

  setUp(() {
    db = memoryDatabase();
    api = FakeMalApi()
      ..seasons[current] = [
        MalAnime(id: 10, title: 'Sousou no Frieren', mediaType: 'tv', numEpisodes: 28, startSeason: current, mean: 9.3),
        MalAnime(id: 11, title: 'Promo musical', mediaType: 'music', startSeason: current),
      ];
  });

  AppServices services({bool withMal = true, AnnouncementNotifications? notifications, EpisodeAlerts? episodeAlerts}) {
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
      notifications: notifications,
      episodeAlerts: episodeAlerts,
      streaming: StreamingLinksService(db, client: aniList),
    );
  }

  Future<void> pumpApp(WidgetTester tester, AppServices services) async {
    await tester.pumpWidget(AstreaApp(services: services));
    await tester.pumpAndSettle();
  }

  /// Baja en la pantalla actual hasta que [text] se pueda tocar. Las listas
  /// calculan su largo a medida que se recorren, así que se baja de a poco.
  Future<void> scrollTo(WidgetTester tester, String text) async {
    final built = find.text(text, skipOffstage: false);
    for (var i = 0; i < 8 && find.text(text).hitTestable().evaluate().isEmpty; i++) {
      if (built.evaluate().isEmpty) {
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      } else {
        await tester.ensureVisible(built);
      }
      await tester.pumpAndSettle();
    }
    expect(find.text(text).hitTestable(), findsWidgets, reason: 'no se llegó a "$text"');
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

  testWidgets('Temporadas se puede ver en cuadrícula, y la vista elegida se recuerda', (tester) async {
    api.fullDetailsById[10] = detailsJson(10, title: 'Sousou no Frieren', season: current);
    await pumpApp(tester, services());
    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    expect(find.text('1 anime'), findsOneWidget); // el video musical no cuenta

    await tester.tap(find.byTooltip('Cuadrícula'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AnimeGridTile, 'Sousou no Frieren'), findsOneWidget);
    expect(find.text('9.30'), findsOneWidget); // la nota, sobre el póster

    // Se agrega y se edita desde la esquina del póster.
    await tester.tap(find.byTooltip('Agregar a Pendientes'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Pendiente: editar en tu lista'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // que se cierre el aviso de abajo
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    expect(find.text('Sinopsis'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Al abrir la app de nuevo sigue en cuadrícula.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, services());
    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    expect(find.byType(AnimeGridTile), findsOneWidget);

    await tester.tap(find.byTooltip('Lista'));
    await tester.pumpAndSettle();
    expect(find.byType(AnimeGridTile), findsNothing);
    expect(find.widgetWithText(AnimeTile, 'Sousou no Frieren'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('tocar un anime que no está en tu lista abre su ficha y se puede agregar desde ahí', (tester) async {
    api.fullDetailsById[10] = detailsJson(
      10,
      title: 'Sousou no Frieren',
      season: current,
      related: const [(99, 'Sousou no Frieren: Marumaru no Mahou', 'side_story')],
    );
    api.fullDetailsById[99] = detailsJson(99, title: 'Sousou no Frieren: Marumaru no Mahou', mediaType: 'ona');
    await pumpApp(tester, services());

    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();

    // De qué trata y sus géneros, en español.
    expect(find.textContaining('la maga elfa Frieren'), findsOneWidget);
    expect(find.textContaining('Written by MAL Rewrite'), findsNothing);
    expect(find.text('Aventura'), findsOneWidget);
    expect(find.text('Fantasía'), findsOneWidget);

    // Dónde verlo, según AniList.
    await scrollTo(tester, 'Crunchyroll');
    expect(find.text('Buscar en Netflix'), findsOneWidget);

    await scrollTo(tester, 'No está en tu lista. Agrégalo como:');
    await tester.tap(find.widgetWithText(AccentChoiceChip, 'Viendo'));
    await tester.pumpAndSettle();
    expect((await db.entry(10))!.status, ListStatus.watching);
    expect(find.text('Quitar de la lista'), findsOneWidget); // ahora se edita ahí mismo
    await tester.pump(const Duration(seconds: 5)); // que se cierre el aviso de abajo
    await tester.pumpAndSettle();

    // Los relacionados abren su propia ficha.
    await scrollTo(tester, 'Historia paralela');
    await tester.tap(find.text('Historia paralela'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sousou no Frieren: Marumaru no Mahou'), findsOneWidget);
    expect(api.calls, contains('fullDetails:99'));

    // De vuelta en Temporadas, el estado se edita sin salir de la lista.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar en tu lista'));
    await tester.pumpAndSettle();
    expect(find.text('Quitar de la lista'), findsOneWidget);
    expect(find.byTooltip('Ver ficha'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('la ficha dice arriba de qué anime es secuela y de cuál es precuela', (tester) async {
    api.fullDetailsById[10] = detailsJson(
      10,
      title: 'Sousou no Frieren',
      season: current,
      related: const [
        (99, 'Sousou no Frieren: Marumaru no Mahou', 'side_story'),
        (12, 'Sousou no Frieren 2nd Season', 'sequel'),
        (5, 'Frieren: Prólogo', 'prequel'),
      ],
    );
    api.fullDetailsById[12] = detailsJson(12, title: 'Sousou no Frieren 2nd Season');
    await pumpApp(tester, services());

    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();

    // Visible sin bajar, antes de la sinopsis, y desde el punto de vista de este anime.
    final prequel = find.text('Secuela de Frieren: Prólogo');
    final sequel = find.text('Precuela de Sousou no Frieren 2nd Season');
    expect(prequel.hitTestable(), findsOneWidget);
    expect(sequel.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(prequel).dy, lessThan(tester.getTopLeft(sequel).dy));
    expect(tester.getTopLeft(sequel).dy, lessThan(tester.getTopLeft(find.textContaining('la maga elfa Frieren')).dy));

    // Abajo, en Relacionados, quedan solo las otras relaciones.
    await scrollTo(tester, 'Historia paralela');
    expect(find.text('Precuela'), findsNothing);
    expect(find.text('Secuela'), findsNothing);

    await tester.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(sequel);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sousou no Frieren 2nd Season'), findsOneWidget);
    expect(api.calls, contains('fullDetails:12'));

    await closeApp(tester);
  });

  testWidgets('mientras se sincroniza no parpadean el botón Agregar ni la sección Mi lista de la ficha', (tester) async {
    api.fullDetailsById[10] = detailsJson(10, title: 'Sousou no Frieren', season: current);
    await pumpApp(tester, services());
    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();

    // Cada escritura de la sincronización vuelve a armar las pantallas abiertas:
    // en el cuadro siguiente todo debe seguir igual.
    Future<void> syncWrite() async {
      await db.upsertAnimes(api.seasons[current]!);
      await tester.pump();
    }

    IconButton addButton() => tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add).first);
    for (var i = 0; i < 3; i++) {
      await syncWrite();
      expect(addButton().onPressed, isNotNull);
    }

    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    await scrollTo(tester, 'No está en tu lista. Agrégalo como:');
    for (var i = 0; i < 3; i++) {
      await syncWrite();
      expect(find.text('No está en tu lista. Agrégalo como:'), findsOneWidget);
    }

    await closeApp(tester);
  });

  testWidgets('en Mi lista, tocar abre la ficha y mantener presionado la edición rápida', (tester) async {
    api.fullDetailsById[10] = detailsJson(10, title: 'Sousou no Frieren', season: current);
    final app = services();
    await db.upsertAnimes(api.seasons[current]!);
    await app.list.addById(10, status: ListStatus.watching);
    await pumpApp(tester, app);

    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    expect(find.text('Sinopsis'), findsOneWidget);

    // La segunda vez se abre desde la caché, sin pedirla de nuevo a MAL.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    expect(find.text('Sinopsis'), findsOneWidget);
    expect(api.calls.where((c) => c == 'fullDetails:10'), hasLength(1));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('las notificaciones se activan en Ajustes y al tocar una se abre Avisos', (tester) async {
    final scheduler = FakeScheduler();
    final app = services(notifications: AnnouncementNotifications(db, notifier: FakeNotifier(), scheduler: scheduler));
    await pumpApp(tester, app);

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('De mi lista'));
    await tester.pumpAndSettle();
    expect(app.notifications.value, NotificationMode.myList);
    expect(scheduler.scheduled, isTrue);

    // Con una ficha abierta encima, la notificación lleva directo a Avisos.
    await tester.tap(find.text('Temporadas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sousou no Frieren'));
    await tester.pumpAndSettle();
    app.openAnnouncements.request();
    await tester.pumpAndSettle();
    expect(find.text('Detectados'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await closeApp(tester);
  });

  testWidgets('los avisos de episodios se activan en Ajustes y al tocar uno se abre la ficha', (tester) async {
    final schedule = FakeAniListSchedule();
    final app = services(
      episodeAlerts: EpisodeAlerts(
        db,
        notifier: FakeEpisodeNotifier(),
        scheduler: FakeScheduler(),
        schedule: schedule.client(),
      ),
    );
    api.fullDetailsById[10] = detailsJson(10, title: 'Sousou no Frieren', season: current);
    await pumpApp(tester, app);

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Episodios nuevos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animes terminados'));
    await tester.pumpAndSettle();
    expect((app.episodeAlerts.episodes, app.episodeAlerts.finished), (true, true));

    // Tocar la notificación abre la ficha de ese anime, desde cualquier pestaña.
    app.openAnime.request(10);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Sousou no Frieren'), findsOneWidget);

    await closeApp(tester);
  });

  testWidgets('Mi lista se filtra por género y se ordena por nota', (tester) async {
    final app = services();
    await db.upsertAnimes([
      const MalAnime(id: 50, title: 'Spy x Family', mediaType: 'tv', mean: 8.5, genres: ['Action', 'Comedy']),
      const MalAnime(id: 51, title: 'Frieren', mediaType: 'tv', mean: 9.3, genres: ['Adventure', 'Fantasy']),
    ]);
    await app.list.addById(51, status: ListStatus.watching);
    await app.list.addById(50, status: ListStatus.watching);
    await pumpApp(tester, app);

    Future<void> openFilters() async {
      await tester.tap(find.byTooltip('Ordenar y filtrar'));
      await tester.pumpAndSettle();
    }

    Future<void> closeFilters() async {
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
    }

    // Solo comedias.
    await openFilters();
    expect(find.widgetWithText(FilterChip, 'Fantasía'), findsOneWidget); // géneros de tu lista
    await tester.tap(find.widgetWithText(FilterChip, 'Comedia'));
    await closeFilters();
    expect(find.text('Spy x Family'), findsOneWidget);
    expect(find.text('Frieren'), findsNothing);

    // El filtro se quita desde la franja de arriba.
    await tester.tap(find.byTooltip('Quitar'));
    await tester.pumpAndSettle();
    expect(find.text('Frieren'), findsOneWidget);

    // Mejor nota primero, y el orden se recuerda.
    await openFilters();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Nota MAL'));
    await closeFilters();
    expect(
      tester.getTopLeft(find.text('Frieren')).dy,
      lessThan(tester.getTopLeft(find.text('Spy x Family')).dy),
    );
    expect(await db.getValue('filter.myList.sort'), 'score');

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
