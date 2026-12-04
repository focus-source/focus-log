// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_batch_response_accepted_ids.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBatchResponseAcceptedIds _$SyncBatchResponseAcceptedIdsFromJson(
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
  return SyncBatchResponseAcceptedIds(
    appBlockRules: (json['app_block_rules'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    focusWindows: (json['focus_windows'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    interruptionLogs: (json['interruption_logs'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    openLoops: (json['open_loops'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    breakSessions: (json['break_sessions'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        SyncBatchResponseAcceptedIds._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : SyncBatchResponseAcceptedIds._readExtras(
            SyncBatchResponseAcceptedIds._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SyncBatchResponseAcceptedIdsToJson(
  SyncBatchResponseAcceptedIds instance,
) => <String, dynamic>{
  'app_block_rules': instance.appBlockRules,
  'focus_windows': instance.focusWindows,
  'interruption_logs': instance.interruptionLogs,
  'open_loops': instance.openLoops,
  'break_sessions': instance.breakSessions,
};
