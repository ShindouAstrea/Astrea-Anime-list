import 'dart:convert';

import '../../core/db/database.dart';
import '../../core/mal/mal_api.dart';
import '../../core/mal/mal_models.dart';

typedef CachedDetails = ({MalAnimeDetails details, DateTime fetchedAt});

/// Fichas completas de los animes. Se descargan al abrirlas y quedan en la
/// base local, así que la segunda vez se ven al instante y sin conexión.
class AnimeDetailsService {
  AnimeDetailsService(this._db, this._api, {DateTime Function()? clock, this.maxAge = const Duration(days: 3)})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;

  /// Null si no hay Client ID: solo se pueden ver las fichas ya guardadas.
  final MalApi? _api;
  final DateTime Function() _clock;

  /// Pasado este tiempo, la ficha se vuelve a descargar (nota, episodios y
  /// fechas cambian mientras el anime se emite).
  final Duration maxAge;

  bool get canFetch => _api != null;

  Stream<AnimeRow?> watchAnime(int animeId) => _db.watchAnime(animeId);

  Future<CachedDetails?> cached(int animeId) async {
    final row = await _db.animeDetails(animeId);
    if (row == null) return null;
    try {
      return (details: MalAnimeDetails.fromJson(jsonDecode(row.json) as Map<String, dynamic>), fetchedAt: row.fetchedAt);
    } on Object {
      return null; // Guardada por una versión anterior con otro formato: se vuelve a pedir.
    }
  }

  bool isStale(CachedDetails cached) => _clock().difference(cached.fetchedAt) > maxAge;

  /// Descarga la ficha y actualiza también los datos básicos del anime
  /// (nota, episodios, temporada) que usan las listas.
  Future<MalAnimeDetails> fetch(int animeId) async {
    final api = _api;
    if (api == null) throw StateError('Falta el Client ID de MyAnimeList.');
    final details = await api.fullDetails(animeId);
    final now = _clock();
    await _db.upsertAnimes([details.anime], now: now);
    await _db.saveAnimeDetails(animeId, jsonEncode(details.raw), now);
    return details;
  }
}
