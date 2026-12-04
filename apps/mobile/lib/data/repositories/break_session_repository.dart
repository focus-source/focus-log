import 'package:drift/drift.dart';
import 'package:focus_log_api/focus_log_api.dart' as api;

import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/ids/id_generator.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

typedef CloudBreakPlanCallback =
    Future<LocalRestorativeBreakPlan> Function({
      required String cognitiveLoad,
      required int actualFocusSec,
      String? drainRating,
      required int interruptionCount,
      required int proposedBreakSec,
      required bool keepBlocklistActiveOnBreak,
      String? timeOfDayLocal,
    });

class BreakSessionRepository {
  BreakSessionRepository({
    required this.db,
    this.cloudBreakPlan,
  });

  final AppDatabase db;
  final CloudBreakPlanCallback? cloudBreakPlan;

  static CloudBreakPlanCallback fromApiClient(api.FocusLogApiClient client) {
    return ({
      required String cognitiveLoad,
      required int actualFocusSec,
      String? drainRating,
      required int interruptionCount,
      required int proposedBreakSec,
      required bool keepBlocklistActiveOnBreak,
      String? timeOfDayLocal,
    }) async {
      final res = await client.ai.postV1AiBreakPlan(
        body: api.BreakPlanRequest(
          cognitiveLoad: api.CognitiveLoad.fromJson(cognitiveLoad),
          actualFocusSec: actualFocusSec,
          drainRating: drainRating == null
              ? null
              : api.DrainRating.fromJson(drainRating),
          interruptionCount: interruptionCount,
          timeOfDayLocal: timeOfDayLocal,
          proposedBreakSec: proposedBreakSec,
          keepBlocklistActiveOnBreak: keepBlocklistActiveOnBreak,
        ),
      );
      return LocalRestorativeBreakPlan(
        breakSec: res.breakSec,
        resetPrompts: res.resetPrompts
            .map(
              (p) => LocalResetPrompt(
                label: p.label,
                durationSec: p.durationSec,
                type: p.type.toJson(),
              ),
            )
            .toList(),
        antiScrollNudge: res.antiScrollNudge,
        recommendLongerRecovery: res.recommendLongerRecovery,
      );
    };
  }

  /// Fetches a restorative break plan via Cloud AI when permitted, falling back locally.
  Future<LocalRestorativeBreakPlan> getBreakPlan({
    required LocalPrivacyMode privacyMode,
    required String cognitiveLoad,
    required int actualFocusSec,
    String? drainRating,
    required int interruptionCount,
    required int proposedBreakSec,
    required bool keepBlocklistActiveOnBreak,
    String? timeOfDayLocal,
  }) async {
    if (PrivacyGuard.canCallCloudAi(privacyMode) && cloudBreakPlan != null) {
      try {
        return await cloudBreakPlan!(
          cognitiveLoad: cognitiveLoad,
          actualFocusSec: actualFocusSec,
          drainRating: drainRating,
          interruptionCount: interruptionCount,
          proposedBreakSec: proposedBreakSec,
          keepBlocklistActiveOnBreak: keepBlocklistActiveOnBreak,
          timeOfDayLocal: timeOfDayLocal,
        );
      } on Object {
        // Offline or upstream failure: fall through to local heuristics.
      }
    }

    return LocalHeuristics.buildBreakPlanLocal(
      cognitiveLoad: cognitiveLoad,
      actualFocusSec: actualFocusSec,
      drainRating: drainRating,
      interruptionCount: interruptionCount,
      proposedBreakSec: proposedBreakSec,
      keepBlocklistActiveOnBreak: keepBlocklistActiveOnBreak,
    );
  }

  Future<BreakSession> startBreakSession({
    String? id,
    required String userId,
    required String focusWindowId,
    required int suggestedSec,
    String? promptSelected,
    DateTime? startedAt,
  }) async {
    final nowIso = (startedAt ?? DateTime.now()).toUtc().toIso8601String();
    final breakId = id ?? IdGenerator.next('brk');

    await db.transaction(() async {
      await db.into(db.breakSessions).insert(
            BreakSessionsCompanion.insert(
              id: breakId,
              focusWindowId: focusWindowId,
              userId: userId,
              suggestedSec: suggestedSec,
              actualSec: const Value(0),
              promptSelected: Value(promptSelected),
              completed: const Value(false),
              startedAt: nowIso,
              updatedAt: nowIso,
            ),
          );

      await db.enqueueOutbox(
        entityType: SyncEngine.entityBreakSession,
        entityId: breakId,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': breakId,
          'focus_window_id': focusWindowId,
          'suggested_sec': suggestedSec,
          'actual_sec': 0,
          'prompt_selected': promptSelected,
          'completed': false,
          'started_at': nowIso,
          'ended_at': null,
          'updated_at': nowIso,
        },
      );
    });

    return (db.select(db.breakSessions)..where((t) => t.id.equals(breakId)))
        .getSingle();
  }

  Future<BreakSession> completeBreakSession({
    required String breakId,
    required int actualSec,
    required bool completed,
    String? promptSelected,
    DateTime? endedAt,
  }) async {
    final nowIso = (endedAt ?? DateTime.now()).toUtc().toIso8601String();

    return db.transaction(() async {
      await (db.update(db.breakSessions)..where((t) => t.id.equals(breakId)))
          .write(
            BreakSessionsCompanion(
              actualSec: Value(actualSec),
              completed: Value(completed),
              promptSelected: promptSelected != null
                  ? Value(promptSelected)
                  : const Value.absent(),
              endedAt: Value(nowIso),
              updatedAt: Value(nowIso),
            ),
          );

      final updated = await (db.select(db.breakSessions)
            ..where((t) => t.id.equals(breakId)))
          .getSingle();

      await db.enqueueOutbox(
        entityType: SyncEngine.entityBreakSession,
        entityId: updated.id,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': updated.id,
          'focus_window_id': updated.focusWindowId,
          'suggested_sec': updated.suggestedSec,
          'actual_sec': updated.actualSec,
          'prompt_selected': updated.promptSelected,
          'completed': updated.completed,
          'started_at': updated.startedAt,
          'ended_at': updated.endedAt,
          'updated_at': updated.updatedAt,
        },
      );

      return updated;
    });
  }
}
