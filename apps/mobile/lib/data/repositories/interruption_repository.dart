import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/ids/id_generator.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

class RecordedInterruptionResult {
  const RecordedInterruptionResult({
    required this.interruptionLog,
    required this.createdOpenLoops,
    required this.reentryBrief,
  });

  final InterruptionLog interruptionLog;
  final List<OpenLoop> createdOpenLoops;
  final String reentryBrief;
}

class InterruptionRepository {
  InterruptionRepository({required this.db});

  final AppDatabase db;

  /// Records an interruption offline, derives immediate Re-Entry Brief & open loops
  /// via [LocalHeuristics], and enqueues sync + optional audio upload.
  Future<RecordedInterruptionResult> recordInterruption({
    String? id,
    required String userId,
    required String focusWindowId,
    required String taskTitle,
    String? sessionObjective,
    String? transcript,
    String? manualCategory,
    required int durationSec,
    required int remainingFocusSec,
    bool resumedSession = false,
    String? localAudioPath,
    String audioMimeType = 'audio/mp4',
    int audioBytes = 0,
    DateTime? createdAt,
  }) async {
    final now = (createdAt ?? DateTime.now()).toUtc();
    final nowIso = now.toIso8601String();
    final intrId = id ?? IdGenerator.next('int');

    final hasTranscript = transcript != null && transcript.trim().isNotEmpty;
    final parsed = hasTranscript
        ? LocalHeuristics.parseInterruptionLocal(
            transcript: transcript,
            taskTitle: taskTitle,
            sessionObjective: sessionObjective,
            remainingFocusSec: remainingFocusSec,
            interruptionElapsedSec: durationSec,
          )
        : LocalInterruptionParse(
            aiCategory: manualCategory ?? 'other',
            aiSummary: 'Interruption recorded',
            aiExtractedTodos: const [],
            aiReentryBrief:
                'Resume "${sessionObjective ?? taskTitle}" when ready.',
          );

    final todosJson = jsonEncode(
      parsed.aiExtractedTodos.map((t) => t.toJson()).toList(),
    );
    final resolvedCategory = manualCategory ?? parsed.aiCategory;
    final createdLoops = <OpenLoop>[];

    await db.transaction(() async {
      await db.into(db.interruptionLogs).insert(
            InterruptionLogsCompanion.insert(
              id: intrId,
              focusWindowId: focusWindowId,
              userId: userId,
              transcript: Value(transcript),
              category: Value(resolvedCategory),
              durationSec: Value(durationSec),
              resumedSession: Value(resumedSession),
              createdAt: nowIso,
              aiCategory: Value(parsed.aiCategory),
              aiSummary: Value(parsed.aiSummary),
              aiExtractedTodosJson: Value(todosJson),
              aiReentryBrief: Value(parsed.aiReentryBrief),
              updatedAt: nowIso,
            ),
          );

      await db.enqueueOutbox(
        entityType: SyncEngine.entityInterruptionLog,
        entityId: intrId,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': intrId,
          'focus_window_id': focusWindowId,
          'transcript': transcript,
          'category': resolvedCategory,
          'duration_sec': durationSec,
          'resumed_session': resumedSession,
          'created_at': nowIso,
          'ai_category': parsed.aiCategory,
          'ai_summary': parsed.aiSummary,
          'ai_extracted_todos': parsed.aiExtractedTodos
              .map((t) => t.toJson())
              .toList(),
          'ai_reentry_brief': parsed.aiReentryBrief,
          'updated_at': nowIso,
        },
      );

      for (final todo in parsed.aiExtractedTodos) {
        final loopId = IdGenerator.next('loop');
        await db.into(db.openLoops).insert(
              OpenLoopsCompanion.insert(
                id: loopId,
                userId: userId,
                interruptionLogId: intrId,
                focusWindowId: focusWindowId,
                title: todo.title,
                dueHint: Value(todo.dueHint),
                status: const Value('open'),
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );

        await db.enqueueOutbox(
          entityType: SyncEngine.entityOpenLoop,
          entityId: loopId,
          clientUpdatedAt: nowIso,
          nowIso: nowIso,
          payload: <String, Object?>{
            'id': loopId,
            'interruption_log_id': intrId,
            'focus_window_id': focusWindowId,
            'title': todo.title,
            'due_hint': todo.dueHint,
            'status': 'open',
            'scheduled_window_id': null,
            'created_at': nowIso,
            'updated_at': nowIso,
          },
        );

        final loopRow = await (db.select(db.openLoops)
              ..where((t) => t.id.equals(loopId)))
            .getSingle();
        createdLoops.add(loopRow);
      }

      if (localAudioPath != null && localAudioPath.isNotEmpty) {
        await db.into(db.audioUploadQueue).insertOnConflictUpdate(
              AudioUploadQueueCompanion.insert(
                interruptionLogId: intrId,
                localFilePath: localAudioPath,
                mimeType: audioMimeType,
                bytes: audioBytes,
                createdAt: nowIso,
                updatedAt: nowIso,
              ),
            );
      }
    });

    final logRow = await (db.select(db.interruptionLogs)
          ..where((t) => t.id.equals(intrId)))
        .getSingle();

    return RecordedInterruptionResult(
      interruptionLog: logRow,
      createdOpenLoops: createdLoops,
      reentryBrief: parsed.aiReentryBrief,
    );
  }

  Future<List<InterruptionLog>> listForWindow(String focusWindowId) {
    return (db.select(db.interruptionLogs)
          ..where(
            (t) =>
                t.focusWindowId.equals(focusWindowId) & t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }
}
