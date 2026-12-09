import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:focus_log/app/app_dependencies.dart';
import 'package:focus_log/core/bridges/native_bridges.g.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/core/services/permission_service.dart';
import 'package:focus_log/data/db/app_database.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this.dependencies});

  final AppDependencies dependencies;

  LocalPrivacyMode _privacyMode = LocalPrivacyMode.onDevicePreferred;
  LocalPrivacyMode get privacyMode => _privacyMode;

  int _audioRetentionDays = 7;
  int get audioRetentionDays => _audioRetentionDays;

  bool _calendarEnabled = true;
  bool get calendarEnabled => _calendarEnabled;

  List<String> _linkedProviders = const <String>[];
  List<String> get linkedProviders => _linkedProviders;

  List<AppBlockRule> _blockRules = const <AppBlockRule>[];
  List<AppBlockRule> get blockRules => _blockRules;

  Map<AppPermission, AppPermissionStatus> _permissionStatuses =
      const <AppPermission, AppPermissionStatus>{};
  Map<AppPermission, AppPermissionStatus> get permissionStatuses =>
      _permissionStatuses;

  int _pendingOutboxCount = 0;
  int get pendingOutboxCount => _pendingOutboxCount;

  String? _lastSyncedAt;
  String? get lastSyncedAt => _lastSyncedAt;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final userId = dependencies.currentUserId;
      final profile = await dependencies.profileRepository.getOrCreateProfile(
        userId,
      );
      _privacyMode = LocalPrivacyMode.fromWire(profile.privacyMode);
      _audioRetentionDays = profile.audioRetentionDays;
      _calendarEnabled = await dependencies.profileRepository.isCalendarEnabled();
      _linkedProviders = await dependencies.profileRepository.getLinkedProviders();
      _blockRules = await dependencies.blockRuleRepository.listActiveRules(
        userId,
      );
      _pendingOutboxCount =
          await dependencies.profileRepository.getPendingOutboxCount();
      _lastSyncedAt = await dependencies.syncEngine.getLastSyncedAt(userId);

      final statuses = <AppPermission, AppPermissionStatus>{};
      for (final perm in AppPermission.values) {
        statuses[perm] = await dependencies.permissionService.status(perm);
      }
      _permissionStatuses = statuses;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> linkProvider(String provider) async {
    final oidcToken = await dependencies.oidcSignInService.signIn(provider);
    if (oidcToken != null) {
      try {
        final remoteProviders = await dependencies.remoteCloudClient
            .linkOidcToken(oidcToken);
        if (remoteProviders != null) {
          _linkedProviders = await dependencies.profileRepository
              .setLinkedProviders(remoteProviders);
          _statusMessage = 'Linked $provider identity to current account.';
          notifyListeners();
          return;
        }
      } catch (_) {
        // Offline/dev fallback below.
      }
    }
    _linkedProviders = await dependencies.profileRepository.linkProvider(
      provider,
    );
    _statusMessage = 'Linked $provider identity to current account.';
    notifyListeners();
  }

  Future<void> setPrivacyMode(LocalPrivacyMode mode) async {
    await dependencies.profileRepository.updatePrivacyMode(
      dependencies.currentUserId,
      mode,
    );
    _privacyMode = mode;
    try {
      await dependencies.remoteCloudClient.patchRhythmProfile(
        privacyMode: mode,
      );
    } catch (_) {
      // Offline-safe: local preference is already persisted.
    }
    _statusMessage = 'Privacy mode set to ${mode.wireValue}.';
    notifyListeners();
  }

  Future<void> setAudioRetentionDays(int days) async {
    final updated = await dependencies.profileRepository.updateAudioRetentionDays(
      dependencies.currentUserId,
      days,
    );
    _audioRetentionDays = updated.audioRetentionDays;
    try {
      await dependencies.remoteCloudClient.patchRhythmProfile(
        audioRetentionDays: updated.audioRetentionDays,
      );
    } catch (_) {
      // Offline-safe: local retention setting is already persisted.
    }
    notifyListeners();
  }

  Future<void> setCalendarEnabled(bool enabled) async {
    await dependencies.profileRepository.setCalendarEnabled(enabled);
    _calendarEnabled = enabled;
    notifyListeners();
  }

  Future<void> toggleKeepActiveOnBreak(AppBlockRule rule, bool value) async {
    final decodedTokens =
        (jsonDecode(rule.platformAppTokensJson) as List<Object?>)
            .whereType<String>()
            .toList();
    final updated = await dependencies.blockRuleRepository.upsertRule(
      id: rule.id,
      userId: rule.userId,
      label: rule.label,
      platform: rule.platform,
      platformAppTokens: decodedTokens,
      mode: rule.mode,
      startsAt: rule.startsAt,
      endsAt: rule.endsAt,
      keepActiveOnBreak: value,
      shieldAttemptsCount: rule.shieldAttemptsCount,
      active: rule.active,
    );
    if (updated.active) {
      await dependencies.appShieldBridge.applyShieldRules(<ShieldRulePayload>[
        ShieldRulePayload(
          ruleId: updated.id,
          label: updated.label,
          packageTokens: decodedTokens,
          mode: updated.mode,
          keepActiveOnBreak: updated.keepActiveOnBreak,
          endsAtEpochMs: updated.endsAt == null
              ? null
              : DateTime.tryParse(updated.endsAt!)?.millisecondsSinceEpoch,
        ),
      ]);
    }
    await load();
  }

  Future<void> createScheduledInterval({
    required String label,
    required Duration duration,
    List<String>? packageTokens,
  }) async {
    final start = DateTime.now().toUtc();
    final end = start.add(duration);
    final tokens = packageTokens ??
        const <String>[
          'com.instagram.android',
          'com.twitter.android',
          'com.google.android.youtube',
        ];
    final created = await dependencies.blockRuleRepository.upsertRule(
      userId: dependencies.currentUserId,
      label: label,
      platform: 'all',
      platformAppTokens: tokens,
      mode: 'scheduled_interval',
      startsAt: start.toIso8601String(),
      endsAt: end.toIso8601String(),
      keepActiveOnBreak: false,
    );
    await dependencies.appShieldBridge.applyShieldRules(<ShieldRulePayload>[
      ShieldRulePayload(
        ruleId: created.id,
        label: created.label,
        packageTokens: tokens,
        mode: created.mode,
        keepActiveOnBreak: created.keepActiveOnBreak,
        endsAtEpochMs: end.millisecondsSinceEpoch,
      ),
    ]);
    _statusMessage = 'Scheduled block "$label" active.';
    await load();
  }

  Future<void> deleteRule(String ruleId) async {
    await dependencies.blockRuleRepository.softDeleteRule(ruleId: ruleId);
    await dependencies.appShieldBridge.applyShieldRules(<ShieldRulePayload>[
      ShieldRulePayload(
        ruleId: ruleId,
        label: '',
        packageTokens: const <String>[],
        mode: 'scheduled_interval',
        keepActiveOnBreak: false,
        endsAtEpochMs: 0,
      ),
    ]);
    await load();
  }

  Future<void> requestPermission(AppPermission permission) async {
    await dependencies.permissionService.request(permission);
    await load();
  }

  Future<void> openOsSettings() async {
    await dependencies.permissionService.openSystemSettings();
    _statusMessage = 'Opened OS permission settings.';
    notifyListeners();
  }

  Future<void> syncNow() async {
    final result = await dependencies.syncEngine.syncNow(
      userId: dependencies.currentUserId,
      privacyMode: _privacyMode,
    );
    _statusMessage = result.ok
        ? 'Synced ${result.syncedEntities} record(s).'
        : 'Sync queued offline: ${result.error}';
    await load();
  }

  Future<void> deleteAccountAndData() async {
    final tokens = await dependencies.tokenStore.readTokens();
    final hasRemoteSession =
        tokens != null && !tokens.accessToken.startsWith('local_');
    await dependencies.profileRepository.deleteAccountAndLocalData(
      onRemoteDelete: hasRemoteSession
          ? () async {
              await dependencies.remoteCloudClient.deleteAccount();
            }
          : null,
    );
  }
}
