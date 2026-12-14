import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/db/database.dart';
import '../../core/mal/mal_models.dart';
import 'airing_schedule.dart';
import 'announcement_notifications.dart';

enum EpisodeAlertKind { episode, finished }

/// Una notificación de episodios. Se programa para [at], o se muestra ya.
class EpisodeAlert {
  const EpisodeAlert({
    required this.kind,
    required this.animeId,
    required this.episode,
    required this.at,
    required this.title,
    required this.body,
  });

  /// Salió un episodio de un anime que estás viendo.
  factory EpisodeAlert.newEpisode(AnimeRow anime, UpcomingEpisode episode, {int? totalEpisodes}) => EpisodeAlert(
    kind: EpisodeAlertKind.episode,
    animeId: anime.id,
    episode: episode.number,
    at: episode.airsAt,
    title: 'Nuevo episodio: ${anime.title}',
    body:
        'Episodio ${episode.number}${episode.number == totalEpisodes ? ' (el último)' : ''} recién emitido en Japón. '
        'En las plataformas suele aparecer poco después.',
  );

  /// Terminó de emitirse un anime que tienes pendiente.
  factory EpisodeAlert.finished(AnimeRow anime, DateTime at, {int? totalEpisodes}) => EpisodeAlert(
    kind: EpisodeAlertKind.finished,
    animeId: anime.id,
    episode: 0,
    at: at,
    title: totalEpisodes == 1 ? 'Ya se estrenó: ${anime.title}' : 'Ya terminó: ${anime.title}',
    body: switch (totalEpisodes) {
      1 => 'Se estrenó en Japón.',
      final total? => 'Sus $total episodios ya se emitieron: puedes verlo completo.',
      null => 'Terminó de emitirse: puedes verlo completo.',
    },
  );

  final EpisodeAlertKind kind;
  final int animeId;

  /// 0 en el aviso de anime terminado.
  final int episode;
  final DateTime at;
  final String title;
  final String body;

  /// Uno por anime y episodio. Nunca es 1, el id de los avisos de anuncios.
  int get id => (animeId * 10000 + episode % 10000) % 0x7fffffff;

  String get payload => '${kind.name}:$animeId:$episode:${at.millisecondsSinceEpoch}';

  /// El anime de una notificación de episodios. Null si es de otro tipo.
  static int? animeIdOf(String? payload) => _parse(payload)?.animeId;

  static ({int animeId, DateTime at})? _parse(String? payload) {
    final parts = payload?.split(':');
    if (parts == null || parts.length != 4 || !EpisodeAlertKind.values.any((k) => k.name == parts.first)) return null;
    final (animeId, at) = (int.tryParse(parts[1]), int.tryParse(parts[3]));
    if (animeId == null || at == null) return null;
    return (animeId: animeId, at: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true));
  }
}

/// Notificaciones del sistema que se pueden programar para más tarde.
abstract interface class EpisodeNotifier {
  Future<bool> requestPermission();

  /// Las programadas que todavía no se muestran.
  Future<List<({int id, String? payload})>> pendingAlerts();

  /// Programa [alert] para su hora. Si ya había una con el mismo id, la reemplaza.
  Future<void> scheduleAlert(EpisodeAlert alert);

  Future<void> showAlert(EpisodeAlert alert);

  Future<void> cancelAlert(int id);
}

/// Avisos de episodios:
///
/// - **Episodios nuevos** de los animes que estás viendo, a la hora en que se
///   emiten en Japón.
/// - **Animes terminados** de los que tienes pendientes, para verlos completos
///   sin esperar un episodio por semana.
///
/// Las notificaciones quedan programadas en el teléfono, así llegan a su hora
/// aunque la app esté cerrada. Cada revisión (al abrir o salir de la app, y
/// en segundo plano) baja el calendario de AniList y las reprograma si hubo
/// pausas o retrasos.
class EpisodeAlerts extends ChangeNotifier {
  EpisodeAlerts(
    this._db, {
    required this._notifier,
    required this._scheduler,
    AiringScheduleClient? schedule,
    DateTime Function()? clock,
    this._episodes = false,
    this._finished = false,
  }) : _schedule = schedule ?? AiringScheduleClient(),
       _clock = clock ?? DateTime.now;

  static const episodesKey = 'episodeAlerts.episodes';
  static const finishedKey = 'episodeAlerts.finished';

  /// Por cada anime pendiente, cuándo se avisó (o se avisará) que terminó.
  static const finishedAtKey = 'episodeAlerts.finishedAt';
  static const _backgroundNeed = 'episodes';

  /// Cuánto hacia adelante se programan episodios. Alcanza aunque Android
  /// atrase varios días la revisión en segundo plano.
  static const horizon = Duration(days: 14);
  static const maxPerAnime = 3;

  final AppDatabase _db;
  final EpisodeNotifier _notifier;
  final BackgroundScheduler _scheduler;
  final AiringScheduleClient _schedule;
  final DateTime Function() _clock;
  bool _episodes;
  bool _finished;
  Future<void> _last = Future.value();

  /// Con los ajustes guardados, sin tocar la revisión en segundo plano (para
  /// usarla desde ella).
  static Future<EpisodeAlerts> fromDb(
    AppDatabase db, {
    required EpisodeNotifier notifier,
    required BackgroundScheduler scheduler,
    AiringScheduleClient? schedule,
  }) async {
    final supported = scheduler.isSupported;
    return EpisodeAlerts(
      db,
      notifier: notifier,
      scheduler: scheduler,
      schedule: schedule,
      episodes: supported && await db.getValue(episodesKey) == 'true',
      finished: supported && await db.getValue(finishedKey) == 'true',
    );
  }

  /// Con los ajustes guardados. Si alguno está activo, vuelve a programar la
  /// revisión en segundo plano (por si el sistema la descartó).
  static Future<EpisodeAlerts> load(
    AppDatabase db, {
    required EpisodeNotifier notifier,
    required BackgroundScheduler scheduler,
  }) async {
    final alerts = await fromDb(db, notifier: notifier, scheduler: scheduler);
    if (alerts.isSupported) await setBackgroundNeed(db, scheduler, _backgroundNeed, needed: alerts.isActive);
    return alerts;
  }

  bool get isSupported => _scheduler.isSupported;
  bool get episodes => _episodes;
  bool get finished => _finished;
  bool get isActive => _episodes || _finished;

  /// Activa o desactiva los avisos de episodios nuevos. Para activarlos pide
  /// permiso; si se niega, no cambia nada y devuelve false.
  Future<bool> setEpisodes(bool enabled) => _update(episodes: enabled);

  /// Igual que [setEpisodes], para los avisos de animes terminados.
  Future<bool> setFinished(bool enabled) => _update(finished: enabled);

  Future<bool> _update({bool? episodes, bool? finished}) async {
    if ((episodes ?? finished ?? false) && !await _notifier.requestPermission()) return false;
    _episodes = episodes ?? _episodes;
    _finished = finished ?? _finished;
    await _db.setValue(episodesKey, '$_episodes');
    await _db.setValue(finishedKey, '$_finished');
    await setBackgroundNeed(_db, _scheduler, _backgroundNeed, needed: isActive);
    notifyListeners();
    try {
      await refresh(); // programa lo nuevo y cancela lo que ya no corresponde
    } catch (e) {
      debugPrint('No se pudieron programar los avisos de episodios: $e');
    }
    return true;
  }

  /// Baja el calendario y deja programado lo que corresponde. Si se llama
  /// mientras otra revisión está en curso, corre después de ella. Si AniList
  /// falla, lanza el error sin cambiar nada. Devuelve cuántas notificaciones
  /// programó o mostró.
  Future<int> refresh() {
    final run = _last.then((_) => _refresh());
    _last = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  Future<int> _refresh() async {
    if (!isSupported) return 0;
    final now = _clock().toUtc();
    // Android rechaza programar en el pasado: lo que sale en menos de un
    // minuto ya no se programa.
    final soon = now.add(const Duration(minutes: 1));
    final watching = _episodes ? await _db.unfinishedListItems(ListStatus.watching) : const <ListItem>[];
    final waiting = _finished ? await _db.unfinishedListItems(ListStatus.planToWatch) : const <ListItem>[];
    final ids = [for (final item in [...watching, ...waiting]) item.anime.id];
    final schedule = ids.isEmpty ? const <int, AiringInfo>{} : await _schedule.forMalIds(ids);

    final planned = <EpisodeAlert>[];
    final due = <EpisodeAlert>[];

    for (final (:anime, :entry) in watching) {
      final airing = schedule[anime.id];
      if (airing == null) continue;
      planned.addAll(
        airing.upcoming
            .where((e) => e.number > entry.episodesWatched && e.airsAt.isAfter(soon))
            .where((e) => e.airsAt.isBefore(now.add(horizon)))
            .take(maxPerAnime)
            .map((e) => EpisodeAlert.newEpisode(anime, e, totalEpisodes: airing.totalEpisodes)),
      );
    }

    final previous = await _finishedAt();
    final finishedAt = <int, DateTime>{};
    for (final (:anime, entry: _) in waiting) {
      final airing = schedule[anime.id];
      final before = previous[anime.id];
      if (airing == null) {
        if (before != null) finishedAt[anime.id] = before;
      } else if (airing.state == AiringState.finished) {
        if (before == null || before.isAfter(now)) {
          due.add(EpisodeAlert.finished(anime, now, totalEpisodes: airing.totalEpisodes));
          finishedAt[anime.id] = now;
        } else {
          finishedAt[anime.id] = before; // ya se avisó
        }
      } else if (airing.finale case final finale? when finale.airsAt.isAfter(soon)) {
        planned.add(EpisodeAlert.finished(anime, finale.airsAt, totalEpisodes: airing.totalEpisodes));
        finishedAt[anime.id] = finale.airsAt;
      } else if (before != null && !before.isAfter(now)) {
        // Ya se avisó al emitirse el último episodio; AniList todavía no lo
        // marca como terminado.
        finishedAt[anime.id] = before;
      }
    }

    // Se cancela lo programado que ya no corresponde (otro anime, otra fecha o
    // avisos desactivados), salvo lo que está por mostrarse.
    final wanted = {for (final alert in planned) alert.id: alert};
    for (final pending in await _notifier.pendingAlerts()) {
      final scheduled = EpisodeAlert._parse(pending.payload);
      if (scheduled == null) continue; // no es de episodios
      final alert = wanted[pending.id];
      if (alert != null && alert.payload == pending.payload) {
        wanted.remove(pending.id); // ya está programada igual
      } else if (alert == null && scheduled.at.isAfter(now)) {
        await _notifier.cancelAlert(pending.id);
      }
    }
    for (final alert in wanted.values) {
      await _notifier.scheduleAlert(alert);
    }
    for (final alert in due) {
      await _notifier.showAlert(alert);
    }
    await _db.setValue(
      finishedAtKey,
      jsonEncode({for (final MapEntry(:key, :value) in finishedAt.entries) '$key': value.millisecondsSinceEpoch}),
    );
    return wanted.length + due.length;
  }

  Future<Map<int, DateTime>> _finishedAt() async {
    final raw = await _db.getValue(finishedAtKey);
    if (raw == null) return {};
    return {
      for (final MapEntry(:key, :value) in (jsonDecode(raw) as Map<String, dynamic>).entries)
        if ((int.tryParse(key), value) case (final int animeId, final int at))
          animeId: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
    };
  }
}
