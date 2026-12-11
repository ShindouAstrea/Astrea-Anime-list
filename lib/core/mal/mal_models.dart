/// Modelos de la API v2 de MyAnimeList (solo los campos que usa la app).
library;

/// Tipos de "anime" que MAL registra pero que no interesan: videos musicales,
/// comerciales y promos. Se ocultan de temporadas y avisos.
const ignoredMediaTypes = {'music', 'cm', 'pv'};

/// Estado de un anime en tu lista.
enum ListStatus {
  watching('watching', 'Viendo'),
  completed('completed', 'Completado'),
  onHold('on_hold', 'En pausa'),
  dropped('dropped', 'Abandonado'),
  planToWatch('plan_to_watch', 'Pendiente');

  const ListStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ListStatus? fromApi(String? value) => values.where((s) => s.apiValue == value).firstOrNull;
}

/// Estado de emisión del anime.
enum AiringStatus {
  finished('finished_airing', 'Finalizado'),
  airing('currently_airing', 'En emisión'),
  notYetAired('not_yet_aired', 'Por estrenar');

  const AiringStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static AiringStatus? fromApi(String? value) => values.where((s) => s.apiValue == value).firstOrNull;
}

/// Temporadas de anime (calendario japonés: invierno = enero a marzo).
enum Season {
  winter('winter', 'Invierno', 'ene–mar'),
  spring('spring', 'Primavera', 'abr–jun'),
  summer('summer', 'Verano', 'jul–sep'),
  fall('fall', 'Otoño', 'oct–dic');

  const Season(this.apiValue, this.label, this.months);

  final String apiValue;
  final String label;
  final String months;

  static Season? fromApi(String? value) => values.where((s) => s.apiValue == value).firstOrNull;
}

class AnimeSeason implements Comparable<AnimeSeason> {
  const AnimeSeason(this.year, this.season);

  factory AnimeSeason.of(DateTime date) => AnimeSeason(date.year, Season.values[(date.month - 1) ~/ 3]);

  final int year;
  final Season season;

  AnimeSeason get next =>
      season == Season.fall ? AnimeSeason(year + 1, Season.winter) : AnimeSeason(year, Season.values[season.index + 1]);

  AnimeSeason get previous =>
      season == Season.winter ? AnimeSeason(year - 1, Season.fall) : AnimeSeason(year, Season.values[season.index - 1]);

  String get label => '${season.label} $year';

  @override
  int compareTo(AnimeSeason other) =>
      year != other.year ? year.compareTo(other.year) : season.index.compareTo(other.season.index);

  @override
  bool operator ==(Object other) => other is AnimeSeason && other.year == year && other.season == season;

  @override
  int get hashCode => Object.hash(year, season);

  @override
  String toString() => label;
}

class RelatedAnime {
  const RelatedAnime({required this.id, required this.title, required this.relationType, this.imageUrl});

  final int id;
  final String title;

  /// "sequel", "prequel", "parent_story", "side_story", "spin_off"...
  final String relationType;
  final String? imageUrl;
}

class MalAnime {
  const MalAnime({
    required this.id,
    required this.title,
    this.englishTitle,
    this.imageUrl,
    this.mediaType,
    this.status,
    this.numEpisodes,
    this.startSeason,
    this.startDate,
    this.mean,
    this.genres = const [],
    this.members,
    this.related = const [],
  });

  factory MalAnime.fromJson(Map<String, dynamic> json) {
    final picture = json['main_picture'] as Map<String, dynamic>?;
    final season = json['start_season'] as Map<String, dynamic>?;
    final seasonName = Season.fromApi(season?['season'] as String?);
    final english = (json['alternative_titles'] as Map<String, dynamic>?)?['en'] as String?;
    final episodes = json['num_episodes'] as int?;

    return MalAnime(
      id: json['id'] as int,
      title: json['title'] as String,
      englishTitle: english == null || english.isEmpty ? null : english,
      imageUrl: (picture?['medium'] ?? picture?['large']) as String?,
      mediaType: json['media_type'] as String?,
      status: AiringStatus.fromApi(json['status'] as String?),
      // MAL usa 0 cuando aún no se sabe cuántos episodios tendrá.
      numEpisodes: episodes == null || episodes == 0 ? null : episodes,
      startSeason: season == null || seasonName == null ? null : AnimeSeason(season['year'] as int, seasonName),
      startDate: json['start_date'] as String?,
      mean: (json['mean'] as num?)?.toDouble(),
      genres: [
        for (final genre in (json['genres'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          genre['name'] as String,
      ],
      members: json['num_list_users'] as int?,
      related: [
        for (final r in (json['related_anime'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          if (r['node'] case final Map<String, dynamic> node)
            RelatedAnime(
              id: node['id'] as int,
              title: node['title'] as String,
              relationType: r['relation_type'] as String,
              imageUrl: (node['main_picture'] as Map<String, dynamic>?)?['medium'] as String?,
            ),
      ],
    );
  }

  final int id;
  final String title;
  final String? englishTitle;
  final String? imageUrl;

  /// "tv", "movie", "ova", "ona", "special"...
  final String? mediaType;
  final AiringStatus? status;
  final int? numEpisodes;
  final AnimeSeason? startSeason;

  /// Puede venir incompleta: "2027", "2027-04" o "2027-04-10".
  final String? startDate;
  final double? mean;

  /// En inglés, como los entrega MAL ("Action", "Slice of Life").
  final List<String> genres;

  /// Personas que lo tienen en su lista: mide la popularidad.
  final int? members;
  final List<RelatedAnime> related;
}

/// Día y hora de emisión en Japón (JST).
class Broadcast {
  const Broadcast({required this.weekday, this.time});

  /// 1 = lunes … 7 = domingo, como [DateTime.weekday].
  final int weekday;

  /// "01:30". MAL a veces no la tiene.
  final String? time;

  static const _days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

  static Broadcast? fromJson(Map<String, dynamic>? json) {
    final day = _days.indexOf(json?['day_of_the_week'] as String? ?? '');
    if (day < 0) return null;
    return Broadcast(weekday: day + 1, time: json!['start_time'] as String?);
  }

  /// La misma emisión en la zona horaria con desfase [utcOffset] (por defecto,
  /// la del teléfono). Puede caer en otro día: las 01:30 del domingo en Japón
  /// son las 13:30 del sábado en Chile.
  ({int weekday, String? time}) toLocal([Duration? utcOffset]) {
    final parts = time?.split(':');
    final hour = parts == null ? null : int.tryParse(parts.first);
    if (hour == null) return (weekday: weekday, time: null);
    final minute = parts!.length < 2 ? 0 : int.tryParse(parts[1]) ?? 0;

    // El 1 de enero de 2024 fue lunes: sirve de semana de referencia.
    final jst = DateTime.utc(2024, 1, weekday, hour, minute);
    final local = jst.subtract(const Duration(hours: 9)).add(utcOffset ?? DateTime.now().timeZoneOffset);
    String two(int n) => n.toString().padLeft(2, '0');
    return (weekday: local.weekday, time: '${two(local.hour)}:${two(local.minute)}');
  }
}

/// Ficha completa de un anime (`GET /anime/{id}` con todos los campos útiles).
class MalAnimeDetails {
  const MalAnimeDetails({
    required this.anime,
    required this.raw,
    this.largeImageUrl,
    this.japaneseTitle,
    this.synopsis,
    this.studios = const [],
    this.source,
    this.rating,
    this.episodeDuration,
    this.endDate,
    this.broadcast,
    this.rank,
    this.popularity,
  });

  factory MalAnimeDetails.fromJson(Map<String, dynamic> json) {
    final japanese = (json['alternative_titles'] as Map<String, dynamic>?)?['ja'] as String?;
    final duration = json['average_episode_duration'] as int?;
    List<String> names(String key) => [
      for (final item in (json[key] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>()) item['name'] as String,
    ];

    return MalAnimeDetails(
      anime: MalAnime.fromJson(json),
      raw: json,
      largeImageUrl: (json['main_picture'] as Map<String, dynamic>?)?['large'] as String?,
      japaneseTitle: japanese == null || japanese.isEmpty ? null : japanese,
      synopsis: _cleanSynopsis(json['synopsis'] as String?),
      studios: names('studios'),
      source: json['source'] as String?,
      rating: json['rating'] as String?,
      episodeDuration: duration == null || duration == 0 ? null : Duration(seconds: duration),
      endDate: json['end_date'] as String?,
      broadcast: Broadcast.fromJson(json['broadcast'] as Map<String, dynamic>?),
      rank: json['rank'] as int?,
      popularity: json['popularity'] as int?,
    );
  }

  final MalAnime anime;

  /// La respuesta tal como llegó, para guardarla en la caché.
  final Map<String, dynamic> raw;
  final String? largeImageUrl;
  final String? japaneseTitle;

  /// En inglés: MAL no tiene sinopsis en otros idiomas.
  final String? synopsis;
  final List<String> studios;

  /// "manga", "light_novel", "original"...
  final String? source;

  /// "g", "pg", "pg_13", "r", "r+", "rx".
  final String? rating;
  final Duration? episodeDuration;
  final String? endDate;
  final Broadcast? broadcast;
  final int? rank;
  final int? popularity;

  List<String> get genres => anime.genres;
  int? get members => anime.members;
  List<RelatedAnime> get related => anime.related;

  /// Quita la firma "[Written by MAL Rewrite]" y los espacios sobrantes.
  static String? _cleanSynopsis(String? text) {
    final clean = text?.replaceAll(RegExp(r'\s*\[Written by MAL Rewrite\]\s*$'), '').trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}

class MyListStatus {
  const MyListStatus({
    required this.status,
    required this.updatedAt,
    this.score = 0,
    this.episodesWatched = 0,
    this.isRewatching = false,
  });

  factory MyListStatus.fromJson(Map<String, dynamic> json) => MyListStatus(
    status: ListStatus.fromApi(json['status'] as String?) ?? ListStatus.planToWatch,
    score: json['score'] as int? ?? 0,
    episodesWatched: json['num_episodes_watched'] as int? ?? 0,
    isRewatching: json['is_rewatching'] as bool? ?? false,
    updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
  );

  final ListStatus status;
  final int score;
  final int episodesWatched;
  final bool isRewatching;
  final DateTime updatedAt;
}

/// Un anime de tu lista tal como viene de `GET /users/@me/animelist`.
typedef MalListItem = ({MalAnime anime, MyListStatus status});

class MalPage<T> {
  const MalPage(this.items, {required this.hasNext});

  final List<T> items;
  final bool hasNext;
}
