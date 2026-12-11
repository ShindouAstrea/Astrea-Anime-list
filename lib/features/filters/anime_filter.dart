import 'package:flutter/foundation.dart';

import '../../core/db/database.dart';

/// Criterios de orden. Cada pantalla ofrece los que tienen sentido en ella.
enum AnimeSort {
  recent('Actividad reciente'),
  relevance('Relevancia'),
  score('Nota MAL'),
  myScore('Mi nota'),
  popularity('Popularidad'),
  newest('Estreno más reciente'),
  title('Título');

  const AnimeSort(this.label);

  final String label;

  static AnimeSort? parse(String? name) => values.where((s) => s.name == name).firstOrNull;
}

/// Orden y filtros de una lista de animes.
@immutable
class AnimeFilter {
  const AnimeFilter({required this.sort, this.genres = const {}, this.mediaTypes = const {}, this.minScore});

  final AnimeSort sort;

  /// Deben tener todos estos géneros (en inglés, como en MAL).
  final Set<String> genres;

  /// Debe ser de alguno de estos tipos ("tv", "movie"...). Vacío = todos.
  final Set<String> mediaTypes;

  /// Nota MAL mínima.
  final int? minScore;

  /// Notas mínimas que se ofrecen.
  static const minScoreOptions = [6, 7, 8, 9];

  bool get hasFilters => genres.isNotEmpty || mediaTypes.isNotEmpty || minScore != null;

  AnimeFilter copyWith({AnimeSort? sort, Set<String>? genres, Set<String>? mediaTypes, int? Function()? minScore}) =>
      AnimeFilter(
        sort: sort ?? this.sort,
        genres: genres ?? this.genres,
        mediaTypes: mediaTypes ?? this.mediaTypes,
        minScore: minScore == null ? this.minScore : minScore(),
      );

  AnimeFilter withoutFilters() => AnimeFilter(sort: sort);

  bool matches(AnimeRow anime) =>
      genres.every(anime.genres.contains) &&
      (mediaTypes.isEmpty || mediaTypes.contains(anime.mediaType)) &&
      (minScore == null || (anime.mean ?? 0) >= minScore!);

  /// Filtra y ordena [items]. Con [AnimeSort.recent] y [AnimeSort.relevance]
  /// se respeta el orden original. En empates también.
  List<T> apply<T>(Iterable<T> items, {required AnimeRow Function(T) anime, int Function(T)? myScore}) {
    final indexed = [
      for (final (index, item) in items.indexed)
        if (matches(anime(item))) (index, item),
    ];

    int compare((int, T) a, (int, T) b) {
      final animeA = anime(a.$2), animeB = anime(b.$2);
      final result = switch (sort) {
        AnimeSort.recent || AnimeSort.relevance => 0,
        AnimeSort.score => _descending(animeA.mean, animeB.mean),
        AnimeSort.myScore => _descending(myScore?.call(a.$2) ?? 0, myScore?.call(b.$2) ?? 0),
        AnimeSort.popularity => _descending(animeA.members, animeB.members),
        AnimeSort.newest => _descending(animeA.startDate, animeB.startDate),
        AnimeSort.title => animeA.title.toLowerCase().compareTo(animeB.title.toLowerCase()),
      };
      return result != 0 ? result : a.$1.compareTo(b.$1);
    }

    indexed.sort(compare);
    return [for (final (_, item) in indexed) item];
  }

  /// Mayor primero; los que no tienen valor, al final.
  static int _descending(Comparable<Object?>? a, Comparable<Object?>? b) {
    if (a == null || b == null) return a == null ? (b == null ? 0 : 1) : -1;
    return b.compareTo(a);
  }

  @override
  bool operator ==(Object other) =>
      other is AnimeFilter &&
      other.sort == sort &&
      setEquals(other.genres, genres) &&
      setEquals(other.mediaTypes, mediaTypes) &&
      other.minScore == minScore;

  @override
  int get hashCode => Object.hash(sort, Object.hashAllUnordered(genres), Object.hashAllUnordered(mediaTypes), minScore);
}

/// Orden y filtros de una pantalla. El orden elegido se recuerda entre
/// sesiones (si hay [storageKey]); los filtros, no.
class AnimeFilterController extends ValueNotifier<AnimeFilter> {
  AnimeFilterController({required this.sorts, this.storageKey, this._db})
    : super(AnimeFilter(sort: sorts.first));

  /// Los órdenes que ofrece la pantalla; el primero es el predeterminado.
  final List<AnimeSort> sorts;
  final String? storageKey;
  final AppDatabase? _db;

  AnimeSort get defaultSort => sorts.first;

  /// Hay algo distinto de lo predeterminado.
  bool get isCustomized => value.hasFilters || value.sort != defaultSort;

  Future<void> restore() async {
    if (_db == null || storageKey == null) return;
    final saved = AnimeSort.parse(await _db.getValue(storageKey!));
    if (saved != null && sorts.contains(saved)) value = value.copyWith(sort: saved);
  }

  void update(AnimeFilter filter) {
    if (filter.sort != value.sort && _db != null && storageKey != null) {
      _db.setValue(storageKey!, filter.sort.name);
    }
    value = filter;
  }

  void reset() => update(AnimeFilter(sort: defaultSort));
}
