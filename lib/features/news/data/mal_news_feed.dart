import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../domain/news_item.dart';

/// Lee el RSS público de noticias de MyAnimeList.
///
/// El feed trae solo las últimas ~20 noticias (unos 3-4 días), sin etiquetas ni
/// IDs de anime. Con revisarlo una vez al día basta para no perder ninguna.
class MalNewsFeed {
  MalNewsFeed({http.Client? client}) : _client = client ?? http.Client();

  static final feedUri = Uri.parse('https://myanimelist.net/rss/news.xml');

  final http.Client _client;

  Future<List<NewsItem>> fetch() async {
    final response = await _client.get(
      feedUri,
      headers: const {'User-Agent': 'AstreaAnimeList/0.1', 'Accept': 'application/rss+xml, application/xml'},
    );
    if (response.statusCode != 200) {
      throw MalNewsFeedException('El feed respondió ${response.statusCode}');
    }
    return parse(utf8.decode(response.bodyBytes));
  }

  void close() => _client.close();

  static List<NewsItem> parse(String xml) {
    final XmlDocument document;
    try {
      document = XmlDocument.parse(xml);
    } on XmlException catch (e) {
      throw MalNewsFeedException('El feed no es XML válido: ${e.message}');
    }

    return [for (final item in document.findAllElements('item')) ?_parseItem(item)];
  }

  static NewsItem? _parseItem(XmlElement item) {
    String? text(String name) => item.getElement(name)?.innerText.trim();

    final title = text('title');
    final link = Uri.tryParse(text('link') ?? text('guid') ?? '');
    if (title == null || title.isEmpty || link == null || !link.hasScheme) return null;

    final thumbnail = text('media:thumbnail');
    return NewsItem(
      id: link.pathSegments.isNotEmpty ? link.pathSegments.last : link.toString(),
      title: decodeHtmlEntities(title),
      summary: decodeHtmlEntities(text('description') ?? ''),
      // Se quita "?_location=rss" para guardar un enlace limpio.
      link: Uri(scheme: link.scheme, host: link.host, path: link.path),
      thumbnail: thumbnail == null || thumbnail.isEmpty ? null : Uri.tryParse(thumbnail),
      publishedAt: parseRfc822Date(text('pubDate')),
    );
  }
}

class MalNewsFeedException implements Exception {
  MalNewsFeedException(this.message);

  final String message;

  @override
  String toString() => 'MalNewsFeedException: $message';
}

/// El RSS de MAL escapa dos veces algunos textos ("&amp;#039;"), así que tras
/// el parseo XML todavía quedan entidades HTML.
String decodeHtmlEntities(String input) => input.replaceAllMapped(
  RegExp(r'&(#x[0-9a-fA-F]+|#\d+|amp|quot|apos|lt|gt|nbsp);'),
  (m) {
    final entity = m.group(1)!;
    if (entity.startsWith('#x')) return String.fromCharCode(int.parse(entity.substring(2), radix: 16));
    if (entity.startsWith('#')) return String.fromCharCode(int.parse(entity.substring(1)));
    return const {'amp': '&', 'quot': '"', 'apos': "'", 'lt': '<', 'gt': '>', 'nbsp': ' '}[entity]!;
  },
);

/// Parsea fechas RFC 822 como "Fri, 11 Dec 2026 08:34:00 -0800" (en UTC).
DateTime? parseRfc822Date(String? input) {
  if (input == null) return null;
  final m = RegExp(
    r'^(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?\s*([+-]\d{4}|GMT|UTC|Z)?$',
  ).firstMatch(input.trim());
  if (m == null) return null;

  const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  final month = months.indexOf(m.group(2)!.toLowerCase()) + 1;
  if (month == 0) return null;

  var offsetMinutes = 0;
  final zone = m.group(7);
  if (zone != null && (zone.startsWith('+') || zone.startsWith('-'))) {
    final sign = zone.startsWith('-') ? -1 : 1;
    offsetMinutes = sign * (int.parse(zone.substring(1, 3)) * 60 + int.parse(zone.substring(3, 5)));
  }

  return DateTime.utc(
    int.parse(m.group(3)!),
    month,
    int.parse(m.group(1)!),
    int.parse(m.group(4)!),
    int.parse(m.group(5)!),
    int.parse(m.group(6) ?? '0'),
  ).subtract(Duration(minutes: offsetMinutes));
}
