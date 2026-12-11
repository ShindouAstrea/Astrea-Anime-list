import 'package:drift/drift.dart';

import '../../core/db/database.dart';
import '../../core/mal/mal_models.dart';

/// Cambios en tu lista. Todo se guarda primero en local y queda marcado como
/// pendiente; [ListSyncService] lo envía a MAL si hay una cuenta conectada.
class MyListRepository {
  MyListRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  Stream<List<ListItem>> watch(ListStatus status) => _db.watchList(status);

  Stream<ListEntry?> watchEntry(int animeId) => _db.watchEntry(animeId);

  /// Agrega un anime a la lista (por defecto como "Pendiente").
  /// Si ya estaba, no hace nada; si estaba quitado, lo restaura.
  Future<void> add(MalAnime anime, {ListStatus status = ListStatus.planToWatch}) async {
    await _db.upsertAnimes([anime]);
    await addById(anime.id, status: status);
  }

  /// Igual que [add] para un anime que ya está en la caché local.
  Future<void> addById(int animeId, {ListStatus status = ListStatus.planToWatch}) async {
    final existing = await _db.entry(animeId);
    if (existing != null && !existing.deleted) return;
    // Agregarlo como completado es haber visto todos los episodios.
    final episodes = status == ListStatus.completed ? (await _db.anime(animeId))?.numEpisodes : null;
    await _db.saveEntry(
      ListEntriesCompanion.insert(
        animeId: Value(animeId),
        status: status,
        score: const Value(0),
        episodesWatched: Value(episodes ?? 0),
        isRewatching: const Value(false),
        updatedAt: _clock().toUtc(),
        pendingSync: const Value(true),
        deleted: const Value(false),
      ),
    );
  }

  Future<void> update(
    int animeId, {
    ListStatus? status,
    int? score,
    int? episodesWatched,
    bool? isRewatching,
  }) async {
    final entry = await _db.entry(animeId);
    if (entry == null || entry.deleted) return;
    final anime = await _db.anime(animeId);
    final total = anime?.numEpisodes;

    var newStatus = status ?? entry.status;
    var episodes = (episodesWatched ?? entry.episodesWatched).clamp(0, total ?? 99999);
    if (status == ListStatus.completed && total != null) episodes = total;
    if (status == null && episodesWatched != null) {
      // Igual que en MAL: empezar a ver lo pasa a "Viendo" y el último episodio a "Completado".
      if (total != null && episodes >= total) {
        newStatus = ListStatus.completed;
      } else if (episodes > 0 && newStatus == ListStatus.planToWatch) {
        newStatus = ListStatus.watching;
      }
    }

    await _db.saveEntry(
      entry
          .copyWith(
            status: newStatus,
            score: (score ?? entry.score).clamp(0, 10),
            episodesWatched: episodes,
            isRewatching: isRewatching ?? entry.isRewatching,
            updatedAt: _clock().toUtc(),
            pendingSync: true,
          )
          .toCompanion(false),
    );
  }

  Future<void> incrementEpisode(int animeId) async {
    final entry = await _db.entry(animeId);
    if (entry == null) return;
    await update(animeId, episodesWatched: entry.episodesWatched + 1);
  }

  /// Quita el anime de la lista. Desaparece de la app al instante y queda
  /// marcado para borrarlo de MAL en la próxima sincronización.
  Future<void> remove(int animeId) async {
    final entry = await _db.entry(animeId);
    if (entry == null) return;
    await _db.saveEntry(
      entry.copyWith(deleted: true, pendingSync: true, updatedAt: _clock().toUtc()).toCompanion(false),
    );
  }
}
