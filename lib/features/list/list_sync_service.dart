import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../core/db/database.dart';
import '../../core/mal/mal_api.dart';
import '../../core/mal/mal_models.dart';

class SyncResult {
  const SyncResult({required this.pulled, required this.pushed, required this.removed, required this.full});

  final int pulled;
  final int pushed;
  final int removed;
  final bool full;

  @override
  String toString() => 'SyncResult(pulled: $pulled, pushed: $pushed, removed: $removed, full: $full)';
}

/// Sincroniza tu lista local con la de MyAnimeList.
///
/// - **Bajada incremental:** pide la lista ordenada por última modificación y
///   se detiene al llegar a lo que ya tenía. Casi siempre es 1 petición.
/// - **Bajada completa** (primera vez y cada [fullSyncEvery]): trae todo y
///   detecta los animes que borraste desde la web de MAL.
/// - **Conflictos:** si un anime cambió en los dos lados, gana el cambio más
///   reciente.
/// - **Subida:** envía los cambios locales pendientes.
class ListSyncService extends ChangeNotifier {
  ListSyncService(
    this._db,
    this._api, {
    DateTime Function()? clock,
    this.fullSyncEvery = const Duration(days: 7),
  }) : _clock = clock ?? DateTime.now;

  static const cursorKey = 'list.cursor';
  static const lastFullSyncKey = 'list.lastFullSync';
  static const lastSyncKey = 'list.lastSync';

  final AppDatabase _db;
  final MalApi _api;
  final DateTime Function() _clock;
  final Duration fullSyncEvery;

  Future<SyncResult>? _running;

  bool get isSyncing => _running != null;

  /// Sincroniza. Si ya hay una sincronización en curso, devuelve esa.
  Future<SyncResult> sync({bool full = false}) {
    final running = _running ??= _sync(forceFull: full).whenComplete(() {
      _running = null;
      notifyListeners();
    });
    notifyListeners();
    return running;
  }

  Future<SyncResult> _sync({required bool forceFull}) async {
    final lastFull = await _db.getDate(lastFullSyncKey);
    final full = forceFull || lastFull == null || _clock().difference(lastFull) >= fullSyncEvery;

    final (pulled, removed) = full ? await _pullAll() : (await _pullChanges(), 0);
    final pushed = await _push();

    await _db.setDate(lastSyncKey, _clock());
    if (full) await _db.setDate(lastFullSyncKey, _clock());
    return SyncResult(pulled: pulled, pushed: pushed, removed: removed, full: full);
  }

  /// Trae solo lo modificado desde la última vez. El cursor es la fecha de
  /// MAL (no la del teléfono), así un reloj desajustado no hace perder cambios.
  Future<int> _pullChanges() async {
    final cursor = await _db.getDate(cursorKey);
    var newest = cursor;
    var applied = 0;
    var offset = 0;

    while (true) {
      final page = await _api.myAnimeList(limit: 100, offset: offset);
      var reachedCursor = false;
      for (final item in page.items) {
        if (cursor != null && !item.status.updatedAt.isAfter(cursor)) {
          reachedCursor = true;
          break;
        }
        if (await _apply(item)) applied++;
        if (newest == null || item.status.updatedAt.isAfter(newest)) newest = item.status.updatedAt;
      }
      if (reachedCursor || !page.hasNext) break;
      offset += page.items.length;
    }

    if (newest != null) await _db.setDate(cursorKey, newest);
    return applied;
  }

  Future<(int, int)> _pullAll() async {
    final remoteIds = <int>{};
    DateTime? newest;
    var applied = 0;
    var offset = 0;

    while (true) {
      final page = await _api.myAnimeList(limit: 1000, offset: offset);
      for (final item in page.items) {
        remoteIds.add(item.anime.id);
        if (await _apply(item)) applied++;
        if (newest == null || item.status.updatedAt.isAfter(newest)) newest = item.status.updatedAt;
      }
      if (!page.hasNext) break;
      offset += page.items.length;
    }

    // Lo que está en local, no tiene cambios pendientes y ya no está en MAL
    // se borró desde otro lado (web u otra app).
    var removed = 0;
    for (final entry in await _db.allEntries()) {
      if (!remoteIds.contains(entry.animeId) && !entry.pendingSync) {
        await _db.deleteEntry(entry.animeId);
        removed++;
      }
    }

    if (newest != null) await _db.setDate(cursorKey, newest);
    return (applied, removed);
  }

  /// Guarda un anime de MAL en local salvo que el cambio local sea más nuevo.
  Future<bool> _apply(MalListItem item) async {
    await _db.upsertAnimes([item.anime], now: _clock());
    final local = await _db.entry(item.anime.id);
    if (local != null && local.pendingSync && local.updatedAt.isAfter(item.status.updatedAt)) return false;

    await _db.saveEntry(_entryFromRemote(item.anime.id, item.status));
    return true;
  }

  Future<int> _push() async {
    var pushed = 0;
    for (final entry in await _db.pendingEntries()) {
      if (entry.deleted) {
        await _api.deleteMyListStatus(entry.animeId);
        await _db.deleteEntry(entry.animeId);
      } else {
        final remote = await _api.updateMyListStatus(
          entry.animeId,
          status: entry.status,
          score: entry.score,
          episodesWatched: entry.episodesWatched,
          isRewatching: entry.isRewatching,
        );
        // Si se editó de nuevo mientras se enviaba, queda pendiente para la próxima.
        final current = await _db.entry(entry.animeId);
        if (current != null && current.updatedAt == entry.updatedAt) {
          await _db.saveEntry(_entryFromRemote(entry.animeId, remote));
        }
      }
      pushed++;
    }
    return pushed;
  }

  static ListEntriesCompanion _entryFromRemote(int animeId, MyListStatus status) => ListEntriesCompanion.insert(
    animeId: Value(animeId),
    status: status.status,
    score: Value(status.score),
    episodesWatched: Value(status.episodesWatched),
    isRewatching: Value(status.isRewatching),
    updatedAt: status.updatedAt,
    pendingSync: const Value(false),
    deleted: const Value(false),
  );
}
