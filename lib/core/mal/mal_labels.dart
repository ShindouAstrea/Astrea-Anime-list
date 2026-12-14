/// Textos en español para los valores que MAL entrega en inglés.
library;

const _mediaTypes = {
  'tv': 'TV',
  'movie': 'Película',
  'ova': 'OVA',
  'ona': 'ONA',
  'special': 'Especial',
  'tv_special': 'Especial de TV',
  'music': 'Música',
  'cm': 'Comercial',
  'pv': 'Promo',
};

String mediaTypeLabel(String type) => _mediaTypes[type] ?? type.toUpperCase();

const _sources = {
  'original': 'Original',
  'manga': 'Manga',
  '4_koma_manga': 'Manga 4-koma',
  'web_manga': 'Manga web',
  'digital_manga': 'Manga digital',
  'novel': 'Novela',
  'light_novel': 'Novela ligera',
  'web_novel': 'Novela web',
  'visual_novel': 'Novela visual',
  'game': 'Videojuego',
  'card_game': 'Juego de cartas',
  'book': 'Libro',
  'picture_book': 'Libro ilustrado',
  'radio': 'Radio',
  'music': 'Música',
  'mixed_media': 'Multimedia',
  'other': 'Otro',
};

String sourceLabel(String source) => _sources[source] ?? source.replaceAll('_', ' ');

const _ratings = {
  'g': 'Todo público',
  'pg': 'Infantil',
  'pg_13': '+13',
  'r': '+17 (violencia y lenguaje)',
  'r+': '+17 (desnudos leves)',
  'rx': '+18',
};

String ratingLabel(String rating) => _ratings[rating] ?? rating.toUpperCase();

/// Qué es *este* anime respecto de su precuela o su secuela. MAL dice qué es
/// el otro: si el relacionado es su "prequel", este anime es su secuela.
const continuityLabels = {
  'prequel': 'Secuela de',
  'sequel': 'Precuela de',
};

/// Las demás relaciones entre animes, en el orden en que se muestran.
const relationLabels = {
  'parent_story': 'Historia principal',
  'full_story': 'Historia completa',
  'side_story': 'Historia paralela',
  'spin_off': 'Spin-off',
  'alternative_setting': 'Universo alternativo',
  'alternative_version': 'Versión alternativa',
  'summary': 'Resumen',
};

/// Géneros, temas y demografías de MAL. Los que no están se muestran tal cual.
const _genres = {
  // Géneros
  'Action': 'Acción',
  'Adventure': 'Aventura',
  'Avant Garde': 'Vanguardia',
  'Award Winning': 'Premiado',
  'Comedy': 'Comedia',
  'Drama': 'Drama',
  'Fantasy': 'Fantasía',
  'Gourmet': 'Gastronomía',
  'Horror': 'Terror',
  'Mystery': 'Misterio',
  'Romance': 'Romance',
  'Sci-Fi': 'Ciencia ficción',
  'Slice of Life': 'Recuentos de la vida',
  'Sports': 'Deportes',
  'Supernatural': 'Sobrenatural',
  'Suspense': 'Suspenso',
  'Erotica': 'Erótico',
  // Temas
  'Adult Cast': 'Elenco adulto',
  'Anthropomorphic': 'Antropomórfico',
  'CGDCT': 'Chicas lindas haciendo cosas lindas',
  'Childcare': 'Crianza',
  'Combat Sports': 'Deportes de combate',
  'Delinquents': 'Delincuentes',
  'Detective': 'Detectives',
  'Educational': 'Educativo',
  'Gag Humor': 'Humor absurdo',
  'High Stakes Game': 'Juegos de alto riesgo',
  'Historical': 'Histórico',
  'Idols (Female)': 'Idols (chicas)',
  'Idols (Male)': 'Idols (chicos)',
  'Love Polygon': 'Triángulo amoroso',
  'Love Status Quo': 'Romance estancado',
  'Magical Sex Shift': 'Cambio de sexo mágico',
  'Martial Arts': 'Artes marciales',
  'Medical': 'Medicina',
  'Military': 'Militar',
  'Music': 'Música',
  'Mythology': 'Mitología',
  'Organized Crime': 'Crimen organizado',
  'Otaku Culture': 'Cultura otaku',
  'Parody': 'Parodia',
  'Performing Arts': 'Artes escénicas',
  'Pets': 'Mascotas',
  'Psychological': 'Psicológico',
  'Racing': 'Carreras',
  'Reincarnation': 'Reencarnación',
  'Reverse Harem': 'Harem inverso',
  'Romantic Subtext': 'Subtexto romántico',
  'School': 'Escolar',
  'Showbiz': 'Farándula',
  'Space': 'Espacio',
  'Strategy Game': 'Juegos de estrategia',
  'Super Power': 'Superpoderes',
  'Survival': 'Supervivencia',
  'Team Sports': 'Deportes de equipo',
  'Time Travel': 'Viajes en el tiempo',
  'Urban Fantasy': 'Fantasía urbana',
  'Vampire': 'Vampiros',
  'Video Game': 'Videojuegos',
  'Villainess': 'Villana',
  'Visual Arts': 'Artes visuales',
  'Workplace': 'Trabajo',
  // Demografías
  'Kids': 'Infantil',
};

String genreLabel(String genre) => _genres[genre] ?? genre;

const _months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

/// "2027-04-10" → "10 abr 2027", "2027-04" → "abr 2027", "2027" → "2027".
String formatMalDate(String date) {
  final parts = date.split('-');
  final month = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (month == null || month < 1 || month > 12) return parts.first;
  final day = parts.length > 2 ? int.tryParse(parts[2]) : null;
  return [?day, _months[month - 1], parts.first].join(' ');
}

const _weekdays = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábados', 'domingos'];

/// 1 = lunes … 7 = domingo. En plural: "los sábados".
String weekdayLabel(int weekday) => _weekdays[weekday - 1];

/// 1234567 → "1.234.567".
String formatThousands(int value) =>
    value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
