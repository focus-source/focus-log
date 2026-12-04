import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/network/auth_interceptor.dart';

typedef AdapterHandler =
    Future<ResponseBody> Function(RequestOptions options);

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final AdapterHandler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Map<String, Object?> data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

void main() {
  group('AuthRefreshInterceptor', () {
    test('attaches bearer token, skips public routes, refreshes on 401 and retries once', () async {
      final store = InMemoryTokenStore();
      await store.saveTokens(
        AuthTokens(
          accessToken: 'expired-access',
          refreshToken: 'refresh-1',
          expiresAt: DateTime.utc(2026, 12, 5),
        ),
      );

      final seenAuthHeaders = <String?>[];
      var refreshCalls = 0;

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        seenAuthHeaders.add(options.headers['Authorization'] as String?);
        if (options.path == '/v1/health') {
          return _jsonBody(<String, Object?>{'status': 'ok'}, 200);
        }
        if (options.headers['Authorization'] == 'Bearer expired-access') {
          return _jsonBody(<String, Object?>{'error': 'expired'}, 401);
        }
        return _jsonBody(<String, Object?>{'ok': true}, 200);
      });

      dio.interceptors.add(
        AuthRefreshInterceptor(
          dio: dio,
          tokenStore: store,
          refreshCallback: (refreshToken) async {
            refreshCalls += 1;
            expect(refreshToken, equals('refresh-1'));
            return AuthTokens(
              accessToken: 'fresh-access',
              refreshToken: 'refresh-2',
              expiresAt: DateTime.utc(2026, 12, 6),
            );
          },
        ),
      );

      final healthRes = await dio.get<Map<String, Object?>>('/v1/health');
      expect(healthRes.statusCode, equals(200));

      final protectedRes = await dio.get<Map<String, Object?>>('/v1/me');
      expect(protectedRes.statusCode, equals(200));
      expect(protectedRes.data?['ok'], isTrue);
      expect(refreshCalls, equals(1));
      expect(seenAuthHeaders, equals(<String?>[null, 'Bearer expired-access', 'Bearer fresh-access']));

      final saved = await store.readTokens();
      expect(saved?.accessToken, equals('fresh-access'));
      expect(saved?.refreshToken, equals('refresh-2'));
    });

    test('clears tokens and notifies session expiry when refresh fails', () async {
      final store = InMemoryTokenStore();
      await store.saveTokens(
        AuthTokens(
          accessToken: 'expired-access',
          refreshToken: 'revoked-refresh',
          expiresAt: DateTime.utc(2026, 12, 5),
        ),
      );

      var expiredNotified = false;
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'));
      dio.httpClientAdapter = _StubAdapter((_) async {
        return _jsonBody(<String, Object?>{'error': 'unauthorized'}, 401);
      });

      dio.interceptors.add(
        AuthRefreshInterceptor(
          dio: dio,
          tokenStore: store,
          refreshCallback: (_) async => throw Exception('refresh_revoked'),
          onSessionExpired: () async {
            expiredNotified = true;
          },
        ),
      );

      await expectLater(
        () => dio.get<Object?>('/v1/me'),
        throwsA(isA<DioException>()),
      );

      expect(expiredNotified, isTrue);
      expect(await store.readTokens(), isNull);
    });
  });
}
