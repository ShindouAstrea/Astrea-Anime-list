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
      final changed = [
        for (final item in page.items.takeWhile((item) => cursor == null || item.status.updatedAt.isAfter(cursor))) item,
      ];
      applied += await _applyPage(changed);
      newest = _newest(newest, changed);
      if (changed.length < page.items.length || !page.hasNext) break;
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
      remoteIds.addAll([for (final item in page.items) item.anime.id]);
      applied += await _applyPage(page.items);
      newest = _newest(newest, page.items);
      if (!page.hasNext) break;
      offset += page.items.length;
    }

    // Lo que está en local, no tiene cambios pendientes y ya no está en MAL
    // se borró desde otro lado (web u otra app).
    final gone = [
      for (final entry in await _db.allEntries())
        if (!remoteIds.contains(entry.animeId) && !entry.pendingSync) entry.animeId,
    ];
    if (gone.isNotEmpty) await _db.deleteEntries(gone);

    if (newest != null) await _db.setDate(cursorKey, newest);
    return (applied, gone.length);
  }

  /// Guarda una página de MAL en local, salvo los animes cuyo cambio local es
  /// más nuevo. Todo en una sola escritura: las pantallas abiertas se
  /// actualizan una vez por página y no una por anime. Devuelve cuántas
  /// entradas aplicó.
  Future<int> _applyPage(List<MalListItem> items) async {
    if (items.isEmpty) return 0;
    final local = {for (final entry in await _db.allEntries()) entry.animeId: entry};
    bool keepLocal(MalListItem item) => switch (local[item.anime.id]) {
      final entry? => entry.pendingSync && entry.updatedAt.isAfter(item.status.updatedAt),
      null => false,
    };
    final entries = [
      for (final item in items)
        if (!keepLocal(item)) _entryFromRemote(item.anime.id, item.status),
    ];
    await _db.saveListPage([for (final item in items) item.anime], entries, now: _clock());
    return entries.length;
  }

  static DateTime? _newest(DateTime? current, List<MalListItem> items) {
    var newest = current;
    for (final item in items) {
      if (newest == null || item.status.updatedAt.isAfter(newest)) newest = item.status.updatedAt;
    }
    return newest;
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
