// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'break_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BreakSession _$BreakSessionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'focus_window_id',
      'suggested_sec',
      'started_at',
      'updated_at',
    ],
    disallowNullValues: const [
      'id',
      'focus_window_id',
      'user_id',
      'suggested_sec',
      'actual_sec',
      'completed',
      'started_at',
      'updated_at',
    ],
  );
  return BreakSession(
    id: json['id'] as String,
    focusWindowId: json['focus_window_id'] as String,
    userId: json['user_id'] as String?,
    suggestedSec: BreakSession._read_suggestedSec(json['suggested_sec']),
    actualSec: BreakSession._presentValue(json, 'actual_sec') == null
        ? 0
        : BreakSession._read_actualSec(
            BreakSession._presentValue(json, 'actual_sec') as Object,
          ),
    promptSelected: BreakSession._presentValue(json, 'prompt_selected') == null
        ? null
        : BreakSession._read_promptSelected(
            BreakSession._presentValue(json, 'prompt_selected') as Object,
          ),
    completed: BreakSession._presentValue(json, 'completed') == null
        ? false
        : BreakSession._read_completed(
            BreakSession._presentValue(json, 'completed') as Object,
          ),
    startedAt: BreakSession._read_startedAt(json['started_at']),
    endedAt: BreakSession._presentValue(json, 'ended_at') == null
        ? null
        : BreakSession._read_endedAt(
            BreakSession._presentValue(json, 'ended_at') as Object,
          ),
    syncedAt: BreakSession._read_syncedAt(json['synced_at']),
    updatedAt: BreakSession._read_updatedAt(json['updated_at']),
    deletedAt: BreakSession._presentValue(json, 'deleted_at') == null
        ? null
        : BreakSession._read_deletedAt(
            BreakSession._presentValue(json, 'deleted_at') as Object,
          ),
    additionalProperties:
        BreakSession._extras(json, 'additionalProperties') == null
        ? const {}
        : BreakSession._readExtras(
            BreakSession._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BreakSessionToJson(BreakSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'focus_window_id': instance.focusWindowId,
      'user_id': ?instance.userId,
      'suggested_sec': ?BreakSession._write_suggestedSec(instance.suggestedSec),
      'actual_sec': ?BreakSession._write_actualSec(instance.actualSec),
      'prompt_selected': BreakSession._write_promptSelected(
        instance.promptSelected,
      ),
      'completed': ?BreakSession._write_completed(instance.completed),
      'started_at': ?BreakSession._write_startedAt(instance.startedAt),
      'ended_at': BreakSession._write_endedAt(instance.endedAt),
      'synced_at': ?BreakSession._write_syncedAt(instance.syncedAt),
      'updated_at': ?BreakSession._write_updatedAt(instance.updatedAt),
      'deleted_at': BreakSession._write_deletedAt(instance.deletedAt),
    };
