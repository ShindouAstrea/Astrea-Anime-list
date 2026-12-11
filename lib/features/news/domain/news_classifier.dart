/// Filtro de noticias: decide si un titular de MAL es un anuncio que nos
/// interesa (anime nuevo, nueva temporada, fecha confirmada) o "basura"
/// (cast, promos, juegos, live-action, figuras, etc.).
///
/// El RSS de MAL no trae etiquetas ni IDs de anime, solo el titular, así que
/// la clasificación es por reglas sobre el texto. Los titulares de MAL siguen
/// un formato bastante estable ("Manga 'X' Gets TV Anime in 2027",
/// "'X' 2nd Season Announced"), por eso las reglas funcionan bien.
library;

/// Tipos de noticia que nos interesan. Todo lo demás es [irrelevant].
enum NewsCategory {
  /// Se anunció un anime nuevo: adaptación, anime original o película.
  newAnime('Anime anunciado'),

  /// Se anunció una nueva temporada o secuela de un anime existente.
  newSeason('Nueva temporada'),

  /// Se confirmó (o cambió) cuándo se estrena un anime.
  releaseWindow('Fecha confirmada'),

  /// Cualquier otra cosa: cast, promos, juegos, live-action...
  irrelevant('Descartada');

  const NewsCategory(this.label);

  final String label;
}

class NewsClassification {
  const NewsClassification(
    this.category, {
    this.titles = const [],
    this.rule,
  });

  final NewsCategory category;

  /// Títulos que venían entre comillas en el titular. Sirven para buscar el
  /// anime en MAL (`GET /anime?q=...`) y agregarlo a la lista.
  final List<String> titles;

  /// Nombre de la regla que decidió la categoría, para depurar el filtro.
  final String? rule;

  bool get isRelevant => category != NewsCategory.irrelevant;

  @override
  String toString() => 'NewsClassification($category, rule: $rule, titles: $titles)';
}

class NewsClassifier {
  const NewsClassifier();

  NewsClassification classify(String headline) {
    final titles = extractTitles(headline);
    final text = _normalize(headline);

    for (final rule in _exclusions) {
      if (rule.pattern.hasMatch(text)) {
        return NewsClassification(NewsCategory.irrelevant, titles: titles, rule: rule.name);
      }
    }

    for (final rule in _rules) {
      if (!rule.pattern.hasMatch(text)) continue;
      if (rule.category == NewsCategory.releaseWindow && _isAboutOtherMedia(text)) {
        return NewsClassification(NewsCategory.irrelevant, titles: titles, rule: 'other-media');
      }
      return NewsClassification(rule.category, titles: titles, rule: rule.name);
    }

    return NewsClassification(NewsCategory.irrelevant, titles: titles);
  }

  /// Extrae los títulos entre comillas ('X', "X", ‘X’, “X”).
  static List<String> extractTitles(String headline) => [
    for (final pattern in _quotePatterns)
      for (final match in pattern.allMatches(headline)) match.group(1)!.trim(),
  ];

  /// Pasa a minúsculas, unifica guiones y reemplaza cada título entre comillas
  /// por «» para que palabras del propio título ("2nd Season", "Part 2") no
  /// activen reglas.
  static String _normalize(String headline) {
    var text = headline.replaceAll(RegExp(r'[‐-―]'), '-');
    for (final pattern in _quotePatterns) {
      text = text.replaceAll(pattern, _title);
    }
    return text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static bool _isAboutOtherMedia(String text) =>
      _otherMedia.hasMatch(text) && !_animeWords.hasMatch(text);
}

const _title = '«»';

// La comilla de apertura no puede ir pegada a una letra y la de cierre no
// puede ir seguida de una, así "Journey's" o "Hell's" no cortan el título.
final _quotePatterns = [
  RegExp(r"(?<![\p{L}\p{N}])'(.+?)'(?![\p{L}\p{N}])", unicode: true),
  RegExp(r'"(.+?)"'),
  RegExp(r'‘(.+?)’(?![\p{L}\p{N}])', unicode: true),
  RegExp(r'“(.+?)”'),
];

class _Rule {
  _Rule(this.name, this.category, String pattern)
    : pattern = RegExp(pattern, caseSensitive: false);

  final String name;
  final NewsCategory category;
  final RegExp pattern;
}

/// Palabras que, justo después de "anime", indican que la noticia NO es un
/// anuncio sino material de algo ya anunciado o un evento.
const _notAnAnnouncement =
    r'(?!\s+(?:expo|japan|nyc|central|awards?|festival|event|panel|stage|booth|'
    r'cafe|collab\w*|promo\w*|pv|trailer|teaser|visual|key|cast|staff|theme|'
    r'song|opening|ending|music|ost|blu-?ray|dvd|stream\w*|screening))';

const _season =
    r'(?:(?:\d+(?:st|nd|rd|th)|second|third|fourth|fifth|sixth|seventh|eighth|'
    r'ninth|tenth|final|new|next|another)\s+(?:tv\s+|anime\s+)?(?:season|cour)'
    r'|season\s+\d+'
    r'|(?:anime\s+)?sequel(?:\s+(?:anime|series|film|movie|season))?)';

const _announced =
    r'(?:is\s+|was\s+|has\s+been\s+)?(?:officially\s+)?'
    r'(?:announced|confirmed|green-?lit|greenlit|in\s+(?:production|the\s+works))\b';

const _when =
    r'(?:(?:early|late|mid-?)\s*)?(?:winter|spring|summer|fall|autumn|january|'
    r'february|march|april|may|june|july|august|september|october|november|'
    r'december|20\d\d)\b';

final _exclusions = [
  _Rule('live-action', NewsCategory.irrelevant, r'\blive[- ]action\b'),
  _Rule('stage', NewsCategory.irrelevant, r'\bstage\s+(?:play|musical|adaptation|show)\b|\bmusical\b'),
  _Rule('obituary', NewsCategory.irrelevant, r'\b(?:dies|died|passe[sd]\s+away)\b'),
];

// El orden importa: gana la primera regla que coincide.
final _rules = [
  // "'X' Announces 2nd Season", "'X' Gets Sequel Anime"
  _Rule(
    'season-gets',
    NewsCategory.newSeason,
    r'\b(?:gets|receives|announces|confirms|green-?lights)\s+(?:an?\s+|its\s+|the\s+)?'
        '$_season'
        r'\b(?!\s+(?:promo\w*|pv|trailer|teaser|visual|cast|staff|theme|song|opening|ending|key))',
  ),
  // "'X' 18th Season Announced for Winter 2027", "Season 3 Confirmed"
  _Rule('season-announced', NewsCategory.newSeason, '\\b$_season\\s+$_announced'),
  // "Manga 'X' Gets TV Anime in 2027", "Light Novel 'X' Receives Anime Adaptation"
  _Rule(
    'anime-gets',
    NewsCategory.newAnime,
    r'\b(?:gets|receives|inspires|announces|confirms|green-?lights)\s+'
        r'(?:an?\s+|its\s+)?(?:new\s+|original\s+|first\s+)?(?:tv\s+|television\s+|short\s+)?'
        'anime\\b$_notAnAnnouncement',
  ),
  // "TV Anime 'X' Announced", "Original Anime 'X' Announced for Spring 2027"
  _Rule(
    'anime-announced',
    NewsCategory.newAnime,
    r'\banime(?:\s+(?:adaptation|series|film|movie|project|special))?\s+'
        '(?:of\\s+)?(?:$_title\\s+)?$_announced',
  ),
  // "'X' Season 3 Set for January 2027", "'X' Delayed to 2027"
  _Rule(
    'release-set',
    NewsCategory.releaseWindow,
    r'\b(?:premieres?|to\s+premiere|airs|to\s+air|debuts?|to\s+debut|set\s+for|'
        r'slated\s+for|scheduled\s+for|announced\s+for|confirmed\s+for|'
        r'(?:delayed|postponed)\s+(?:to|until)|pushed\s+(?:back\s+)?to|moves?\s+to|'
        r'returns?\s+(?:in|on))\s+(?:in\s+|on\s+|for\s+)?'
        '$_when',
  ),
  // "'X' Reveals Premiere Date", "Premiere Date Announced"
  _Rule(
    'release-date',
    NewsCategory.releaseWindow,
    r'\b(?:reveals|announces|confirms|unveils|sets|announced|confirmed|revealed)\b.*'
        r'\b(?:premiere|release|broadcast|airing|debut)\s+(?:date|window|month|year|season|period)\b'
        r'|\b(?:premiere|release|broadcast|airing|debut)\s+(?:date|window|month|year|season|period)\s+'
        r'(?:is\s+)?(?:announced|confirmed|revealed|set)\b',
  ),
  // "..., January 2027 Premiere"
  _Rule(
    'release-tagline',
    NewsCategory.releaseWindow,
    '\\b$_when\\s+(?:20\\d\\d\\s+)?(?:premiere|debut|broadcast)\\b',
  ),
];

final _otherMedia = RegExp(
  r'\b(?:game|manga|novel|volume|figure|blu-?ray|dvd|concert|event|exhibition|'
  r'cafe|collab\w*|album|single|book|artbook)\b',
);

final _animeWords = RegExp(r'\b(?:anime|season|cour|sequel|film|movie|episode|series)\b');
