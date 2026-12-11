import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../core/db/database.dart';
import '../../core/mal/mal_api.dart';
import '../../core/mal/mal_models.dart';

class AnnouncementRefreshResult {
  const AnnouncementRefreshResult({
    required this.checked,
    required this.newAnime,
    required this.sequels,
    required this.releaseDates,
    this.baseline = false,
    this.skipped = false,
  });

  const AnnouncementRefreshResult.skipped()
    : this(checked: 0, newAnime: 0, sequels: 0, releaseDates: 0, skipped: true);

  final int checked;
  final int newAnime;
  final int sequels;
  final int releaseDates;

  /// Primera revisión: solo se guarda el estado inicial, sin generar avisos.
  final bool baseline;

  /// No se revisó porque la última revisión es reciente.
  final bool skipped;

  int get total => newAnime + sequels + releaseDates;
}

/// Detecta anuncios comparando el catálogo de MAL con la revisión anterior.
///
/// No depende de cómo esté redactada una noticia ni de abrir la app a diario:
/// compara estados, así que aunque pasen semanas no se pierde ningún anuncio.
///
/// - **Anime anunciado:** un ID que no estaba en la revisión anterior.
/// - **Secuela de tu lista:** un anime nuevo cuya precuela está en tu lista.
/// - **Fecha confirmada:** un anime que recibe temporada de estreno o cambia
///   de temporada (retraso o adelanto).
class AnnouncementService extends ChangeNotifier {
  AnnouncementService(
    this._db,
    this._api, {
    DateTime Function()? clock,
    this.minInterval = const Duration(hours: 12),
    this.maxRelatedLookups = 40,
    this.maxUpcomingPages = 8,
  }) : _clock = clock ?? DateTime.now;

  static const lastRefreshKey = 'announcements.lastRefresh';

  /// Relaciones que convierten un anime nuevo en continuación de otro.
  static const _sequelRelations = {'prequel', 'parent_story', 'full_story'};

  final AppDatabase _db;
  final MalApi _api;
  final DateTime Function() _clock;

  /// Tiempo mínimo entre revisiones automáticas.
  final Duration minInterval;

  /// Máximo de animes nuevos a los que se les buscan precuelas por revisión
  /// (1 petición cada uno). El resto se avisa igual, como anime anunciado.
  final int maxRelatedLookups;
  final int maxUpcomingPages;

  Future<AnnouncementRefreshResult>? _running;

  bool get isRefreshing => _running != null;

  Future<AnnouncementRefreshResult> refresh({bool force = false}) {
    final running = _running ??= _refresh(force: force).whenComplete(() {
      _running = null;
      notifyListeners();
    });
    notifyListeners();
    return running;
  }

  Future<AnnouncementRefreshResult> _refresh({required bool force}) async {
    final now = _clock();
    final last = await _db.getDate(lastRefreshKey);
    if (!force && last != null && now.difference(last) < minInterval) {
      return const AnnouncementRefreshResult.skipped();
    }

    final catalog = await _fetchCatalog(AnimeSeason.of(now));
    final previous = await _db.snapshot();
    final baseline = previous.isEmpty;

    await _db.upsertAnimes(catalog.values, now: now);

    final announcements = <AnnouncementsCompanion>[];
    var newAnime = 0, sequels = 0, releaseDates = 0;

    if (!baseline) {
      final myList = await _db.listAnimeIds();
      var lookups = 0;

      for (final anime in catalog.values) {
        if (ignoredMediaTypes.contains(anime.mediaType)) continue;
        final before = previous[anime.id];
        if (before == null) {
          int? prequelId;
          if (lookups < maxRelatedLookups) {
            lookups++;
            prequelId = await _prequelInList(anime.id, myList);
          }
          if (prequelId != null) {
            sequels++;
            announcements.add(_announcement(AnnouncementKind.sequel, anime, now, relatedAnimeId: prequelId));
          } else {
            newAnime++;
            announcements.add(_announcement(AnnouncementKind.newAnime, anime, now));
          }
        } else if (_seasonChange(before, anime) case final detail?) {
          releaseDates++;
          announcements.add(_announcement(AnnouncementKind.releaseDate, anime, now, detail: detail));
        }
      }
    }

    await _db.addAnnouncements(announcements);
    await _db.saveSnapshot(catalog.values);
    await _db.setDate(lastRefreshKey, now);

    return AnnouncementRefreshResult(
      checked: catalog.length,
      newAnime: newAnime,
      sequels: sequels,
      releaseDates: releaseDates,
      baseline: baseline,
    );
  }

  /// Temporada actual, la siguiente y todo lo anunciado sin estrenar.
  Future<Map<int, MalAnime>> _fetchCatalog(AnimeSeason current) async {
    final catalog = <int, MalAnime>{};
    for (final season in [current, current.next]) {
      for (final anime in (await _api.seasonal(season)).items) {
        catalog[anime.id] = anime;
      }
    }
    for (var page = 0; page < maxUpcomingPages; page++) {
      final result = await _api.ranking('upcoming', offset: page * 500);
      for (final anime in result.items) {
        catalog[anime.id] = anime;
      }
      if (!result.hasNext) break;
    }
    return catalog;
  }

  Future<int?> _prequelInList(int animeId, Set<int> myList) async {
    try {
      final details = await _api.details(animeId, withRelated: true);
      for (final related in details.related) {
        if (_sequelRelations.contains(related.relationType) && myList.contains(related.id)) return related.id;
      }
    } on MalApiException catch (e) {
      debugPrint('No se pudieron revisar las precuelas de $animeId: $e');
    }
    return null;
  }

  /// "Primavera 2027" si recién se confirmó, "Invierno 2027 → Primavera 2027"
  /// si cambió. Null si no hubo cambio de temporada.
  static String? _seasonChange(SnapshotRow before, MalAnime now) {
    final after = now.startSeason;
    if (after == null) return null;
    if (before.seasonYear == null || before.season == null) return after.label;
    final previous = AnimeSeason(before.seasonYear!, before.season!);
    return previous == after ? null : '${previous.label} → ${after.label}';
  }

  static AnnouncementsCompanion _announcement(
    AnnouncementKind kind,
    MalAnime anime,
    DateTime now, {
    String? detail,
    int? relatedAnimeId,
  }) => AnnouncementsCompanion.insert(
    kind: kind,
    animeId: anime.id,
    relatedAnimeId: Value(relatedAnimeId),
    detail: detail ?? anime.startSeason?.label ?? 'Sin fecha',
    createdAt: now.toUtc(),
  );
}
