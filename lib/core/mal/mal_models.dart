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
  const RelatedAnime({required this.id, required this.title, required this.relationType});

  final int id;
  final String title;

  /// "sequel", "prequel", "parent_story", "side_story", "spin_off"...
  final String relationType;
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
      related: [
        for (final r in (json['related_anime'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
          RelatedAnime(
            id: (r['node'] as Map<String, dynamic>)['id'] as int,
            title: (r['node'] as Map<String, dynamic>)['title'] as String,
            relationType: r['relation_type'] as String,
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
  final List<RelatedAnime> related;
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
