import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/auth/oidc_sign_in_service.dart';
import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/features/insights/insights_view_model.dart';
import 'package:focus_log/features/onboarding/onboarding_view_model.dart';
import 'package:focus_log/features/settings/settings_view_model.dart';

class _FakeOidcSignInService implements OidcSignInService {
  @override
  Future<OidcIdTokenResult?> signIn(String provider) async {
    return OidcIdTokenResult(
      provider: provider,
      idToken: 'fake_oidc_token_$provider',
    );
  }
}

class _FakeRemoteCloudClient implements RemoteCloudClient {
  bool deletedRemote = false;
  LocalPrivacyMode? lastPatchedPrivacy;
  int? lastPatchedRetention;
  final List<String> decisions = <String>[];

  @override
  Future<RemoteAuthExchangeResult?> exchangeOidcToken(
    OidcIdTokenResult token,
  ) async {
    return RemoteAuthExchangeResult(
      userId: 'usr_remote_42',
      tokens: AuthTokens(
        accessToken: 'jwt_real_access',
        refreshToken: 'jwt_real_refresh',
        expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      ),
      linkedProviders: <String>[token.provider],
    );
  }

  @override
  Future<List<String>?> linkOidcToken(OidcIdTokenResult token) async {
    return <String>{'google', token.provider}.toList();
  }

  @override
  Future<void> patchRhythmProfile({
    LocalPrivacyMode? privacyMode,
    int? audioRetentionDays,
  }) async {
    if (privacyMode != null) {
      lastPatchedPrivacy = privacyMode;
    }
    if (audioRetentionDays != null) {
      lastPatchedRetention = audioRetentionDays;
    }
  }

  @override
  Future<void> deleteAccount() async {
    deletedRemote = true;
  }

  @override
  Future<void> sendCoachingDecision({
    required String suggestionId,
    required String decision,
  }) async {
    decisions.add('$suggestionId:$decision');
  }

  @override
  Future<List<RemoteCoachingSuggestionItem>> fetchCoachingSuggestions() async {
    return const <RemoteCoachingSuggestionItem>[];
  }
}

class _FakeCalendarApi extends CalendarApi {
  @override
  Future<List<CalendarEventPayload>> listUpcomingEvents(
    int startEpochMs,
    int endEpochMs,
  ) async {
    return <CalendarEventPayload>[
      CalendarEventPayload(
        title: 'Design Review',
        startsAtIso: DateTime.fromMillisecondsSinceEpoch(
          startEpochMs + 600000,
          isUtc: true,
        ).toIso8601String(),
        endsAtIso: DateTime.fromMillisecondsSinceEpoch(
          startEpochMs + 1800000,
          isUtc: true,
        ).toIso8601String(),
      ),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'OIDC exchange persists real userId, patches profile, sends coaching decisions, and calls DELETE /v1/me',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final remote = _FakeRemoteCloudClient();
      final shieldBridge = InMemoryAppShieldBridge()
        ..installedApps = <InstalledAppInfo>[
          InstalledAppInfo(
            packageName: 'com.instagram.android',
            displayName: 'Instagram',
            isSystemApp: false,
          ),
          InstalledAppInfo(
            packageName: 'com.google.android.youtube',
            displayName: 'YouTube',
            isSystemApp: false,
          ),
        ];

      final deps = AppDependencies.forTesting(
        db: db,
        oidcSignInService: _FakeOidcSignInService(),
        remoteCloudClient: remote,
        appShieldBridge: shieldBridge,
      );

      final onboarding = OnboardingViewModel(dependencies: deps);
      await onboarding.loadInstalledApps();
      expect(onboarding.availableApps, containsAll(<String>['Instagram', 'YouTube']));

      await onboarding.signInWithProvider('google');
      expect(deps.currentUserId, equals('usr_remote_42'));
      expect(
        await deps.profileRepository.getAuthenticatedUserId(),
        equals('usr_remote_42'),
      );

      final settings = SettingsViewModel(dependencies: deps);
      await settings.load();
      await settings.setPrivacyMode(LocalPrivacyMode.cloudAssisted);
      await settings.setAudioRetentionDays(14);
      expect(remote.lastPatchedPrivacy, equals(LocalPrivacyMode.cloudAssisted));
      expect(remote.lastPatchedRetention, equals(14));

      final suggestion = await deps.coachingRepository.seedSuggestion(
        userId: deps.currentUserId,
        periodStart: '2026-12-01',
        periodEnd: '2026-12-08',
        suggestionType: 'block_duration_adjust',
        title: 'Shorten deep blocks',
        description: 'Try 35m blocks.',
        rationaleMetrics: <String, Object?>{'completion_rate': 0.6},
        recommendedAction: <String, Object?>{'focus_sec': 2100},
      );
      final insights = InsightsViewModel(dependencies: deps);
      await insights.applySuggestion(suggestion);
      expect(remote.decisions, contains('${suggestion.id}:applied'));

      await settings.deleteAccountAndData();
      expect(remote.deletedRemote, isTrue);
      expect(await deps.tokenStore.readTokens(), isNull);

      await deps.dispose();
    },
  );

  test('PigeonCalendarService maps native CalendarApi events to LocalCalendarConflict', () async {
    final service = PigeonCalendarService(api: _FakeCalendarApi());
    final conflicts = await service.fetchUpcomingConflicts(
      start: DateTime.utc(2026, 12, 9, 10, 0),
      window: const Duration(hours: 1),
    );
    expect(conflicts, hasLength(1));
    expect(conflicts.first.title, equals('Design Review'));
  });
}
