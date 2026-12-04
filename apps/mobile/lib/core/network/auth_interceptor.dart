import 'package:dio/dio.dart';

import 'package:focus_log/core/auth/token_store.dart';

typedef TokenRefreshCallback = Future<AuthTokens> Function(String refreshToken);
typedef SessionExpiredCallback = Future<void> Function();

/// Attaches bearer access tokens and performs serialized single-flight refresh
/// on 401 responses before retrying the original request once.
class AuthRefreshInterceptor extends QueuedInterceptor {
  AuthRefreshInterceptor({
    required Dio dio,
    required TokenStore tokenStore,
    required TokenRefreshCallback refreshCallback,
    SessionExpiredCallback? onSessionExpired,
  }) : this._(
         dio: dio,
         tokenStore: tokenStore,
         refreshCallback: refreshCallback,
         onSessionExpired: onSessionExpired,
       );

  AuthRefreshInterceptor._({
    required this.dio,
    required this.tokenStore,
    required this.refreshCallback,
    this.onSessionExpired,
  });

  static const String _retriedExtraKey = '_auth_retried';

  final Dio dio;
  final TokenStore tokenStore;
  final TokenRefreshCallback refreshCallback;
  final SessionExpiredCallback? onSessionExpired;

  bool _isPublicAuthPath(String path) {
    return path.endsWith('/v1/auth/exchange') ||
        path.endsWith('/v1/auth/refresh') ||
        path.endsWith('/v1/health');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicAuthPath(options.path)) {
      handler.next(options);
      return;
    }

    final existingAuth = options.headers['Authorization'] ?? options.headers['authorization'];
    if (existingAuth == null) {
      final tokens = await tokenStore.readTokens();
      if (tokens != null && tokens.accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final alreadyRetried = options.extra[_retriedExtraKey] == true;

    if (statusCode != 401 || alreadyRetried || _isPublicAuthPath(options.path)) {
      handler.next(err);
      return;
    }

    final currentTokens = await tokenStore.readTokens();
    if (currentTokens == null || currentTokens.refreshToken.isEmpty) {
      await _handleRefreshFailure();
      handler.next(err);
      return;
    }

    try {
      final refreshed = await refreshCallback(currentTokens.refreshToken);
      await tokenStore.saveTokens(refreshed);

      final retryHeaders = Map<String, Object?>.from(options.headers);
      retryHeaders['Authorization'] = 'Bearer ${refreshed.accessToken}';
      final retryExtra = Map<String, Object?>.from(options.extra)
        ..[_retriedExtraKey] = true;

      final retryOptions = options.copyWith(
        headers: retryHeaders,
        extra: retryExtra,
      );

      final response = await dio.fetch<Object?>(retryOptions);
      handler.resolve(response);
    } on Object {
      await _handleRefreshFailure();
      handler.next(err);
    }
  }

  Future<void> _handleRefreshFailure() async {
    await tokenStore.clearTokens();
    if (onSessionExpired != null) {
      await onSessionExpired!();
    }
  }
}
