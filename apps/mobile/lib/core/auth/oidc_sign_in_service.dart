import 'package:focus_log_api/focus_log_api.dart' as api;

import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';

/// Result returned by a native or dev OIDC identity provider sign-in flow.
class OidcIdTokenResult {
  const OidcIdTokenResult({
    required this.provider,
    required this.idToken,
    this.nonce,
    this.displayName,
  });

  final String provider;
  final String idToken;
  final String? nonce;
  final String? displayName;
}

/// Abstraction over native Google Sign-In / Sign in with Apple SDKs.
abstract interface class OidcSignInService {
  Future<OidcIdTokenResult?> signIn(String provider);
}

/// Dev/pre-store OIDC provider used before Play Store / App Store OAuth
/// client IDs are provisioned. Can be overridden via `--dart-define`.
class DevOidcSignInService implements OidcSignInService {
  const DevOidcSignInService({
    this.authMode = defaultAuthMode,
    this.devIdToken = defaultDevIdToken,
  });

  static const String defaultAuthMode = String.fromEnvironment(
    'FOCUS_LOG_AUTH_MODE',
    defaultValue: 'dev',
  );

  static const String defaultDevIdToken = String.fromEnvironment(
    'FOCUS_LOG_DEV_ID_TOKEN',
    defaultValue: '',
  );

  final String authMode;
  final String devIdToken;

  @override
  Future<OidcIdTokenResult?> signIn(String provider) async {
    if (devIdToken.isNotEmpty) {
      return OidcIdTokenResult(
        provider: provider,
        idToken: devIdToken,
      );
    }
    return null;
  }
}

class RemoteAuthExchangeResult {
  const RemoteAuthExchangeResult({
    required this.userId,
    required this.tokens,
    required this.linkedProviders,
  });

  final String userId;
  final AuthTokens tokens;
  final List<String> linkedProviders;
}

class RemoteCoachingSuggestionItem {
  const RemoteCoachingSuggestionItem({
    required this.id,
    required this.userId,
    required this.periodStart,
    required this.periodEnd,
    required this.suggestionType,
    required this.title,
    required this.description,
    required this.rationaleMetrics,
    required this.recommendedAction,
    required this.status,
  });

  final String id;
  final String userId;
  final String periodStart;
  final String periodEnd;
  final String suggestionType;
  final String title;
  final String description;
  final Map<String, Object?> rationaleMetrics;
  final Map<String, Object?> recommendedAction;
  final String status;
}

/// Narrow facade over [api.FocusLogApiClient] for auth, profile, account
/// deletion, and coaching endpoints so view models remain testable offline.
abstract interface class RemoteCloudClient {
  Future<RemoteAuthExchangeResult?> exchangeOidcToken(OidcIdTokenResult token);

  Future<List<String>?> linkOidcToken(OidcIdTokenResult token);

  Future<void> patchRhythmProfile({
    LocalPrivacyMode? privacyMode,
    int? audioRetentionDays,
  });

  Future<void> deleteAccount();

  Future<void> sendCoachingDecision({
    required String suggestionId,
    required String decision,
  });

  Future<List<RemoteCoachingSuggestionItem>> fetchCoachingSuggestions();
}

class ApiRemoteCloudClient implements RemoteCloudClient {
  ApiRemoteCloudClient(this._client);

  final api.FocusLogApiClient _client;

  api.OidcProvider _mapProvider(String provider) {
    return provider == 'apple'
        ? api.OidcProvider.apple
        : api.OidcProvider.google;
  }

  api.PrivacyMode _mapPrivacyMode(LocalPrivacyMode mode) {
    return switch (mode) {
      LocalPrivacyMode.onDeviceOnly => api.PrivacyMode.onDeviceOnly,
      LocalPrivacyMode.onDevicePreferred => api.PrivacyMode.onDevicePreferred,
      LocalPrivacyMode.cloudAssisted => api.PrivacyMode.cloudAssisted,
    };
  }

  @override
  Future<RemoteAuthExchangeResult?> exchangeOidcToken(
    OidcIdTokenResult token,
  ) async {
    final res = await _client.auth.postV1AuthExchange(
      body: api.AuthExchangeRequest(
        provider: _mapProvider(token.provider),
        idToken: token.idToken,
        nonce: token.nonce,
        displayName: token.displayName,
      ),
    );
    return RemoteAuthExchangeResult(
      userId: res.user.id,
      tokens: AuthTokens(
        accessToken: res.accessToken,
        refreshToken: res.refreshToken,
        expiresAt: DateTime.now().toUtc().add(
          Duration(seconds: res.expiresIn),
        ),
      ),
      linkedProviders: res.identities.map((i) => i.provider.value).toList(),
    );
  }

  @override
  Future<List<String>?> linkOidcToken(OidcIdTokenResult token) async {
    final res = await _client.auth.postV1AuthLink(
      body: api.AuthLinkRequest(
        provider: _mapProvider(token.provider),
        idToken: token.idToken,
        nonce: token.nonce,
      ),
    );
    return res.identities.map((i) => i.provider.value).toList();
  }

  @override
  Future<void> patchRhythmProfile({
    LocalPrivacyMode? privacyMode,
    int? audioRetentionDays,
  }) async {
    await _client.profile.patchV1MeRhythmProfile(
      body: api.PatchRhythmProfileRequest(
        privacyMode:
            privacyMode == null ? null : _mapPrivacyMode(privacyMode),
        audioRetentionDays: audioRetentionDays,
      ),
    );
  }

  @override
  Future<void> deleteAccount() async {
    await _client.profile.deleteV1Me();
  }

  @override
  Future<void> sendCoachingDecision({
    required String suggestionId,
    required String decision,
  }) async {
    final wire = decision == 'applied'
        ? api.CoachingDecisionRequestDecision.applied
        : api.CoachingDecisionRequestDecision.dismissed;
    await _client.coaching.postV1CoachingSuggestionsByIdDecision(
      id: suggestionId,
      body: api.CoachingDecisionRequest(decision: wire),
    );
  }

  @override
  Future<List<RemoteCoachingSuggestionItem>> fetchCoachingSuggestions() async {
    final res = await _client.coaching.getV1CoachingSuggestions();
    return res.items
        .map(
          (item) => RemoteCoachingSuggestionItem(
            id: item.id,
            userId: item.userId,
            periodStart: item.periodStart,
            periodEnd: item.periodEnd,
            suggestionType: item.suggestionType.value,
            title: item.title,
            description: item.description,
            rationaleMetrics: item.rationaleMetrics,
            recommendedAction: item.recommendedAction,
            status: item.status.value,
          ),
        )
        .toList();
  }
}

class NoopRemoteCloudClient implements RemoteCloudClient {
  const NoopRemoteCloudClient();

  @override
  Future<RemoteAuthExchangeResult?> exchangeOidcToken(
    OidcIdTokenResult token,
  ) async {
    return null;
  }

  @override
  Future<List<String>?> linkOidcToken(OidcIdTokenResult token) async {
    return null;
  }

  @override
  Future<void> patchRhythmProfile({
    LocalPrivacyMode? privacyMode,
    int? audioRetentionDays,
  }) async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> sendCoachingDecision({
    required String suggestionId,
    required String decision,
  }) async {}

  @override
  Future<List<RemoteCoachingSuggestionItem>> fetchCoachingSuggestions() async {
    return const <RemoteCoachingSuggestionItem>[];
  }
}
