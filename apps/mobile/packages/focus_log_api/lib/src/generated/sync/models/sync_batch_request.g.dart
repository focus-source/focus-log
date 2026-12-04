// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_batch_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBatchRequest _$SyncBatchRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'app_block_rules',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'break_sessions',
    ],
  );
  return SyncBatchRequest(
    lastSyncedAt: SyncBatchRequest._read_lastSyncedAt(json['last_synced_at']),
    appBlockRules:
        SyncBatchRequest._presentValue(json, 'app_block_rules') == null
        ? const []
        : SyncBatchRequest._read_appBlockRules(
            SyncBatchRequest._presentValue(json, 'app_block_rules') as Object,
          ),
    focusWindows: SyncBatchRequest._presentValue(json, 'focus_windows') == null
        ? const []
        : SyncBatchRequest._read_focusWindows(
            SyncBatchRequest._presentValue(json, 'focus_windows') as Object,
          ),
    interruptionLogs:
        SyncBatchRequest._presentValue(json, 'interruption_logs') == null
        ? const []
        : SyncBatchRequest._read_interruptionLogs(
            SyncBatchRequest._presentValue(json, 'interruption_logs') as Object,
          ),
    openLoops: SyncBatchRequest._presentValue(json, 'open_loops') == null
        ? const []
        : SyncBatchRequest._read_openLoops(
            SyncBatchRequest._presentValue(json, 'open_loops') as Object,
          ),
    breakSessions:
        SyncBatchRequest._presentValue(json, 'break_sessions') == null
        ? const []
        : SyncBatchRequest._read_breakSessions(
            SyncBatchRequest._presentValue(json, 'break_sessions') as Object,
          ),
    additionalProperties:
        SyncBatchRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : SyncBatchRequest._readExtras(
            SyncBatchRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SyncBatchRequestToJson(
  SyncBatchRequest instance,
) => <String, dynamic>{
  'last_synced_at': ?SyncBatchRequest._write_lastSyncedAt(
    instance.lastSyncedAt,
  ),
  'app_block_rules': ?SyncBatchRequest._write_appBlockRules(
    instance.appBlockRules,
  ),
  'focus_windows': ?SyncBatchRequest._write_focusWindows(instance.focusWindows),
  'interruption_logs': ?SyncBatchRequest._write_interruptionLogs(
    instance.interruptionLogs,
  ),
  'open_loops': ?SyncBatchRequest._write_openLoops(instance.openLoops),
  'break_sessions': ?SyncBatchRequest._write_breakSessions(
    instance.breakSessions,
  ),
};
