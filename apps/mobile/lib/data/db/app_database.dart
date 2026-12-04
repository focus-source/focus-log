import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:focus_log/data/db/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    UserRhythmProfiles,
    AppBlockRules,
    FocusWindows,
    InterruptionLogs,
    OpenLoops,
    BreakSessions,
    CoachingSuggestions,
    DailyFocusRollups,
    SyncOutbox,
    AudioUploadQueue,
    SyncMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults() : super(driftDatabase(name: 'focus_log_db'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Enqueues an idempotent entity mutation into [syncOutbox].
  Future<void> enqueueOutbox({
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
    required String clientUpdatedAt,
    String? nowIso,
  }) async {
    final ts = nowIso ?? DateTime.now().toUtc().toIso8601String();
    await into(syncOutbox).insert(
      SyncOutboxCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        payloadJson: jsonEncode(payload),
        clientUpdatedAt: clientUpdatedAt,
        createdAt: ts,
        updatedAt: ts,
      ),
    );
  }

  /// Purges all local user data (used on account deletion QA-18 / logout).
  Future<void> clearAllLocalData() async {
    await transaction(() async {
      await delete(syncOutbox).go();
      await delete(audioUploadQueue).go();
      await delete(syncMetadata).go();
      await delete(openLoops).go();
      await delete(breakSessions).go();
      await delete(interruptionLogs).go();
      await delete(focusWindows).go();
      await delete(appBlockRules).go();
      await delete(coachingSuggestions).go();
      await delete(dailyFocusRollups).go();
      await delete(userRhythmProfiles).go();
    });
  }
}
