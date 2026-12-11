import '../../core/db/database.dart';
import '../../core/mal/mal_api.dart';
import '../../core/mal/mal_models.dart';

/// Trae del catálogo de MAL solo lo que se va a mostrar (una temporada, una
/// búsqueda) y lo deja en la caché local.
class CatalogService {
  CatalogService(this._db, this._api, {DateTime Function()? clock, this.seasonMaxAge = const Duration(hours: 12)})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final MalApi _api;
  final DateTime Function() _clock;
  final Duration seasonMaxAge;

  Stream<List<CatalogItem>> watchSeason(AnimeSeason season) => _db.watchSeason(season);

  /// Descarga la temporada si la copia local tiene más de [seasonMaxAge].
  Future<void> loadSeason(AnimeSeason season, {bool force = false}) async {
    final key = 'season.${season.year}.${season.season.apiValue}';
    final loadedAt = await _db.getDate(key);
    if (!force && loadedAt != null && _clock().difference(loadedAt) < seasonMaxAge) return;

    var offset = 0;
    while (true) {
      final page = await _api.seasonal(season, offset: offset);
      await _db.upsertAnimes(page.items, now: _clock());
      if (!page.hasNext || page.items.isEmpty) break;
      offset += page.items.length;
    }
    await _db.setDate(key, _clock());
  }

  Future<List<MalAnime>> search(String query) async {
    final results = await _api.search(query);
    await _db.upsertAnimes(results, now: _clock());
    return results;
  }
}
