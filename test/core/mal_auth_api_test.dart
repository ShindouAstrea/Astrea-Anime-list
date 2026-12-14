import 'dart:convert';

import 'package:astrea_animelist/core/mal/mal_api.dart';
import 'package:astrea_animelist/core/mal/mal_auth.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final redirect = Uri.parse('astrea-animelist://oauth');

http.Response json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

Map<String, dynamic> tokenJson(String access) => {
  'token_type': 'Bearer',
  'expires_in': 2678400,
  'access_token': access,
  'refresh_token': 'refresh-$access',
};

void main() {
  group('MalAuth', () {
    test('login con PKCE plain: el challenge es el mismo verifier', () async {
      late Uri authorizeUrl;
      late Map<String, String> tokenRequest;
      final store = MemoryTokenStore();
      final auth = MalAuth(
        clientId: 'client-123',
        redirectUri: redirect,
        store: store,
        browser: (url, scheme) async {
          authorizeUrl = url;
          expect(scheme, 'astrea-animelist');
          return redirect.replace(queryParameters: {'code': 'the-code', 'state': url.queryParameters['state']});
        },
        client: MockClient((request) async {
          expect(request.url, MalAuth.tokenEndpoint);
          tokenRequest = request.bodyFields;
          return json(tokenJson('access-1'));
        }),
      );

      await auth.login();

      final params = authorizeUrl.queryParameters;
      expect(params['code_challenge_method'], 'plain');
      expect(params['code_challenge'], hasLength(128));
      expect(tokenRequest['code_verifier'], params['code_challenge']);
      expect(tokenRequest['grant_type'], 'authorization_code');
      expect(tokenRequest['code'], 'the-code');
      expect(auth.isLoggedIn, isTrue);
      expect((await store.read())!.accessToken, 'access-1');
    });

    test('rechaza una respuesta con state distinto', () async {
      final auth = MalAuth(
        clientId: 'c',
        redirectUri: redirect,
        store: MemoryTokenStore(),
        browser: (url, _) async => redirect.replace(queryParameters: {'code': 'x', 'state': 'otro'}),
        client: MockClient((_) async => fail('no debe pedir token')),
      );
      await expectLater(auth.login(), throwsA(isA<MalAuthException>()));
      expect(auth.isLoggedIn, isFalse);
    });

    test('renueva el token vencido y cierra sesión si el refresh falla', () async {
      var now = DateTime.utc(2026, 12, 11);
      var refreshWorks = true;
      final auth = MalAuth(
        clientId: 'c',
        redirectUri: redirect,
        store: MemoryTokenStore(MalToken(accessToken: 'old', refreshToken: 'r', expiresAt: now.add(const Duration(days: 1)))),
        browser: (_, _) async => fail('no debe abrir el navegador'),
        clock: () => now,
        client: MockClient((request) async {
          expect(request.bodyFields['grant_type'], 'refresh_token');
          return refreshWorks ? json(tokenJson('new')) : json({'error': 'invalid_grant'}, 400);
        }),
      );
      await auth.load();

      expect(await auth.accessToken(), 'old');
      now = now.add(const Duration(days: 2));
      expect(await auth.accessToken(), 'new');

      now = now.add(const Duration(days: 40));
      refreshWorks = false;
      expect(await auth.accessToken(), isNull);
      expect(auth.isLoggedIn, isFalse);
    });
  });

  group('MalApi', () {
    MalApi api(MockClientHandler handler, {MalAuth? auth}) =>
        MalApi(clientId: 'client-123', auth: auth, client: MockClient(handler), minInterval: Duration.zero);

    test('sin sesión usa el Client ID y parsea la temporada', () async {
      final result = await api((request) async {
        expect(request.headers['X-MAL-CLIENT-ID'], 'client-123');
        expect(request.headers.containsKey('Authorization'), isFalse);
        expect(request.url.path, '/v2/anime/season/2027/winter');
        expect(request.url.queryParameters['fields'], contains('start_season'));
        return json({
          'data': [
            {
              'node': {
                'id': 65694,
                'title': 'Black Night Parade',
                'main_picture': {'medium': 'https://cdn.myanimelist.net/a.jpg'},
                'alternative_titles': {'en': ''},
                'media_type': 'tv',
                'status': 'not_yet_aired',
                'num_episodes': 0,
                'start_season': {'year': 2027, 'season': 'winter'},
                'start_date': '2027-01',
              },
            },
          ],
          'paging': {'next': 'https://api.myanimelist.net/v2/anime/season/2027/winter?offset=500'},
        });
      }).seasonal(const AnimeSeason(2027, Season.winter));

      expect(result.hasNext, isTrue);
      final anime = result.items.single;
      expect(anime.id, 65694);
      expect(anime.englishTitle, isNull);
      expect(anime.numEpisodes, isNull); // 0 = desconocido
      expect(anime.startSeason, const AnimeSeason(2027, Season.winter));
      expect(anime.status, AiringStatus.notYetAired);
    });

    test('tu lista exige sesión', () async {
      final client = api((_) async => fail('no debe llamar a MAL'));
      await expectLater(client.myAnimeList(), throwsA(isA<MalAuthException>()));
    });

    test('con sesión usa el token, y ante un 401 lo renueva y reintenta', () async {
      final auth = MalAuth(
        clientId: 'c',
        redirectUri: redirect,
        store: MemoryTokenStore(
          MalToken(accessToken: 'revoked', refreshToken: 'r', expiresAt: DateTime.now().add(const Duration(days: 10))),
        ),
        browser: (_, _) async => fail('no debe abrir el navegador'),
        client: MockClient((_) async => json(tokenJson('fresh'))),
      );
      await auth.load();

      final seen = <String?>[];
      final result = await api((request) async {
        seen.add(request.headers['Authorization']);
        if (request.headers['Authorization'] == 'Bearer revoked') return json({'error': 'invalid_token'}, 401);
        expect(request.method, 'PATCH');
        expect(request.bodyFields, {
          'status': 'watching',
          'score': '8',
          'num_watched_episodes': '4',
          'is_rewatching': 'false',
        });
        return json({
          'status': 'watching',
          'score': 8,
          'num_episodes_watched': 4,
          'is_rewatching': false,
          'updated_at': '2026-12-11T12:00:00+00:00',
        });
      }, auth: auth).updateMyListStatus(1, status: ListStatus.watching, score: 8, episodesWatched: 4, isRewatching: false);

      expect(seen, ['Bearer revoked', 'Bearer fresh']);
      expect(result.updatedAt, DateTime.utc(2026, 12, 11, 12));
    });

    test('borrar de tu lista acepta el `[]` con que responde MAL', () async {
      final auth = MalAuth(
        clientId: 'c',
        redirectUri: redirect,
        store: MemoryTokenStore(
          MalToken(accessToken: 'token', refreshToken: 'r', expiresAt: DateTime.now().add(const Duration(days: 10))),
        ),
        browser: (_, _) async => fail('no debe abrir el navegador'),
        client: MockClient((_) async => fail('no debe renovar el token')),
      );
      await auth.load();

      final client = api((request) async {
        expect(request.method, 'DELETE');
        expect(request.url.path, '/v2/anime/7/my_list_status');
        return json([]);
      }, auth: auth);
      await client.deleteMyListStatus(7);
    });

    test('los errores de MAL llegan como MalApiException', () async {
      final client = api((_) async => json({'error': 'too_many_requests', 'message': ''}, 429));
      await expectLater(
        client.search('frieren'),
        throwsA(isA<MalApiException>().having((e) => e.isRateLimited, 'isRateLimited', isTrue)),
      );
    });
  });
}
