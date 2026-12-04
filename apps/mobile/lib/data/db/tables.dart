import 'package:drift/drift.dart';

class UserRhythmProfiles extends Table {
  @override
  String get tableName => 'user_rhythm_profiles';

  TextColumn get userId => text()();
  TextColumn get peakFocusWindowsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get highInterruptionHoursJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get preferredBlockByLoadJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get defaultBlocklistId => text().nullable()();
  TextColumn get privacyMode =>
      text().withDefault(const Constant('on_device_preferred'))();
  IntColumn get audioRetentionDays =>
      integer().withDefault(const Constant(7))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{userId};
}

class AppBlockRules extends Table {
  @override
  String get tableName => 'app_block_rules';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get label => text()();
  TextColumn get platform => text()();
  TextColumn get platformAppTokensJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get mode => text()();
  TextColumn get startsAt => text().nullable()();
  TextColumn get endsAt => text().nullable()();
  BoolColumn get keepActiveOnBreak =>
      boolean().withDefault(const Constant(false))();
  IntColumn get shieldAttemptsCount =>
      integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class FocusWindows extends Table {
  @override
  String get tableName => 'focus_windows';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get taskTitle => text()();
  TextColumn get reentryAnchor => text().nullable()();
  TextColumn get cognitiveLoad => text()();
  TextColumn get energyLevel => text()();
  IntColumn get suggestedFocusSec => integer()();
  IntColumn get suggestedBreakSec =>
      integer().withDefault(const Constant(300))();
  IntColumn get actualFocusSec => integer().withDefault(const Constant(0))();
  BoolColumn get blocklistEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get selectedAppRuleIdsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get status =>
      text().withDefault(const Constant('in_progress'))();
  TextColumn get drainRating => text().nullable()();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text().nullable()();
  TextColumn get aiSuggestedObjective => text().nullable()();
  IntColumn get aiSuggestedFocusSec => integer().nullable()();
  IntColumn get aiSuggestedBreakSec => integer().nullable()();
  BoolColumn get conflictWarningShown =>
      boolean().withDefault(const Constant(false))();
  TextColumn get syncedAt => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class InterruptionLogs extends Table {
  @override
  String get tableName => 'interruption_logs';

  TextColumn get id => text()();
  TextColumn get focusWindowId => text().references(
    FocusWindows,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get userId => text()();
  TextColumn get audioR2Key => text().nullable()();
  TextColumn get transcript => text().nullable()();
  TextColumn get category => text().nullable()();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  BoolColumn get resumedSession =>
      boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  TextColumn get aiCategory => text().nullable()();
  TextColumn get aiSummary => text().nullable()();
  TextColumn get aiExtractedTodosJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get aiReentryBrief => text().nullable()();
  TextColumn get syncedAt => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class OpenLoops extends Table {
  @override
  String get tableName => 'open_loops';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get interruptionLogId => text().references(
    InterruptionLogs,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get focusWindowId => text().references(
    FocusWindows,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text()();
  TextColumn get dueHint => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get scheduledWindowId => text().nullable().references(
    FocusWindows,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class BreakSessions extends Table {
  @override
  String get tableName => 'break_sessions';

  TextColumn get id => text()();
  TextColumn get focusWindowId => text().references(
    FocusWindows,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get userId => text()();
  IntColumn get suggestedSec => integer()();
  IntColumn get actualSec => integer().withDefault(const Constant(0))();
  TextColumn get promptSelected => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get startedAt => text()();
  TextColumn get endedAt => text().nullable()();
  TextColumn get syncedAt => text().nullable()();
  TextColumn get updatedAt => text()();
  TextColumn get deletedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class CoachingSuggestions extends Table {
  @override
  String get tableName => 'coaching_suggestions';

  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get periodStart => text()();
  TextColumn get periodEnd => text()();
  TextColumn get suggestionType => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get rationaleMetricsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get recommendedActionJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get status => text().withDefault(const Constant('proposed'))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class DailyFocusRollups extends Table {
  @override
  String get tableName => 'daily_focus_rollups';

  TextColumn get userId => text()();
  TextColumn get dateUtc => text()();
  IntColumn get plannedFocusSec => integer().withDefault(const Constant(0))();
  IntColumn get actualFocusSec => integer().withDefault(const Constant(0))();
  IntColumn get netFocusSec => integer().withDefault(const Constant(0))();
  IntColumn get windowsStarted => integer().withDefault(const Constant(0))();
  IntColumn get windowsCompleted => integer().withDefault(const Constant(0))();
  IntColumn get windowsEndedEarly => integer().withDefault(const Constant(0))();
  IntColumn get interruptionsCount =>
      integer().withDefault(const Constant(0))();
  IntColumn get interruptionsTotalSec =>
      integer().withDefault(const Constant(0))();
  IntColumn get interruptionsResumed =>
      integer().withDefault(const Constant(0))();
  IntColumn get breaksSuggested => integer().withDefault(const Constant(0))();
  IntColumn get breaksCompleted => integer().withDefault(const Constant(0))();
  IntColumn get shieldAttemptsCount =>
      integer().withDefault(const Constant(0))();
  TextColumn get hourlyInterruptionsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get categoryCountsJson =>
      text().withDefault(const Constant('{}'))();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{userId, dateUtc};
}

class SyncOutbox extends Table {
  @override
  String get tableName => 'sync_outbox';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get payloadJson => text()();
  TextColumn get clientUpdatedAt => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

class AudioUploadQueue extends Table {
  @override
  String get tableName => 'audio_upload_queue';

  TextColumn get interruptionLogId => text()();
  TextColumn get localFilePath => text()();
  TextColumn get mimeType => text()();
  IntColumn get bytes => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{interruptionLogId};
}

class SyncMetadata extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
