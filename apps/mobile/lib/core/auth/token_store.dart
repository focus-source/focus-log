import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Immutable OAuth/session token bundle stored on the client.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  bool isExpired({DateTime? now, Duration skew = const Duration(seconds: 30)}) {
    final reference = (now ?? DateTime.now().toUtc()).add(skew);
    return !expiresAt.isAfter(reference);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toUtc().toIso8601String(),
  };

  factory AuthTokens.fromJson(Map<String, Object?> json) {
    return AuthTokens(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String).toUtc(),
    );
  }
}

/// Persistence interface for access and refresh tokens.
abstract interface class TokenStore {
  Future<AuthTokens?> readTokens();
  Future<void> saveTokens(AuthTokens tokens);
  Future<void> clearTokens();
}

/// Encrypted token storage backed by [FlutterSecureStorage].
class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _storageKey = 'focus_log_auth_tokens_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> readTokens() async {
    final raw = await _storage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, Object?>) {
      return null;
    }
    return AuthTokens.fromJson(decoded);
  }

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    await _storage.write(
      key: _storageKey,
      value: jsonEncode(tokens.toJson()),
    );
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: _storageKey);
  }
}

/// Deterministic in-memory [TokenStore] for unit tests.
class InMemoryTokenStore implements TokenStore {
  AuthTokens? _tokens;

  @override
  Future<AuthTokens?> readTokens() async => _tokens;

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clearTokens() async {
    _tokens = null;
  }
}
