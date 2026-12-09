import 'dart:async';

import 'package:dio/dio.dart';
import 'package:focus_log_api/focus_log_api.dart' as api;

import 'package:focus_log/core/auth/oidc_sign_in_service.dart';
import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/bridges/native_bridge_controller.dart';
import 'package:focus_log/core/network/auth_interceptor.dart';
import 'package:focus_log/core/services/calendar_service.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/core/services/soundscape_service.dart';
import 'package:focus_log/core/services/voice_capture_service.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/repositories/block_rule_repository.dart';
import 'package:focus_log/data/repositories/break_session_repository.dart';
import 'package:focus_log/data/repositories/coaching_repository.dart';
import 'package:focus_log/data/repositories/focus_window_repository.dart';
import 'package:focus_log/data/repositories/interruption_repository.dart';
import 'package:focus_log/data/repositories/open_loop_repository.dart';
import 'package:focus_log/data/repositories/profile_repository.dart';
import 'package:focus_log/data/sync/sync_engine.dart';
import 'package:focus_log/data/sync/sync_lifecycle_coordinator.dart';

class AppDependencies {
  AppDependencies({
    required this.db,
    required this.tokenStore,
    required this.oidcSignInService,
    required this.remoteCloudClient,
    required this.permissionService,
    required this.calendarService,
    required this.soundscapeService,
    required this.voiceCaptureService,
    required this.liveTimerBridge,
    required this.appShieldBridge,
    required this.syncEngine,
    required this.focusWindowRepository,
    required this.interruptionRepository,
    required this.openLoopRepository,
    required this.blockRuleRepository,
    required this.breakSessionRepository,
    required this.profileRepository,
    required this.coachingRepository,
    String currentUserId = 'usr_local',
  }) : _currentUserId = _normalizeUserId(currentUserId) {
    syncLifecycleCoordinator = SyncLifecycleCoordinator(
      syncEngine: syncEngine,
      tokenStore: tokenStore,
      profileRepository: profileRepository,
      userIdProvider: () => _currentUserId,
    );
  }

  static String _normalizeUserId(String value) => value;

  static const String defaultApiBaseUrl = String.fromEnvironment(
    'FOCUS_LOG_API_URL',
    defaultValue: 'https://api.focuslog.app',
  );

  factory AppDependencies.production({
    String baseUrl = defaultApiBaseUrl,
  }) {
    final db = AppDatabase.defaults();
    final tokenStore = SecureTokenStore();
    final dio = Dio(BaseOptions(baseUrl: baseUrl));
    final apiClient = api.FocusLogApiClient(dio);

    dio.interceptors.add(
      AuthRefreshInterceptor(
        dio: dio,
        tokenStore: tokenStore,
        refreshCallback: (refreshToken) async {
          final res = await apiClient.auth.postV1AuthRefresh(
            body: api.AuthRefreshRequest(refreshToken: refreshToken),
          );
          return AuthTokens(
            accessToken: res.accessToken,
            refreshToken: res.refreshToken,
            expiresAt: DateTime.now().toUtc().add(
              Duration(seconds: res.expiresIn),
            ),
          );
        },
      ),
    );

    final shieldBridge = PigeonAppShieldBridge();
    final permissionService = PigeonPermissionService(
      shieldBridge: shieldBridge,
    );
    final blockRuleRepo = BlockRuleRepository(db: db);
    final voiceCaptureService = PigeonVoiceCaptureService(
      onShieldAttemptBlockedEvent: (String _, String ruleId) {
        unawaited(blockRuleRepo.incrementShieldAttempts(ruleId: ruleId));
      },
    )..attachCallbacks();

    return AppDependencies(
      db: db,
      tokenStore: tokenStore,
      oidcSignInService: const DevOidcSignInService(),
      remoteCloudClient: ApiRemoteCloudClient(apiClient),
      permissionService: permissionService,
      calendarService: PigeonCalendarService(),
      soundscapeService: JustAudioSoundscapeService(),
      voiceCaptureService: voiceCaptureService,
      liveTimerBridge: PigeonLiveTimerBridge(),
      appShieldBridge: shieldBridge,
      syncEngine: SyncEngine(
        db: db,
        transport: ApiSyncTransport(apiClient),
      ),
      focusWindowRepository: FocusWindowRepository(
        db: db,
        cloudProposeWindow: FocusWindowRepository.fromApiClient(apiClient),
      ),
      interruptionRepository: InterruptionRepository(db: db),
      openLoopRepository: OpenLoopRepository(db: db),
      blockRuleRepository: blockRuleRepo,
      breakSessionRepository: BreakSessionRepository(
        db: db,
        cloudBreakPlan: BreakSessionRepository.fromApiClient(apiClient),
      ),
      profileRepository: ProfileRepository(db: db, tokenStore: tokenStore),
      coachingRepository: CoachingRepository(
        db: db,
        blockRuleRepository: blockRuleRepo,
      ),
    );
  }

  factory AppDependencies.forTesting({
    required AppDatabase db,
    TokenStore? tokenStore,
    OidcSignInService? oidcSignInService,
    RemoteCloudClient? remoteCloudClient,
    AppPermissionService? permissionService,
    CalendarService? calendarService,
    SoundscapeService? soundscapeService,
    VoiceCaptureService? voiceCaptureService,
    LiveTimerBridge? liveTimerBridge,
    AppShieldBridge? appShieldBridge,
    SyncTransport? syncTransport,
    CloudProposeWindowCallback? cloudProposeWindow,
    CloudBreakPlanCallback? cloudBreakPlan,
    String currentUserId = 'usr_test',
  }) {
    final resolvedTokenStore = tokenStore ?? InMemoryTokenStore();
    final resolvedPermissions =
        permissionService ?? InMemoryPermissionService();
    final resolvedCalendar = calendarService ?? InMemoryCalendarService();
    final resolvedSoundscape = soundscapeService ?? LocalSoundscapeService();
    final resolvedVoice =
        voiceCaptureService ??
        SimulatedVoiceCaptureService(permissionService: resolvedPermissions);
    final blockRuleRepo = BlockRuleRepository(db: db);

    return AppDependencies(
      db: db,
      tokenStore: resolvedTokenStore,
      oidcSignInService: oidcSignInService ?? const DevOidcSignInService(),
      remoteCloudClient: remoteCloudClient ?? const NoopRemoteCloudClient(),
      permissionService: resolvedPermissions,
      calendarService: resolvedCalendar,
      soundscapeService: resolvedSoundscape,
      voiceCaptureService: resolvedVoice,
      liveTimerBridge: liveTimerBridge ?? InMemoryLiveTimerBridge(),
      appShieldBridge: appShieldBridge ?? InMemoryAppShieldBridge(),
      syncEngine: SyncEngine(
        db: db,
        transport: syncTransport ?? _OfflineStubSyncTransport(),
      ),
      focusWindowRepository: FocusWindowRepository(
        db: db,
        cloudProposeWindow: cloudProposeWindow,
      ),
      interruptionRepository: InterruptionRepository(db: db),
      openLoopRepository: OpenLoopRepository(db: db),
      blockRuleRepository: blockRuleRepo,
      breakSessionRepository: BreakSessionRepository(
        db: db,
        cloudBreakPlan: cloudBreakPlan,
      ),
      profileRepository: ProfileRepository(
        db: db,
        tokenStore: resolvedTokenStore,
      ),
      coachingRepository: CoachingRepository(
        db: db,
        blockRuleRepository: blockRuleRepo,
      ),
      currentUserId: currentUserId,
    );
  }

  final AppDatabase db;
  final TokenStore tokenStore;
  final OidcSignInService oidcSignInService;
  final RemoteCloudClient remoteCloudClient;
  final AppPermissionService permissionService;
  final CalendarService calendarService;
  final SoundscapeService soundscapeService;
  final VoiceCaptureService voiceCaptureService;
  final LiveTimerBridge liveTimerBridge;
  final AppShieldBridge appShieldBridge;
  final SyncEngine syncEngine;
  late final SyncLifecycleCoordinator syncLifecycleCoordinator;
  final FocusWindowRepository focusWindowRepository;
  final InterruptionRepository interruptionRepository;
  final OpenLoopRepository openLoopRepository;
  final BlockRuleRepository blockRuleRepository;
  final BreakSessionRepository breakSessionRepository;
  final ProfileRepository profileRepository;
  final CoachingRepository coachingRepository;

  String _currentUserId;
  String get currentUserId => _currentUserId;

  Future<void> hydrateSession() async {
    final storedUserId = await profileRepository.getAuthenticatedUserId();
    if (storedUserId != null && storedUserId.isNotEmpty) {
      _currentUserId = storedUserId;
    }
  }

  Future<void> setCurrentUserId(String userId) async {
    _currentUserId = userId;
    await profileRepository.setAuthenticatedUserId(userId);
  }

  Future<void> dispose() async {
    syncLifecycleCoordinator.detach();
    soundscapeService.dispose();
    voiceCaptureService.dispose();
    await db.close();
  }
}

class _OfflineStubSyncTransport implements SyncTransport {
  @override
  Future<SyncBatchResult> syncBatch(Map<String, Object?> requestPayload) async {
    return SyncBatchResult(
      syncedAt: DateTime.now().toUtc().toIso8601String(),
      acceptedIds: const SyncAcceptedIds(),
    );
  }

  @override
  Future<AudioUploadResult> uploadInterruptionAudio(
    String interruptionId,
    List<int> bytes,
    String mimeType,
  ) async {
    return AudioUploadResult(audioR2Key: 'audio/local/$interruptionId.m4a');
  }

  @override
  Future<EnrichInterruptionResult> enrichInterruption(
    String interruptionId, {
    String? transcript,
    required int remainingFocusSec,
    required int interruptionElapsedSec,
  }) async {
    return EnrichInterruptionResult(
      aiCategory: 'other',
      aiSummary: transcript ?? 'Offline interruption',
      aiReentryBrief: 'Resume focus when ready.',
      transcript: transcript,
    );
  }
}
