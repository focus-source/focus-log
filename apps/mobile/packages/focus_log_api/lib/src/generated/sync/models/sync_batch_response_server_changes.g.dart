// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_batch_response_server_changes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBatchResponseServerChanges _$SyncBatchResponseServerChangesFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'app_block_rules',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'break_sessions',
    ],
    disallowNullValues: const [
      'app_block_rules',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'break_sessions',
    ],
  );
  return SyncBatchResponseServerChanges(
    appBlockRules: (json['app_block_rules'] as List<dynamic>)
        .map((e) => AppBlockRule.fromJson(e as Map<String, dynamic>))
        .toList(),
    focusWindows: (json['focus_windows'] as List<dynamic>)
        .map((e) => FocusWindow.fromJson(e as Map<String, dynamic>))
        .toList(),
    interruptionLogs: (json['interruption_logs'] as List<dynamic>)
        .map((e) => InterruptionLog.fromJson(e as Map<String, dynamic>))
        .toList(),
    openLoops: (json['open_loops'] as List<dynamic>)
        .map((e) => OpenLoop.fromJson(e as Map<String, dynamic>))
        .toList(),
    breakSessions: (json['break_sessions'] as List<dynamic>)
        .map((e) => BreakSession.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        SyncBatchResponseServerChanges._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : SyncBatchResponseServerChanges._readExtras(
            SyncBatchResponseServerChanges._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$SyncBatchResponseServerChangesToJson(
  SyncBatchResponseServerChanges instance,
) => <String, dynamic>{
  'app_block_rules': instance.appBlockRules.map((e) => e.toJson()).toList(),
  'focus_windows': instance.focusWindows.map((e) => e.toJson()).toList(),
  'interruption_logs': instance.interruptionLogs
      .map((e) => e.toJson())
      .toList(),
  'open_loops': instance.openLoops.map((e) => e.toJson()).toList(),
  'break_sessions': instance.breakSessions.map((e) => e.toJson()).toList(),
};
