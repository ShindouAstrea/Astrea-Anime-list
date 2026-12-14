import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'mal_auth.dart';
import 'mal_models.dart';

class MalApiException implements Exception {
  MalApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  bool get isRateLimited => statusCode == 429 || statusCode == 403;

  @override
  String toString() => 'MAL respondió $statusCode: $message';
}

/// Cliente de la API v2 de MyAnimeList.
///
/// Sin sesión usa solo el Client ID (datos públicos: temporadas, búsqueda,
/// detalles). Con sesión usa el token, necesario para leer y editar tu lista.
class MalApi {
  MalApi({
    required this.clientId,
    this.auth,
    http.Client? client,
    this.minInterval = const Duration(milliseconds: 500),
  }) : _client = client ?? http.Client();

  static final baseUri = Uri.parse('https://api.myanimelist.net/v2/');

  /// Campos que se piden siempre: sin `fields` MAL solo devuelve id, título e imagen.
  static const animeFields =
      'id,title,main_picture,alternative_titles,media_type,status,num_episodes,start_season,start_date,mean,'
      'genres,num_list_users';

  final String clientId;
  final MalAuth? auth;

  /// Pausa mínima entre peticiones: MAL no publica su límite y corta con 403/429.
  final Duration minInterval;
  final http.Client _client;
  Future<void> _queue = Future.value();

  // ---------------------------------------------------------------- Mi lista

  /// Tu lista, ordenada por última modificación (la más reciente primero).
  /// Incluye NSFW para que la sync no confunda esas entradas con borradas.
  Future<MalPage<MalListItem>> myAnimeList({int limit = 100, int offset = 0}) async {
    final json = await _send('GET', 'users/@me/animelist', requireAuth: true, query: {
      'fields': 'list_status,$animeFields',
      'sort': 'list_updated_at',
      'limit': '$limit',
      'offset': '$offset',
      'nsfw': 'true',
    });
    return _page(json, (item) => (
      anime: MalAnime.fromJson(item['node'] as Map<String, dynamic>),
      status: MyListStatus.fromJson(item['list_status'] as Map<String, dynamic>),
    ));
  }

  Future<MyListStatus> updateMyListStatus(
    int animeId, {
    required ListStatus status,
    required int score,
    required int episodesWatched,
    required bool isRewatching,
  }) async {
    final json = await _send('PATCH', 'anime/$animeId/my_list_status', requireAuth: true, body: {
      'status': status.apiValue,
      'score': '$score',
      'num_watched_episodes': '$episodesWatched',
      'is_rewatching': '$isRewatching',
    });
    return MyListStatus.fromJson(json);
  }

  Future<void> deleteMyListStatus(int animeId) async {
    try {
      await _send('DELETE', 'anime/$animeId/my_list_status', requireAuth: true);
    } on MalApiException catch (e) {
      if (e.statusCode != 404) rethrow; // 404 = ya no estaba en la lista
    }
  }

  Future<String> myUserName() async => (await _send('GET', 'users/@me', requireAuth: true))['name'] as String;

  // ---------------------------------------------------------------- Catálogo

  Future<MalPage<MalAnime>> seasonal(AnimeSeason season, {int limit = 500, int offset = 0}) async {
    final json = await _send('GET', 'anime/season/${season.year}/${season.season.apiValue}', query: {
      'fields': animeFields,
      'sort': 'anime_num_list_users',
      'limit': '$limit',
      'offset': '$offset',
    });
    return _page(json, (item) => MalAnime.fromJson(item['node'] as Map<String, dynamic>));
  }

  /// `type`: "upcoming" (anunciados sin estrenar), "airing", "all", "bypopularity"...
  Future<MalPage<MalAnime>> ranking(String type, {int limit = 500, int offset = 0}) async {
    final json = await _send('GET', 'anime/ranking', query: {
      'ranking_type': type,
      'fields': animeFields,
      'limit': '$limit',
      'offset': '$offset',
    });
    return _page(json, (item) => MalAnime.fromJson(item['node'] as Map<String, dynamic>));
  }

  Future<List<MalAnime>> search(String query, {int limit = 100}) async {
    final json = await _send('GET', 'anime', query: {'q': query, 'fields': animeFields, 'limit': '$limit'});
    return _page(json, (item) => MalAnime.fromJson(item['node'] as Map<String, dynamic>)).items;
  }

  Future<MalAnime> details(int animeId, {bool withRelated = false}) async {
    final fields = withRelated ? '$animeFields,related_anime' : animeFields;
    return MalAnime.fromJson(await _send('GET', 'anime/$animeId', query: {'fields': fields}));
  }

  /// Campos de la ficha completa. Se dejan fuera los que no aportan para
  /// decidir si ver un anime (estadísticas, imágenes extra, recomendaciones...).
  static const detailFields =
      '$animeFields,synopsis,studios,source,rating,average_episode_duration,end_date,broadcast,'
      'rank,popularity,related_anime';

  Future<MalAnimeDetails> fullDetails(int animeId) async =>
      MalAnimeDetails.fromJson(await _send('GET', 'anime/$animeId', query: {'fields': detailFields}));

  // ---------------------------------------------------------------- HTTP

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, String>? body,
    bool requireAuth = false,
  }) async {
    final uri = baseUri.resolve(path).replace(queryParameters: query);

    var response = await _throttled(() async => _client.send(await _request(method, uri, body, requireAuth)));
    if (response.statusCode == 401 && auth != null && auth!.isLoggedIn && await auth!.refresh()) {
      response = await _throttled(() async => _client.send(await _request(method, uri, body, requireAuth)));
    }

    final text = await response.stream.bytesToString();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MalApiException(response.statusCode, _errorMessage(text));
    }
    return switch (text.isEmpty ? null : jsonDecode(text)) {
      final Map<String, dynamic> json => json,
      // MAL responde `[]` (no `{}`) cuando no tiene nada que devolver, p. ej.
      // al borrar un anime de tu lista.
      null || [] => const {},
      _ => throw MalApiException(response.statusCode, 'respuesta inesperada de $method $path'),
    };
  }

  Future<http.BaseRequest> _request(String method, Uri uri, Map<String, String>? body, bool requireAuth) async {
    final request = http.Request(method, uri);
    final token = await auth?.accessToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    } else if (requireAuth) {
      throw MalAuthException('Necesitas conectar tu cuenta de MyAnimeList.');
    } else {
      request.headers['X-MAL-CLIENT-ID'] = clientId;
    }
    if (body != null) request.bodyFields = body;
    return request;
  }

  /// Ejecuta las peticiones de a una, separadas por [minInterval].
  Future<T> _throttled<T>(Future<T> Function() send) {
    final result = _queue.then((_) => send());
    _queue = result.then<void>((_) {}, onError: (_) {}).then((_) => Future.delayed(minInterval));
    return result;
  }

  static MalPage<T> _page<T>(Map<String, dynamic> json, T Function(Map<String, dynamic>) parse) => MalPage(
    [for (final item in (json['data'] as List<dynamic>? ?? const [])) parse(item as Map<String, dynamic>)],
    hasNext: (json['paging'] as Map<String, dynamic>?)?['next'] != null,
  );

  static String _errorMessage(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      return (json['message'] as String?)?.isNotEmpty == true ? json['message'] as String : json['error'] as String;
    } catch (_) {
      return body.isEmpty ? 'sin detalle' : body;
    }
  }
}
