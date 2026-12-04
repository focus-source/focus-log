import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:focus_log/core/ids/id_generator.dart';
import 'package:focus_log/data/db/app_database.dart';
import 'package:focus_log/data/repositories/block_rule_repository.dart';

class LocalReportSummary {
  const LocalReportSummary({
    required this.rangeDays,
    required this.plannedFocusMinutes,
    required this.actualFocusMinutes,
    required this.windowsStarted,
    required this.windowsCompleted,
    required this.windowsEndedEarly,
    required this.interruptionsCount,
    required this.topInterruptionCategory,
    required this.shieldedWindows,
    required this.shieldedCompleted,
    required this.unshieldedWindows,
    required this.unshieldedCompleted,
    required this.breaksCompleted,
  });

  final int rangeDays;
  final int plannedFocusMinutes;
  final int actualFocusMinutes;
  final int windowsStarted;
  final int windowsCompleted;
  final int windowsEndedEarly;
  final int interruptionsCount;
  final String? topInterruptionCategory;
  final int shieldedWindows;
  final int shieldedCompleted;
  final int unshieldedWindows;
  final int unshieldedCompleted;
  final int breaksCompleted;

  double get completionRate =>
      windowsStarted == 0 ? 0.0 : windowsCompleted / windowsStarted;

  double get shieldedCompletionRate =>
      shieldedWindows == 0 ? 0.0 : shieldedCompleted / shieldedWindows;

  double get unshieldedCompletionRate =>
      unshieldedWindows == 0 ? 0.0 : unshieldedCompleted / unshieldedWindows;
}

class CoachingRepository {
  CoachingRepository({
    required this.db,
    required this.blockRuleRepository,
  });

  final AppDatabase db;
  final BlockRuleRepository blockRuleRepository;

  Future<List<CoachingSuggestion>> listSuggestions(String userId) {
    return (db.select(db.coachingSuggestions)
          ..where((t) => t.userId.equals(userId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<CoachingSuggestion> seedSuggestion({
    String? id,
    required String userId,
    required String periodStart,
    required String periodEnd,
    required String suggestionType,
    required String title,
    required String description,
    required Map<String, Object?> rationaleMetrics,
    required Map<String, Object?> recommendedAction,
    String status = 'proposed',
  }) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final sugId = id ?? IdGenerator.next('sug');
    await db.into(db.coachingSuggestions).insertOnConflictUpdate(
          CoachingSuggestionsCompanion.insert(
            id: sugId,
            userId: userId,
            periodStart: periodStart,
            periodEnd: periodEnd,
            suggestionType: suggestionType,
            title: title,
            description: description,
            rationaleMetricsJson: Value(jsonEncode(rationaleMetrics)),
            recommendedActionJson: Value(jsonEncode(recommendedAction)),
            status: Value(status),
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
        );
    return (db.select(db.coachingSuggestions)
          ..where((t) => t.id.equals(sugId)))
        .getSingle();
  }

  /// Applies a suggestion reversibly (e.g. creating a scheduled block rule for
  /// `app_block_interval`) and marks its status as `applied` (QA-17).
  Future<CoachingSuggestion> applySuggestion(
    CoachingSuggestion suggestion,
  ) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();

    if (suggestion.suggestionType == 'app_block_interval') {
      final decoded = jsonDecode(suggestion.recommendedActionJson);
      final action = decoded is Map<String, Object?>
          ? decoded
          : const <String, Object?>{};
      final label = action['label'] is String && (action['label'] as String).isNotEmpty
          ? action['label'] as String
          : suggestion.title;
      final platform = action['platform'] is String
          ? action['platform'] as String
          : 'all';
      final tokens = action['platform_app_tokens'] is List<Object?>
          ? (action['platform_app_tokens'] as List<Object?>)
              .whereType<String>()
              .toList()
          : const <String>[];
      final startsAt =
          action['starts_at'] is String ? action['starts_at'] as String : null;
      final endsAt =
          action['ends_at'] is String ? action['ends_at'] as String : null;
      final keepActiveOnBreak = action['keep_active_on_break'] == true;

      await blockRuleRepository.upsertRule(
        userId: suggestion.userId,
        label: label,
        platform: platform,
        platformAppTokens: tokens,
        mode: 'scheduled_interval',
        startsAt: startsAt,
        endsAt: endsAt,
        keepActiveOnBreak: keepActiveOnBreak,
      );
    }

    await (db.update(db.coachingSuggestions)
          ..where((t) => t.id.equals(suggestion.id)))
        .write(
          CoachingSuggestionsCompanion(
            status: const Value('applied'),
            updatedAt: Value(nowIso),
          ),
        );

    return (db.select(db.coachingSuggestions)
          ..where((t) => t.id.equals(suggestion.id)))
        .getSingle();
  }

  Future<CoachingSuggestion> dismissSuggestion(String suggestionId) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    await (db.update(db.coachingSuggestions)
          ..where((t) => t.id.equals(suggestionId)))
        .write(
          CoachingSuggestionsCompanion(
            status: const Value('dismissed'),
            updatedAt: Value(nowIso),
          ),
        );
    return (db.select(db.coachingSuggestions)
          ..where((t) => t.id.equals(suggestionId)))
        .getSingle();
  }

  Future<LocalReportSummary> computeLocalSummary(
    String userId, {
    required int days,
    DateTime? now,
  }) async {
    final ref = (now ?? DateTime.now()).toUtc();
    final cutoffIso = ref.subtract(Duration(days: days)).toIso8601String();

    final windows = await (db.select(db.focusWindows)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.startedAt.isBiggerOrEqualValue(cutoffIso),
          ))
        .get();

    final interruptions = await (db.select(db.interruptionLogs)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.createdAt.isBiggerOrEqualValue(cutoffIso),
          ))
        .get();

    final breaks = await (db.select(db.breakSessions)
          ..where(
            (t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.startedAt.isBiggerOrEqualValue(cutoffIso),
          ))
        .get();

    var plannedSec = 0;
    var actualSec = 0;
    var completedCount = 0;
    var endedEarlyCount = 0;
    var shieldedCount = 0;
    var shieldedCompleted = 0;
    var unshieldedCount = 0;
    var unshieldedCompleted = 0;

    for (final w in windows) {
      plannedSec += w.suggestedFocusSec;
      actualSec += w.actualFocusSec;
      final completed = w.status == 'completed';
      if (completed) {
        completedCount += 1;
      } else if (w.status == 'ended_early') {
        endedEarlyCount += 1;
      }
      if (w.blocklistEnabled) {
        shieldedCount += 1;
        if (completed) {
          shieldedCompleted += 1;
        }
      } else {
        unshieldedCount += 1;
        if (completed) {
          unshieldedCompleted += 1;
        }
      }
    }

    final catCounts = <String, int>{};
    for (final intr in interruptions) {
      final cat = intr.aiCategory ?? intr.category ?? 'other';
      catCounts[cat] = (catCounts[cat] ?? 0) + 1;
    }

    String? topCategory;
    var topCount = 0;
    for (final entry in catCounts.entries) {
      if (entry.value > topCount) {
        topCount = entry.value;
        topCategory = entry.key;
      }
    }

    final completedBreaks = breaks.where((b) => b.completed).length;

    return LocalReportSummary(
      rangeDays: days,
      plannedFocusMinutes: (plannedSec / 60).round(),
      actualFocusMinutes: (actualSec / 60).round(),
      windowsStarted: windows.length,
      windowsCompleted: completedCount,
      windowsEndedEarly: endedEarlyCount,
      interruptionsCount: interruptions.length,
      topInterruptionCategory: topCategory,
      shieldedWindows: shieldedCount,
      shieldedCompleted: shieldedCompleted,
      unshieldedWindows: unshieldedCount,
      unshieldedCompleted: unshieldedCompleted,
      breaksCompleted: completedBreaks,
    );
  }

  Future<String> exportReportJson(String userId) async {
    final windows = await (db.select(db.focusWindows)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final interruptions = await (db.select(db.interruptionLogs)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final openLoops = await (db.select(db.openLoops)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();

    return const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'focus_windows_count': windows.length,
      'interruptions_count': interruptions.length,
      'open_loops_count': openLoops.length,
      'focus_windows': windows
          .map(
            (w) => <String, Object?>{
              'id': w.id,
              'task_title': w.taskTitle,
              'cognitive_load': w.cognitiveLoad,
              'status': w.status,
              'suggested_focus_sec': w.suggestedFocusSec,
              'actual_focus_sec': w.actualFocusSec,
              'started_at': w.startedAt,
            },
          )
          .toList(),
    });
  }

  String _escapeCsv(String? value) {
    if (value == null) {
      return '';
    }
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<String> exportReportCsv(String userId) async {
    final windows = await (db.select(db.focusWindows)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final buffer = StringBuffer()
      ..writeln('record_type,id,started_at,title,cognitive_load,status,planned_sec,actual_sec');
    for (final w in windows) {
      buffer.writeln(
        <String>[
          'focus_window',
          _escapeCsv(w.id),
          _escapeCsv(w.startedAt),
          _escapeCsv(w.taskTitle),
          _escapeCsv(w.cognitiveLoad),
          _escapeCsv(w.status),
          w.suggestedFocusSec.toString(),
          w.actualFocusSec.toString(),
        ].join(','),
      );
    }
    return buffer.toString();
  }
}
