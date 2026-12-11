import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:astrea_animelist/features/news/presentation/news_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String item(String id, String title) =>
    '<item><title>$title</title><link>https://myanimelist.net/news/$id?_location=rss</link></item>';

final feed = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"><channel>
${item('1', "Manga 'Black Night Parade' Gets TV Anime in 2027")}
${item('2', "'Yami Shibai' 18th Season Announced for Winter 2027")}
${item('3', "'Arcanadea' Announces Supporting Cast, Theme Songs")}
${item('4', "Original TV Anime 'Shirobako' Gets Live-Action Movie in Spring 2027")}
</channel></rss>''';

void main() {
  testWidgets('muestra solo anuncios y permite ver las descartadas', (tester) async {
    final client = MockClient((_) async => http.Response(feed, 200));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: NewsView(feed: MalNewsFeed(client: client)))));
    await tester.pumpAndSettle();

    expect(find.text("Manga 'Black Night Parade' Gets TV Anime in 2027"), findsOneWidget);
    expect(find.text("'Yami Shibai' 18th Season Announced for Winter 2027"), findsOneWidget);
    expect(find.textContaining('Arcanadea'), findsNothing);
    expect(find.textContaining('Shirobako'), findsNothing);

    // Desmarcar "Nueva temporada" oculta ese anuncio.
    await tester.tap(find.widgetWithText(FilterChip, 'Nueva temporada'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Yami Shibai'), findsNothing);

    await tester.tap(find.byTooltip('Ver descartadas'));
    await tester.pumpAndSettle();
    expect(find.text('2 de 4 noticias descartadas por el filtro'), findsOneWidget);
    expect(find.textContaining('Arcanadea'), findsOneWidget);
    expect(find.textContaining('Black Night Parade'), findsNothing);
  });

  testWidgets('muestra error y permite reintentar', (tester) async {
    var calls = 0;
    final client = MockClient((_) async => ++calls == 1 ? http.Response('', 503) : http.Response(feed, 200));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: NewsView(feed: MalNewsFeed(client: client)))));
    await tester.pumpAndSettle();

    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Black Night Parade'), findsOneWidget);
  });
}
