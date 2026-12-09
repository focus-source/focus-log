import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:focus_log/core/auth/token_store.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';

class ProfileRepository {
  ProfileRepository({
    required this.db,
    required this.tokenStore,
  });

  final AppDatabase db;
  final TokenStore tokenStore;

  static const String _onboardingKey = 'onboarding_complete';
  static const String _linkedProvidersKey = 'linked_auth_providers';
  static const String _calendarEnabledKey = 'calendar_conflict_enabled';
  static const String _authUserIdKey = 'auth_user_id';

  Future<String?> getAuthenticatedUserId() async {
    final row = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals(_authUserIdKey)))
        .getSingleOrNull();
    final value = row?.value;
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> setAuthenticatedUserId(String userId) async {
    await db.into(db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            key: _authUserIdKey,
            value: userId,
          ),
        );
  }

  Future<UserRhythmProfile> getOrCreateProfile(String userId) async {
    final existing = await (db.select(db.userRhythmProfiles)
          ..where((t) => t.userId.equals(userId)))
        .getSingleOrNull();
    if (existing != null) {
      return existing;
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    await db.into(db.userRhythmProfiles).insert(
          UserRhythmProfilesCompanion.insert(
            userId: userId,
            updatedAt: nowIso,
          ),
        );
    return (db.select(db.userRhythmProfiles)
          ..where((t) => t.userId.equals(userId)))
        .getSingle();
  }

  Future<LocalPrivacyMode> getPrivacyMode(String userId) async {
    final profile = await getOrCreateProfile(userId);
    return LocalPrivacyMode.fromWire(profile.privacyMode);
  }

  Future<UserRhythmProfile> updatePrivacyMode(
    String userId,
    LocalPrivacyMode mode,
  ) async {
    await getOrCreateProfile(userId);
    final nowIso = DateTime.now().toUtc().toIso8601String();
    await (db.update(db.userRhythmProfiles)
          ..where((t) => t.userId.equals(userId)))
        .write(
          UserRhythmProfilesCompanion(
            privacyMode: Value(mode.wireValue),
            updatedAt: Value(nowIso),
          ),
        );
    return getOrCreateProfile(userId);
  }

  Future<UserRhythmProfile> updateAudioRetentionDays(
    String userId,
    int days,
  ) async {
    await getOrCreateProfile(userId);
    final nowIso = DateTime.now().toUtc().toIso8601String();
    await (db.update(db.userRhythmProfiles)
          ..where((t) => t.userId.equals(userId)))
        .write(
          UserRhythmProfilesCompanion(
            audioRetentionDays: Value(days.clamp(1, 30)),
            updatedAt: Value(nowIso),
          ),
        );
    return getOrCreateProfile(userId);
  }

  Future<bool> isOnboardingComplete() async {
    final row = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals(_onboardingKey)))
        .getSingleOrNull();
    return row?.value == 'true';
  }

  Future<void> setOnboardingComplete(bool complete) async {
    await db.into(db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            key: _onboardingKey,
            value: complete ? 'true' : 'false',
          ),
        );
  }

  Future<bool> isCalendarEnabled() async {
    final row = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals(_calendarEnabledKey)))
        .getSingleOrNull();
    return row == null ? true : row.value == 'true';
  }

  Future<void> setCalendarEnabled(bool enabled) async {
    await db.into(db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            key: _calendarEnabledKey,
            value: enabled ? 'true' : 'false',
          ),
        );
  }

  Future<List<String>> getLinkedProviders() async {
    final row = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals(_linkedProvidersKey)))
        .getSingleOrNull();
    if (row == null || row.value.isEmpty) {
      return const <String>[];
    }
    final decoded = jsonDecode(row.value);
    if (decoded is! List<Object?>) {
      return const <String>[];
    }
    return decoded.whereType<String>().toList();
  }

  Future<List<String>> linkProvider(String provider) async {
    final current = List<String>.from(await getLinkedProviders());
    if (!current.contains(provider)) {
      current.add(provider);
      await setLinkedProviders(current);
    }
    return current;
  }

  Future<List<String>> setLinkedProviders(List<String> providers) async {
    final unique = providers.toSet().toList();
    await db.into(db.syncMetadata).insertOnConflictUpdate(
          SyncMetadataCompanion.insert(
            key: _linkedProvidersKey,
            value: jsonEncode(unique),
          ),
        );
    return unique;
  }

  Future<int> getPendingOutboxCount() async {
    final rows = await (db.select(db.syncOutbox)
          ..where((t) => t.status.isIn(const <String>['pending', 'failed'])))
        .get();
    return rows.length;
  }

  /// Purges remote (if callback supplied) and all local Drift + secure token data (QA-18).
  Future<void> deleteAccountAndLocalData({
    Future<void> Function()? onRemoteDelete,
  }) async {
    if (onRemoteDelete != null) {
      await onRemoteDelete();
    }
    await db.clearAllLocalData();
    await tokenStore.clearTokens();
  }
}
