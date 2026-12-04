import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:focus_log_api/focus_log_api.dart' as api;

import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';

class SyncAcceptedIds {
  const SyncAcceptedIds({
    this.focusWindows = const [],
    this.interruptionLogs = const [],
    this.openLoops = const [],
    this.breakSessions = const [],
    this.appBlockRules = const [],
  });

  final List<String> focusWindows;
  final List<String> interruptionLogs;
  final List<String> openLoops;
  final List<String> breakSessions;
  final List<String> appBlockRules;
}

class SyncCoachingSuggestionDto {
  const SyncCoachingSuggestionDto({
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
    required this.createdAt,
    required this.updatedAt,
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
  final String createdAt;
  final String updatedAt;
}

class SyncBatchResult {
  const SyncBatchResult({
    required this.syncedAt,
    required this.acceptedIds,
    this.coachingSuggestions = const [],
  });

  final String syncedAt;
  final SyncAcceptedIds acceptedIds;
  final List<SyncCoachingSuggestionDto> coachingSuggestions;
}

class AudioUploadResult {
  const AudioUploadResult({required this.audioR2Key});

  final String audioR2Key;
}

class EnrichInterruptionResult {
  const EnrichInterruptionResult({
    required this.aiCategory,
    required this.aiSummary,
    required this.aiReentryBrief,
    this.transcript,
  });

  final String? aiCategory;
  final String? aiSummary;
  final String? aiReentryBrief;
  final String? transcript;
}

class SyncRunSummary {
  const SyncRunSummary({
    required this.ok,
    required this.syncedEntities,
    this.syncedAt,
    this.error,
  });

  final bool ok;
  final int syncedEntities;
  final String? syncedAt;
  final String? error;
}

abstract interface class SyncTransport {
  Future<SyncBatchResult> syncBatch(Map<String, Object?> requestPayload);

  Future<AudioUploadResult> uploadInterruptionAudio(
    String interruptionId,
    List<int> bytes,
    String mimeType,
  );

  Future<EnrichInterruptionResult> enrichInterruption(
    String interruptionId, {
    String? transcript,
    required int remainingFocusSec,
    required int interruptionElapsedSec,
  });
}

/// Production [SyncTransport] backed by the generated OpenAPI [api.FocusLogApiClient].
class ApiSyncTransport implements SyncTransport {
  ApiSyncTransport(this._client);

  final api.FocusLogApiClient _client;

  @override
  Future<SyncBatchResult> syncBatch(Map<String, Object?> requestPayload) async {
    final req = api.SyncBatchRequest.fromJson(requestPayload);
    final res = await _client.sync2.postV1SyncBatch(body: req);
    return SyncBatchResult(
      syncedAt: res.syncedAt.toUtc().toIso8601String(),
      acceptedIds: SyncAcceptedIds(
        focusWindows: res.acceptedIds.focusWindows,
        interruptionLogs: res.acceptedIds.interruptionLogs,
        openLoops: res.acceptedIds.openLoops,
        breakSessions: res.acceptedIds.breakSessions,
        appBlockRules: res.acceptedIds.appBlockRules,
      ),
      coachingSuggestions: res.coachingSuggestions
          .map(
            (api.CoachingSuggestion s) => SyncCoachingSuggestionDto(
              id: s.id,
              userId: s.userId,
              periodStart: s.periodStart,
              periodEnd: s.periodEnd,
              suggestionType: s.suggestionType.toJson(),
              title: s.title,
              description: s.description,
              rationaleMetrics: s.rationaleMetrics,
              recommendedAction: s.recommendedAction,
              status: s.status.toJson(),
              createdAt: s.createdAt.toUtc().toIso8601String(),
              updatedAt: s.updatedAt.toUtc().toIso8601String(),
            ),
          )
          .toList(),
    );
  }

  @override
  Future<AudioUploadResult> uploadInterruptionAudio(
    String interruptionId,
    List<int> bytes,
    String mimeType,
  ) async {
    final res = await _client.interruptions.putV1InterruptionsByIdAudio(
      id: interruptionId,
      body: bytes,
      options: Options(contentType: mimeType),
    );
    return AudioUploadResult(audioR2Key: res.audioR2Key);
  }

  @override
  Future<EnrichInterruptionResult> enrichInterruption(
    String interruptionId, {
    String? transcript,
    required int remainingFocusSec,
    required int interruptionElapsedSec,
  }) async {
    final res = await _client.interruptions.postV1InterruptionsByIdEnrich(
      id: interruptionId,
      body: api.EnrichInterruptionRequest(
        transcript: transcript,
        remainingFocusSec: remainingFocusSec,
        interruptionElapsedSec: interruptionElapsedSec,
      ),
    );
    return EnrichInterruptionResult(
      aiCategory: res.interruptionLog.aiCategory?.toJson(),
      aiSummary: res.interruptionLog.aiSummary,
      aiReentryBrief: res.interruptionLog.aiReentryBrief,
      transcript: res.interruptionLog.transcript,
    );
  }
}

/// Coordinates offline-first batch sync outbox replay and privacy-guarded audio uploads.
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.transport,
  });

  static const int maxAudioBytes = 2 * 1024 * 1024;
  static const String entityFocusWindow = 'focus_window';
  static const String entityInterruptionLog = 'interruption_log';
  static const String entityOpenLoop = 'open_loop';
  static const String entityBreakSession = 'break_session';
  static const String entityAppBlockRule = 'app_block_rule';

  final AppDatabase db;
  final SyncTransport transport;

  String _cursorKey(String userId) => 'last_synced_at:$userId';

  Future<String?> getLastSyncedAt(String userId) async {
    final row = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals(_cursorKey(userId))))
        .getSingleOrNull();
    return row?.value;
  }

  /// Flushes pending and previously failed outbox items with LWW deduplication.
  Future<SyncRunSummary> syncNow({
    required String userId,
    required LocalPrivacyMode privacyMode,
  }) async {
    final rows = await (db.select(db.syncOutbox)
          ..where((t) => t.status.isIn(const <String>['pending', 'failed']))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    if (rows.isEmpty) {
      return SyncRunSummary(
        ok: true,
        syncedEntities: 0,
        syncedAt: await getLastSyncedAt(userId),
      );
    }

    // Deduplicate by (entityType, entityId) using newest clientUpdatedAt (LWW).
    final latestByKey = <String, SyncOutboxData>{};
    for (final row in rows) {
      final composite = '${row.entityType}:${row.entityId}';
      final prev = latestByKey[composite];
      if (prev == null ||
          row.clientUpdatedAt.compareTo(prev.clientUpdatedAt) >= 0) {
        latestByKey[composite] = row;
      }
    }

    final focusWindowsPayload = <Map<String, Object?>>[];
    final interruptionLogsPayload = <Map<String, Object?>>[];
    final openLoopsPayload = <Map<String, Object?>>[];
    final breakSessionsPayload = <Map<String, Object?>>[];
    final appBlockRulesPayload = <Map<String, Object?>>[];

    for (final entry in latestByKey.values) {
      final decoded = jsonDecode(entry.payloadJson);
      if (decoded is! Map<String, Object?>) {
        continue;
      }
      switch (entry.entityType) {
        case entityFocusWindow:
          focusWindowsPayload.add(decoded);
        case entityInterruptionLog:
          interruptionLogsPayload.add(decoded);
        case entityOpenLoop:
          openLoopsPayload.add(decoded);
        case entityBreakSession:
          breakSessionsPayload.add(decoded);
        case entityAppBlockRule:
          appBlockRulesPayload.add(decoded);
      }
    }

    final lastSyncedAt = await getLastSyncedAt(userId);
    final requestPayload = <String, Object?>{
      'last_synced_at': ?lastSyncedAt,
      'app_block_rules': appBlockRulesPayload,
      'focus_windows': focusWindowsPayload,
      'interruption_logs': interruptionLogsPayload,
      'open_loops': openLoopsPayload,
      'break_sessions': breakSessionsPayload,
    };

    try {
      final result = await transport.syncBatch(requestPayload);
      final snapshotIds = rows.map((r) => r.id).toList();

      await db.transaction(() async {
        if (snapshotIds.isNotEmpty) {
          await (db.delete(db.syncOutbox)
                ..where((t) => t.id.isIn(snapshotIds)))
              .go();
        }

        if (result.acceptedIds.focusWindows.isNotEmpty) {
          await (db.update(db.focusWindows)
                ..where((t) => t.id.isIn(result.acceptedIds.focusWindows)))
              .write(FocusWindowsCompanion(syncedAt: Value(result.syncedAt)));
        }
        if (result.acceptedIds.interruptionLogs.isNotEmpty) {
          await (db.update(db.interruptionLogs)
                ..where((t) => t.id.isIn(result.acceptedIds.interruptionLogs)))
              .write(
                InterruptionLogsCompanion(syncedAt: Value(result.syncedAt)),
              );
        }
        if (result.acceptedIds.openLoops.isNotEmpty) {
          await (db.update(db.openLoops)
                ..where((t) => t.id.isIn(result.acceptedIds.openLoops)))
              .write(OpenLoopsCompanion(syncedAt: Value(result.syncedAt)));
        }
        if (result.acceptedIds.breakSessions.isNotEmpty) {
          await (db.update(db.breakSessions)
                ..where((t) => t.id.isIn(result.acceptedIds.breakSessions)))
              .write(BreakSessionsCompanion(syncedAt: Value(result.syncedAt)));
        }
        if (result.acceptedIds.appBlockRules.isNotEmpty) {
          await (db.update(db.appBlockRules)
                ..where((t) => t.id.isIn(result.acceptedIds.appBlockRules)))
              .write(AppBlockRulesCompanion(syncedAt: Value(result.syncedAt)));
        }

        for (final sug in result.coachingSuggestions) {
          await db.into(db.coachingSuggestions).insertOnConflictUpdate(
                CoachingSuggestionsCompanion.insert(
                  id: sug.id,
                  userId: sug.userId,
                  periodStart: sug.periodStart,
                  periodEnd: sug.periodEnd,
                  suggestionType: sug.suggestionType,
                  title: sug.title,
                  description: sug.description,
                  rationaleMetricsJson: Value(jsonEncode(sug.rationaleMetrics)),
                  recommendedActionJson: Value(
                    jsonEncode(sug.recommendedAction),
                  ),
                  status: Value(sug.status),
                  createdAt: sug.createdAt,
                  updatedAt: sug.updatedAt,
                ),
              );
        }

        await db.into(db.syncMetadata).insertOnConflictUpdate(
              SyncMetadataCompanion.insert(
                key: _cursorKey(userId),
                value: result.syncedAt,
              ),
            );
      });

      return SyncRunSummary(
        ok: true,
        syncedEntities: latestByKey.length,
        syncedAt: result.syncedAt,
      );
    } on Object catch (err) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      await db.transaction(() async {
        for (final row in rows) {
          await (db.update(db.syncOutbox)
                ..where((t) => t.id.equals(row.id)))
              .write(
                SyncOutboxCompanion(
                  status: const Value('failed'),
                  attempts: Value(row.attempts + 1),
                  lastError: Value(err.toString()),
                  updatedAt: Value(nowIso),
                ),
              );
        }
      });

      return SyncRunSummary(
        ok: false,
        syncedEntities: 0,
        error: err.toString(),
      );
    }
  }

  /// Uploads queued interruption audio clips when permitted by [privacyMode].
  Future<int> processAudioQueue({
    required LocalPrivacyMode privacyMode,
    required Future<List<int>> Function(String localFilePath) readFileBytes,
  }) async {
    if (!PrivacyGuard.canUploadAudio(privacyMode)) {
      return 0;
    }

    final queued = await (db.select(db.audioUploadQueue)
          ..where((t) => t.status.isNotIn(const <String>['uploaded', 'too_large'])))
        .get();

    var uploadedCount = 0;
    for (final item in queued) {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      try {
        final bytes = await readFileBytes(item.localFilePath);
        if (bytes.isEmpty || bytes.length > maxAudioBytes) {
          await (db.update(db.audioUploadQueue)
                ..where(
                  (t) => t.interruptionLogId.equals(item.interruptionLogId),
                ))
              .write(
                AudioUploadQueueCompanion(
                  status: Value(bytes.isEmpty ? 'empty' : 'too_large'),
                  attempts: Value(item.attempts + 1),
                  lastError: Value(
                    bytes.isEmpty
                        ? 'Audio file is empty'
                        : 'Audio file exceeds 2 MiB limit',
                  ),
                  updatedAt: Value(nowIso),
                ),
              );
          continue;
        }

        final uploadRes = await transport.uploadInterruptionAudio(
          item.interruptionLogId,
          bytes,
          item.mimeType,
        );

        await db.transaction(() async {
          await (db.update(db.interruptionLogs)
                ..where((t) => t.id.equals(item.interruptionLogId)))
              .write(
                InterruptionLogsCompanion(
                  audioR2Key: Value(uploadRes.audioR2Key),
                  updatedAt: Value(nowIso),
                ),
              );
          await (db.update(db.audioUploadQueue)
                ..where(
                  (t) => t.interruptionLogId.equals(item.interruptionLogId),
                ))
              .write(
                AudioUploadQueueCompanion(
                  status: const Value('uploaded'),
                  lastError: const Value(null),
                  updatedAt: Value(nowIso),
                ),
              );
        });
        uploadedCount += 1;
      } on Object catch (err) {
        await (db.update(db.audioUploadQueue)
              ..where(
                (t) => t.interruptionLogId.equals(item.interruptionLogId),
              ))
            .write(
              AudioUploadQueueCompanion(
                status: const Value('failed'),
                attempts: Value(item.attempts + 1),
                lastError: Value(err.toString()),
                updatedAt: Value(nowIso),
              ),
            );
      }
    }

    return uploadedCount;
  }
}
