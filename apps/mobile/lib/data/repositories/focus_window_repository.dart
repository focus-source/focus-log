import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:focus_log_api/focus_log_api.dart' as api;

import 'package:focus_log/core/heuristics/local_heuristics.dart';
import 'package:focus_log/core/ids/id_generator.dart';
import 'package:focus_log/core/privacy/privacy_guard.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/sync/sync_engine.dart';

typedef CloudProposeWindowCallback =
    Future<LocalFocusWindowProposal> Function({
      required String rawTaskInput,
      required String energyLevel,
      int? availableWindowSec,
      List<LocalCalendarConflict> upcomingCalendarConflicts,
      LocalRhythmContext? rhythmContext,
    });

class FocusWindowRepository {
  FocusWindowRepository({
    required this.db,
    this.cloudProposeWindow,
  });

  final AppDatabase db;
  final CloudProposeWindowCallback? cloudProposeWindow;

  static CloudProposeWindowCallback fromApiClient(api.FocusLogApiClient client) {
    return ({
      required String rawTaskInput,
      required String energyLevel,
      int? availableWindowSec,
      List<LocalCalendarConflict> upcomingCalendarConflicts = const [],
      LocalRhythmContext? rhythmContext,
    }) async {
      final res = await client.ai.postV1AiProposeWindow(
        body: api.ProposeWindowRequest(
          rawTaskInput: rawTaskInput,
          energyLevel: api.EnergyLevel.fromJson(energyLevel),
          availableWindowSec: availableWindowSec,
          upcomingCalendarConflicts: upcomingCalendarConflicts
              .map(
                (c) => api.CalendarConflictItem(
                  title: c.title,
                  startsAt: DateTime.parse(c.startsAt).toUtc(),
                  endsAt: DateTime.parse(c.endsAt).toUtc(),
                ),
              )
              .toList(),
          rhythmContext: rhythmContext == null
              ? null
              : api.ProposeWindowRequestRhythmContext(
                  recentAvgFocusSecForLoad:
                      rhythmContext.recentAvgFocusSecForLoad,
                  recentCompletionRate: rhythmContext.recentCompletionRate,
                  typicalDrainForLoad: rhythmContext.typicalDrainForLoad == null
                      ? null
                      : api.DrainRating.fromJson(
                          rhythmContext.typicalDrainForLoad,
                        ),
                ),
        ),
      );
      return LocalFocusWindowProposal(
        sessionObjective: res.sessionObjective,
        cognitiveLoad: res.cognitiveLoad.toJson(),
        suggestedFocusSec: res.suggestedFocusSec,
        suggestedBreakSec: res.suggestedBreakSec,
        rationale: res.rationale,
        conflictWarning: res.conflictWarning,
      );
    };
  }

  /// Proposes a focus window via Cloud AI when permitted, falling back to local heuristics.
  Future<LocalFocusWindowProposal> proposeWindow({
    required LocalPrivacyMode privacyMode,
    required String rawTaskInput,
    required String energyLevel,
    int? availableWindowSec,
    List<LocalCalendarConflict> upcomingCalendarConflicts = const [],
    LocalRhythmContext? rhythmContext,
  }) async {
    if (PrivacyGuard.canCallCloudAi(privacyMode) &&
        cloudProposeWindow != null) {
      try {
        return await cloudProposeWindow!(
          rawTaskInput: rawTaskInput,
          energyLevel: energyLevel,
          availableWindowSec: availableWindowSec,
          upcomingCalendarConflicts: upcomingCalendarConflicts,
          rhythmContext: rhythmContext,
        );
      } on Object {
        // Offline or upstream failure: fall through to local heuristics.
      }
    }

    return LocalHeuristics.proposeWindowLocal(
      rawTaskInput: rawTaskInput,
      energyLevel: energyLevel,
      availableWindowSec: availableWindowSec,
      upcomingCalendarConflicts: upcomingCalendarConflicts,
      rhythmContext: rhythmContext,
    );
  }

  Future<FocusWindow> startFocusWindow({
    String? id,
    required String userId,
    required String taskTitle,
    String? reentryAnchor,
    required String cognitiveLoad,
    required String energyLevel,
    required int suggestedFocusSec,
    int suggestedBreakSec = 300,
    bool blocklistEnabled = false,
    List<String> selectedAppRuleIds = const [],
    String? aiSuggestedObjective,
    int? aiSuggestedFocusSec,
    int? aiSuggestedBreakSec,
    bool conflictWarningShown = false,
    DateTime? startedAt,
  }) async {
    final now = (startedAt ?? DateTime.now()).toUtc();
    final nowIso = now.toIso8601String();
    final windowId = id ?? IdGenerator.next('fw');
    final ruleIdsJson = jsonEncode(selectedAppRuleIds);

    await db.transaction(() async {
      await db.into(db.focusWindows).insert(
            FocusWindowsCompanion.insert(
              id: windowId,
              userId: userId,
              taskTitle: taskTitle,
              reentryAnchor: Value(reentryAnchor),
              cognitiveLoad: cognitiveLoad,
              energyLevel: energyLevel,
              suggestedFocusSec: suggestedFocusSec,
              suggestedBreakSec: Value(suggestedBreakSec),
              actualFocusSec: const Value(0),
              blocklistEnabled: Value(blocklistEnabled),
              selectedAppRuleIdsJson: Value(ruleIdsJson),
              status: const Value('in_progress'),
              startedAt: nowIso,
              aiSuggestedObjective: Value(aiSuggestedObjective),
              aiSuggestedFocusSec: Value(aiSuggestedFocusSec),
              aiSuggestedBreakSec: Value(aiSuggestedBreakSec),
              conflictWarningShown: Value(conflictWarningShown),
              updatedAt: nowIso,
            ),
          );

      await db.enqueueOutbox(
        entityType: SyncEngine.entityFocusWindow,
        entityId: windowId,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': windowId,
          'task_title': taskTitle,
          'reentry_anchor': reentryAnchor,
          'cognitive_load': cognitiveLoad,
          'energy_level': energyLevel,
          'suggested_focus_sec': suggestedFocusSec,
          'suggested_break_sec': suggestedBreakSec,
          'actual_focus_sec': 0,
          'blocklist_enabled': blocklistEnabled,
          'selected_app_rule_ids': selectedAppRuleIds,
          'status': 'in_progress',
          'drain_rating': null,
          'started_at': nowIso,
          'ended_at': null,
          'ai_suggested_objective': aiSuggestedObjective,
          'ai_suggested_focus_sec': aiSuggestedFocusSec,
          'ai_suggested_break_sec': aiSuggestedBreakSec,
          'conflict_warning_shown': conflictWarningShown,
          'updated_at': nowIso,
        },
      );
    });

    return (db.select(db.focusWindows)..where((t) => t.id.equals(windowId)))
        .getSingle();
  }

  Future<FocusWindow> finishFocusWindow({
    required String windowId,
    required String status,
    required int actualFocusSec,
    String? drainRating,
    String? reentryAnchor,
    DateTime? endedAt,
  }) async {
    final now = (endedAt ?? DateTime.now()).toUtc();
    final nowIso = now.toIso8601String();

    return db.transaction(() async {
      await (db.update(db.focusWindows)
            ..where((t) => t.id.equals(windowId)))
          .write(
            FocusWindowsCompanion(
              status: Value(status),
              actualFocusSec: Value(actualFocusSec),
              drainRating: Value(drainRating),
              reentryAnchor: reentryAnchor != null
                  ? Value(reentryAnchor)
                  : const Value.absent(),
              endedAt: Value(nowIso),
              updatedAt: Value(nowIso),
            ),
          );

      final updated = await (db.select(db.focusWindows)
            ..where((t) => t.id.equals(windowId)))
          .getSingle();

      final ruleIds =
          (jsonDecode(updated.selectedAppRuleIdsJson) as List<Object?>)
              .whereType<String>()
              .toList();

      await db.enqueueOutbox(
        entityType: SyncEngine.entityFocusWindow,
        entityId: updated.id,
        clientUpdatedAt: nowIso,
        nowIso: nowIso,
        payload: <String, Object?>{
          'id': updated.id,
          'task_title': updated.taskTitle,
          'reentry_anchor': updated.reentryAnchor,
          'cognitive_load': updated.cognitiveLoad,
          'energy_level': updated.energyLevel,
          'suggested_focus_sec': updated.suggestedFocusSec,
          'suggested_break_sec': updated.suggestedBreakSec,
          'actual_focus_sec': updated.actualFocusSec,
          'blocklist_enabled': updated.blocklistEnabled,
          'selected_app_rule_ids': ruleIds,
          'status': updated.status,
          'drain_rating': updated.drainRating,
          'started_at': updated.startedAt,
          'ended_at': updated.endedAt,
          'ai_suggested_objective': updated.aiSuggestedObjective,
          'ai_suggested_focus_sec': updated.aiSuggestedFocusSec,
          'ai_suggested_break_sec': updated.aiSuggestedBreakSec,
          'conflict_warning_shown': updated.conflictWarningShown,
          'updated_at': updated.updatedAt,
        },
      );

      return updated;
    });
  }

  Future<List<FocusWindow>> listWindowsForUser(String userId) {
    return (db.select(db.focusWindows)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }
}
