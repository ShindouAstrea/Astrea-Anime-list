import 'package:astrea_animelist/app/app_services.dart';
import 'package:astrea_animelist/app/theme.dart';
import 'package:astrea_animelist/core/mal/mal_auth.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/announcements/announcement_service.dart';
import 'package:astrea_animelist/features/details/streaming_links.dart';
import 'package:astrea_animelist/features/list/list_sync_service.dart';
import 'package:astrea_animelist/features/list/my_list_repository.dart';
import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:astrea_animelist/features/seasons/catalog_service.dart';
import 'package:astrea_animelist/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers.dart';

/// Recorre todas las pantallas en teléfonos angostos y con texto agrandado, y
/// falla si algo se desborda. Usa títulos largos a propósito.
void main() {
  const longTitle = 'Zatsuyou Fuyo Jutsushi ga Jibun no Saikyou ni Kizuku made 2nd Season';

  for (final (width, textScale) in [(360.0, 1.0), (360.0, 1.3)]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('ninguna pantalla se desborda en $width dp, texto ×$textScale, ${mode.name}', (tester) async {
        expect(await loadRealFonts(tester), isTrue);
        setPhoneSize(tester, width: width, textScale: textScale);

        final now = DateTime.now();
        final current = AnimeSeason.of(now);
        final spring = AnimeSeason(current.year, Season.spring);
        final db = memoryDatabase();
        final api = FakeMalApi()
          ..seasons[current] = [
            MalAnime(id: 1, title: longTitle, mediaType: 'tv', numEpisodes: 1100, startSeason: current, mean: 9.12),
            MalAnime(id: 2, title: 'Movie', mediaType: 'movie', startSeason: current, startDate: '2027-04-10'),
          ]
          ..seasons[spring] = [MalAnime(id: 3, title: longTitle, mediaType: 'ona', startSeason: spring, mean: 7.5)];
        final list = MyListRepository(db);
        final services = AppServices(
          db: db,
          list: list,
          news: MalNewsFeed(client: MockClient((_) async => http.Response('<rss><channel></channel></rss>', 200))),
          auth: MalAuth(
            clientId: 't',
            redirectUri: Uri.parse('astrea-animelist://oauth'),
            store: MemoryTokenStore(),
            browser: (_, _) async => throw UnimplementedError(),
          ),
          api: api,
          sync: ListSyncService(db, api),
          announcements: AnnouncementService(db, api),
          catalog: CatalogService(db, api),
          themeMode: ThemeModeController(db, mode),
          streaming: StreamingLinksService(
            db,
            client: MockClient(
              (_) async => http.Response(
                aniListLinksJson([
                  ('Crunchyroll', 'https://a.b/1'),
                  ('Netflix', 'https://a.b/2'),
                  ('Amazon Prime Video', 'https://a.b/3'),
                  ('HIDIVE', 'https://a.b/4'),
                ]),
                200,
              ),
            ),
          ),
        );

        await services.announcements!.refresh();
        api.upcoming.add(MalAnime(id: 4, title: longTitle, mediaType: 'tv', startSeason: current.next));
        api.detailsById[4] = MalAnime(
          id: 4,
          title: longTitle,
          related: const [RelatedAnime(id: 1, title: longTitle, relationType: 'prequel')],
        );
        await db.upsertAnimes(api.seasons[current]!);
        await list.addById(1, status: ListStatus.watching);
        await list.update(1, episodesWatched: 1000, score: 10);
        await services.announcements!.refresh(force: true);
        api.fullDetailsById[1] = detailsJson(
          1,
          title: longTitle,
          season: current,
          episodes: 1100,
          genres: const ['Slice of Life', 'Award Winning', 'Magical Sex Shift', 'Idols (Female)', 'CGDCT', 'Sci-Fi'],
          synopsis: List.filled(12, 'Una historia larguísima que no cabe en pocas líneas.').join(' '),
          related: const [(3, longTitle, 'alternative_version'), (4, longTitle, 'sequel')],
        );
        api.fullDetailsById[3] = detailsJson(3, title: longTitle, season: spring, mediaType: 'tv_special');

        await tester.pumpWidget(AstreaApp(services: services));
        await tester.pumpAndSettle();

        Future<void> check(String step) async {
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'se desborda en: $step');
        }

        Future<void> checkDetail(String step) async {
          await check(step);
          for (var i = 0; i < 6; i++) {
            await tester.drag(find.byType(Scrollable).last, const Offset(0, -400));
            await check('$step (desplazando)');
          }
          await tester.pageBack();
          await tester.pumpAndSettle();
        }

        await check('Mi lista');
        await tester.tap(find.text(longTitle).first);
        await checkDetail('ficha de un anime de tu lista');
        // Ordenar y filtrar, con los géneros de nombre más largo.
        await tester.tap(find.byTooltip('Ordenar y filtrar'));
        await check('ordenar y filtrar');
        await tester.tap(find.widgetWithText(ChoiceChip, 'Estreno más reciente'));
        await tester.tap(find.widgetWithText(ChoiceChip, '9+'));
        await tester.ensureVisible(find.widgetWithText(FilterChip, 'Chicas lindas haciendo cosas lindas'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilterChip, 'Chicas lindas haciendo cosas lindas'));
        await check('ordenar y filtrar con selección');
        await tester.tap(find.text('Listo'));
        await check('filtros activos');
        await tester.tap(find.text('Limpiar'));
        await tester.pumpAndSettle();

        await tester.longPress(find.text(longTitle).first);
        await check('editar anime');
        await tester.tapAt(const Offset(10, 10)); // cerrar la hoja
        await tester.pumpAndSettle();

        await tester.tap(find.text('Temporadas'));
        await check('Temporadas');
        // Lo que sigue, en cuadrícula: con un anime de tu lista y uno por estrenar.
        await tester.tap(find.byTooltip('Cuadrícula'));
        await check('Temporadas en cuadrícula');
        // Primavera es el nombre más largo.
        for (var i = 0; i < 4 && find.text(spring.label).evaluate().isEmpty; i++) {
          await tester.tap(find.byTooltip('Temporada anterior'));
          await tester.pumpAndSettle();
        }
        expect(find.text(spring.label), findsOneWidget);
        await check('Temporadas con nombre largo');
        await tester.tap(find.text(longTitle).first);
        await checkDetail('ficha de un anime fuera de tu lista');
        await tester.tap(find.byKey(const Key('season-picker')));
        await check('selector de temporada');
        await tester.tapAt(const Offset(10, 10)); // cerrar la hoja
        await tester.pumpAndSettle();

        await tester.tap(find.text('Avisos').last);
        await check('Avisos');
        await tester.tap(find.text('Noticias'));
        await check('Noticias');

        await tester.tap(find.text('Ajustes'));
        await check('Ajustes');

        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        await db.close();
      });
    }
  }

  for (final textScale in [1.0, 1.3]) {
    testWidgets('el nombre de la temporada se ve completo en 360 dp, texto ×$textScale', (tester) async {
      expect(await loadRealFonts(tester), isTrue);
      setPhoneSize(tester, width: 360, textScale: textScale);
      final db = memoryDatabase();
      final api = FakeMalApi();
      await tester.pumpWidget(
        AstreaApp(
          services: AppServices(
            db: db,
            list: MyListRepository(db),
            news: MalNewsFeed(client: MockClient((_) async => http.Response('<rss><channel></channel></rss>', 200))),
            api: api,
            catalog: CatalogService(db, api),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Temporadas'));
      await tester.pumpAndSettle();

      // Las cuatro estaciones; "Primavera" es el nombre más largo.
      var season = AnimeSeason.of(DateTime.now());
      for (var i = 0; i < 4; i++) {
        final label = find.text(season.label);
        expect(tester.renderObject<RenderParagraph>(label).didExceedMaxLines, isFalse, reason: season.label);
        // Ancho en pantalla contra el del texto sin achicar.
        final scale = tester.getRect(label).width / tester.getSize(label).width;
        if (textScale == 1.0) expect(scale, greaterThan(0.9), reason: '${season.label} se achica a $scale');

        await tester.tap(find.byTooltip('Temporada siguiente'));
        await tester.pumpAndSettle();
        season = season.next;
      }

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await db.close();
    });
  }
}
