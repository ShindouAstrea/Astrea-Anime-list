import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Estado de emisión según AniList.
enum AiringState {
  notYetReleased,
  releasing,
  hiatus,
  finished,
  cancelled,
  unknown;

  static AiringState parse(String? value) => switch (value) {
    'NOT_YET_RELEASED' => notYetReleased,
    'RELEASING' => releasing,
    'HIATUS' => hiatus,
    'FINISHED' => finished,
    'CANCELLED' => cancelled,
    _ => unknown,
  };
}

typedef UpcomingEpisode = ({int number, DateTime airsAt});

/// Calendario de un anime: su estado y los episodios que faltan por emitirse.
class AiringInfo {
  const AiringInfo({required this.malId, required this.state, this.totalEpisodes, this.upcoming = const []});

  final int malId;
  final AiringState state;
  final int? totalEpisodes;

  /// Los episodios que faltan, en orden de emisión.
  final List<UpcomingEpisode> upcoming;

  /// El último episodio, si ya tiene fecha.
  UpcomingEpisode? get finale =>
      totalEpisodes == null ? null : upcoming.where((e) => e.number == totalEpisodes).firstOrNull;
}

/// Cuándo sale cada episodio, según AniList. MAL solo tiene el día y la hora
/// habituales; AniList tiene la fecha de cada episodio y la corrige cuando
/// hay pausas o retrasos.
class AiringScheduleClient {
  AiringScheduleClient({http.Client? client}) : _client = client ?? http.Client();

  static final endpoint = Uri.parse('https://graphql.anilist.co');

  /// Animes por petición (el máximo de una página de AniList).
  static const batchSize = 50;

  static const _query = r'''
query ($ids: [Int]) {
  Page(perPage: 50) {
    media(idMal_in: $ids, type: ANIME) {
      idMal
      status
      episodes
      airingSchedule(notYetAired: true, perPage: 25) {
        nodes { episode airingAt }
      }
    }
  }
}''';

  final http.Client _client;

  /// El calendario de cada anime, por su ID de MAL. Los que AniList no
  /// conoce no vienen en el resultado.
  Future<Map<int, AiringInfo>> forMalIds(Iterable<int> malIds) async {
    final ids = malIds.toSet().toList();
    final result = <int, AiringInfo>{};
    for (var start = 0; start < ids.length; start += batchSize) {
      for (final info in await _fetch(ids.sublist(start, min(start + batchSize, ids.length)))) {
        result.putIfAbsent(info.malId, () => info);
      }
    }
    return result;
  }

  Future<List<AiringInfo>> _fetch(List<int> ids) async {
    final response = await _client
        .post(
          endpoint,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'AstreaAnimeList/0.1',
          },
          body: jsonEncode({
            'query': _query,
            'variables': {'ids': ids},
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw http.ClientException('AniList respondió ${response.statusCode}');

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final media = ((json['data'] as Map<String, dynamic>?)?['Page'] as Map<String, dynamic>?)?['media'];
    if (media is! List) throw http.ClientException('AniList respondió sin datos: ${json['errors'] ?? response.body}');

    return [
      for (final item in media.cast<Map<String, dynamic>>())
        if (item['idMal'] case final int malId)
          AiringInfo(
            malId: malId,
            state: AiringState.parse(item['status'] as String?),
            totalEpisodes: item['episodes'] as int?,
            upcoming: [
              for (final node
                  in ((item['airingSchedule'] as Map<String, dynamic>?)?['nodes'] as List<dynamic>? ?? const [])
                      .cast<Map<String, dynamic>>())
                if ((node['episode'], node['airingAt']) case (final int number, final int airingAt))
                  (number: number, airsAt: DateTime.fromMillisecondsSinceEpoch(airingAt * 1000, isUtc: true)),
            ]..sort((a, b) => a.airsAt.compareTo(b.airsAt)),
          ),
    ];
  }
}
