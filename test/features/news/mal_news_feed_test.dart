import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Misma estructura que https://myanimelist.net/rss/news.xml
const sampleFeed = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:media="http://search.yahoo.com/mrss/">
  <channel><title>News - MyAnimeList</title><item><guid>https://myanimelist.net/news/75043889?_location=rss</guid><title>Manga &#039;Black Night Parade&#039; Gets TV Anime in 2027</title><description>Production company Good Smile Company announced a television anime adaptation of Hikaru Nakamura&amp;#039;s Black Night Parade manga on Friday.</description><media:thumbnail>https://cdn.myanimelist.net/s/common/uploaded_files/example.jpeg</media:thumbnail><pubDate>Fri, 11 Dec 2026 01:41:49 -0800</pubDate><link>https://myanimelist.net/news/75043889?_location=rss</link></item><item><title></title></item></channel>
</rss>''';

void main() {
  test('parsea los items del RSS', () {
    final items = MalNewsFeed.parse(sampleFeed);

    expect(items, hasLength(1));
    final item = items.single;
    expect(item.id, '75043889');
    expect(item.title, "Manga 'Black Night Parade' Gets TV Anime in 2027");
    expect(item.summary, contains("Hikaru Nakamura's Black Night Parade"));
    expect(item.link.toString(), 'https://myanimelist.net/news/75043889');
    expect(item.thumbnail.toString(), 'https://cdn.myanimelist.net/s/common/uploaded_files/example.jpeg');
    expect(item.publishedAt, DateTime.utc(2026, 12, 11, 9, 41, 49));
  });

  test('XML inválido lanza MalNewsFeedException', () {
    expect(() => MalNewsFeed.parse('<rss'), throwsA(isA<MalNewsFeedException>()));
  });

  test('fetch usa el feed y falla con status distinto de 200', () async {
    final ok = MalNewsFeed(client: MockClient((request) async {
      expect(request.url, MalNewsFeed.feedUri);
      return http.Response.bytes(sampleFeed.codeUnits, 200);
    }));
    expect(await ok.fetch(), hasLength(1));

    final failing = MalNewsFeed(client: MockClient((_) async => http.Response('', 503)));
    expect(failing.fetch(), throwsA(isA<MalNewsFeedException>()));
  });

  test('parseRfc822Date convierte a UTC', () {
    expect(parseRfc822Date('Mon, 07 Dec 2026 16:55:44 -0800'), DateTime.utc(2026, 12, 8, 0, 55, 44));
    expect(parseRfc822Date('11 Dec 2026 08:34 GMT'), DateTime.utc(2026, 12, 11, 8, 34));
    expect(parseRfc822Date('no es fecha'), isNull);
  });
}
