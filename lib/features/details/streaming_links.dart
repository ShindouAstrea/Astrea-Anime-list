import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/db/database.dart';

typedef StreamingLink = ({String name, String url});

/// Plataformas donde se puede ver un anime.
///
/// La API oficial de MAL no las entrega, así que se piden a AniList, que se
/// puede consultar con el id de MAL y enlaza directo a la serie en
/// Crunchyroll, Netflix, etc. La lista no distingue países: que diga Netflix
/// no garantiza que esté en el catálogo de Chile.
class StreamingLinksService {
  StreamingLinksService(this._db, {http.Client? client, DateTime Function()? clock, this.maxAge = const Duration(days: 7)})
    : _client = client ?? http.Client(),
      _clock = clock ?? DateTime.now;

  static final endpoint = Uri.parse('https://graphql.anilist.co');

  static const _query = r'''
query ($idMal: Int) {
  Media(idMal: $idMal, type: ANIME) {
    externalLinks { site url type language }
  }
}''';

  final AppDatabase _db;
  final http.Client _client;
  final DateTime Function() _clock;
  final Duration maxAge;

  /// Consultas en curso, para no repetirlas si la ficha se vuelve a armar.
  final _pending = <int, Future<List<StreamingLink>>>{};

  /// Lo guardado si es reciente; si no, lo pide de nuevo. Sin conexión
  /// devuelve lo guardado aunque sea antiguo.
  Future<List<StreamingLink>> forAnime(int animeId) => _pending[animeId] ??= _load(animeId).whenComplete(() {
    // Con llaves: si devolviera lo quitado (este mismo futuro), se esperaría a sí mismo.
    _pending.remove(animeId);
  });

  Future<List<StreamingLink>> _load(int animeId) async {
    final key = 'streaming.$animeId';
    final cached = _parse(await _db.getValue(key));
    if (cached != null && _clock().difference(cached.at) < maxAge) return cached.links;

    try {
      final links = await _fetch(animeId);
      await _db.setValue(
        key,
        jsonEncode({
          'at': _clock().toUtc().toIso8601String(),
          'links': [for (final link in links) {'name': link.name, 'url': link.url}],
        }),
      );
      return links;
    } catch (_) {
      if (cached != null) return cached.links;
      rethrow;
    }
  }

  Future<List<StreamingLink>> _fetch(int animeId) async {
    final response = await _client
        .post(
          endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'AstreaAnimeList/0.1',
          },
          body: jsonEncode({
            'query': _query,
            'variables': {'idMal': animeId},
          }),
        )
        .timeout(const Duration(seconds: 15));
    // AniList responde 404 cuando no tiene ese anime: no hay plataformas.
    if (response.statusCode == 404) return const [];
    if (response.statusCode != 200) throw http.ClientException('AniList respondió ${response.statusCode}');

    final data = (jsonDecode(response.body) as Map<String, dynamic>)['data'] as Map<String, dynamic>?;
    final media = data?['Media'] as Map<String, dynamic>?;
    final urls = <String>{};
    final streaming = [
      for (final link in (media?['externalLinks'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
        if ((link['type'], link['site'], link['url']) case ('STREAMING', final String site, final String url)
            when !_closed.contains(site) && urls.add(_https(url)))
          (site: site, url: _https(url), language: link['language'] as String?),
    ];
    final ranked = [
      for (final (index, link) in streaming.indexed) (rank: _rank(link.site), index: index, link: link),
    ]..sort((a, b) => a.rank != b.rank ? a.rank.compareTo(b.rank) : a.index.compareTo(b.index));

    // Si una plataforma aparece más de una vez, se distingue por idioma o con un número.
    final perSite = <String, int>{};
    for (final link in streaming) {
      perSite.update(link.site, (n) => n + 1, ifAbsent: () => 1);
    }
    final used = <String, int>{};
    final links = <StreamingLink>[];
    for (final (:link, rank: _, index: _) in ranked) {
      var name = link.language != null && perSite[link.site]! > 1 ? '${link.site} (${link.language})' : link.site;
      final n = used.update(name, (n) => n + 1, ifAbsent: () => 1);
      if (n > 1) name = '$name $n';
      links.add((name: name, url: link.url));
    }
    return links;
  }

  /// Las más usadas primero; el resto, en el orden de AniList.
  static const _preferred = ['Crunchyroll', 'Netflix', 'Amazon Prime Video', 'Disney Plus', 'Max', 'HBO Max', 'HIDIVE', 'YouTube'];

  /// Servicios que ya cerraron (sus enlaces no llevan a ningún lado).
  static const _closed = {'Funimation', 'VRV', 'Wakanim', 'AnimeLab'};

  static int _rank(String site) => switch (_preferred.indexOf(site)) {
    -1 => _preferred.length,
    final i => i,
  };

  /// Los enlaces antiguos usan http: con https las apps los reconocen mejor.
  static String _https(String url) => url.startsWith('http://') ? 'https://${url.substring(7)}' : url;

  static ({DateTime at, List<StreamingLink> links})? _parse(String? json) {
    if (json == null) return null;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return (
        at: DateTime.parse(map['at'] as String),
        links: [
          for (final item in (map['links'] as List<dynamic>).cast<Map<String, dynamic>>())
            (name: item['name'] as String, url: item['url'] as String),
        ],
      );
    } on Object {
      return null;
    }
  }
}
