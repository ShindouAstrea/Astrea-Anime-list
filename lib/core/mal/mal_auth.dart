import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Abre el navegador en [authorizeUrl] y devuelve la URL de retorno
/// (`astrea-animelist://oauth?code=...`). En la app se implementa con
/// flutter_web_auth_2; en las pruebas, con una función falsa.
typedef BrowserAuthenticator = Future<Uri> Function(Uri authorizeUrl, String callbackScheme);

class MalToken {
  const MalToken({required this.accessToken, required this.refreshToken, required this.expiresAt});

  factory MalToken.fromResponse(Map<String, dynamic> json, DateTime now) => MalToken(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    expiresAt: now.add(Duration(seconds: json['expires_in'] as int)),
  );

  factory MalToken.fromJson(Map<String, dynamic> json) => MalToken(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    expiresAt: DateTime.parse(json['expires_at'] as String),
  );

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  /// Se renueva un poco antes de que venza para no fallar a mitad de una sync.
  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt.subtract(const Duration(minutes: 5)));

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toUtc().toIso8601String(),
  };
}

abstract interface class TokenStore {
  Future<MalToken?> read();
  Future<void> write(MalToken token);
  Future<void> clear();
}

/// Guarda el token cifrado (Keychain en iOS, Keystore en Android).
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'mal_token';
  final FlutterSecureStorage _storage;

  @override
  Future<MalToken?> read() async {
    final raw = await _storage.read(key: _key);
    return raw == null ? null : MalToken.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> write(MalToken token) => _storage.write(key: _key, value: jsonEncode(token.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._token]);

  MalToken? _token;

  @override
  Future<MalToken?> read() async => _token;

  @override
  Future<void> write(MalToken token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

class MalAuthException implements Exception {
  MalAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Login con la cuenta de MyAnimeList (OAuth2 + PKCE).
///
/// MAL solo acepta PKCE con `code_challenge_method=plain`: el challenge es el
/// mismo verifier, sin hash. Por eso no sirve flutter_appauth (usa S256).
class MalAuth extends ChangeNotifier {
  MalAuth({
    required this.clientId,
    required this.redirectUri,
    required this._store,
    required this._browser,
    http.Client? client,
    DateTime Function()? clock,
    Random? random,
  }) : _client = client ?? http.Client(),
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure();

  static final authorizeEndpoint = Uri.parse('https://myanimelist.net/v1/oauth2/authorize');
  static final tokenEndpoint = Uri.parse('https://myanimelist.net/v1/oauth2/token');

  final String clientId;
  final Uri redirectUri;
  final TokenStore _store;
  final BrowserAuthenticator _browser;
  final http.Client _client;
  final DateTime Function() _clock;
  final Random _random;

  MalToken? _token;
  Future<bool>? _refreshing;

  bool get isLoggedIn => _token != null;

  Future<void> load() async {
    _token = await _store.read();
    notifyListeners();
  }

  Future<void> login() async {
    final verifier = _randomString(128);
    final state = _randomString(32);
    final authorizeUrl = authorizeEndpoint.replace(
      queryParameters: {
        'response_type': 'code',
        'client_id': clientId,
        'code_challenge': verifier,
        'code_challenge_method': 'plain',
        'state': state,
        'redirect_uri': redirectUri.toString(),
      },
    );

    final callback = await _browser(authorizeUrl, redirectUri.scheme);
    final params = callback.queryParameters;
    if (params['error'] case final error?) {
      throw MalAuthException(error == 'access_denied' ? 'Cancelaste el acceso a MyAnimeList.' : 'MAL rechazó el login: $error');
    }
    if (params['state'] != state) throw MalAuthException('Respuesta de login inválida (state no coincide).');
    final code = params['code'];
    if (code == null) throw MalAuthException('MAL no devolvió un código de autorización.');

    await _requestToken({
      'client_id': clientId,
      'grant_type': 'authorization_code',
      'code': code,
      'code_verifier': verifier,
      'redirect_uri': redirectUri.toString(),
    });
  }

  /// Cierra sesión. Los datos locales se conservan (quedas en modo local).
  Future<void> logout() async {
    _token = null;
    await _store.clear();
    notifyListeners();
  }

  /// Token vigente, renovándolo si está por vencer. Null si no hay sesión.
  Future<String?> accessToken() async {
    final token = _token;
    if (token == null) return null;
    if (token.isExpiredAt(_clock()) && !await refresh()) return null;
    return _token?.accessToken;
  }

  /// Renueva el token. Si el refresh token ya no sirve, cierra la sesión.
  Future<bool> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final token = _token;
    if (token == null) return false;
    try {
      await _requestToken({
        'client_id': clientId,
        'grant_type': 'refresh_token',
        'refresh_token': token.refreshToken,
      });
      return true;
    } on MalAuthException {
      await logout();
      return false;
    }
  }

  Future<void> _requestToken(Map<String, String> body) async {
    final response = await _client.post(tokenEndpoint, body: body);
    if (response.statusCode != 200) {
      throw MalAuthException('No se pudo obtener el token de MAL (${response.statusCode}).');
    }
    _token = MalToken.fromResponse(jsonDecode(response.body) as Map<String, dynamic>, _clock());
    await _store.write(_token!);
    notifyListeners();
  }

  String _randomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)]).join();
  }
}
