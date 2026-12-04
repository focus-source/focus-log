// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_loop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenLoop _$OpenLoopFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'interruption_log_id',
      'focus_window_id',
      'title',
      'created_at',
      'updated_at',
    ],
    disallowNullValues: const [
      'id',
      'user_id',
      'interruption_log_id',
      'focus_window_id',
      'title',
      'status',
      'created_at',
      'updated_at',
    ],
  );
  return OpenLoop(
    id: json['id'] as String,
    userId: json['user_id'] as String?,
    interruptionLogId: json['interruption_log_id'] as String,
    focusWindowId: json['focus_window_id'] as String,
    title: json['title'] as String,
    dueHint: OpenLoop._presentValue(json, 'due_hint') == null
        ? null
        : OpenLoop._read_dueHint(
            OpenLoop._presentValue(json, 'due_hint') as Object,
          ),
    status: OpenLoop._presentValue(json, 'status') == null
        ? OpenLoopStatus.open
        : OpenLoop._read_status(
            OpenLoop._presentValue(json, 'status') as Object,
          ),
    scheduledWindowId:
        OpenLoop._presentValue(json, 'scheduled_window_id') == null
        ? null
        : OpenLoop._read_scheduledWindowId(
            OpenLoop._presentValue(json, 'scheduled_window_id') as Object,
          ),
    createdAt: OpenLoop._read_createdAt(json['created_at']),
    updatedAt: OpenLoop._read_updatedAt(json['updated_at']),
    deletedAt: OpenLoop._presentValue(json, 'deleted_at') == null
        ? null
        : OpenLoop._read_deletedAt(
            OpenLoop._presentValue(json, 'deleted_at') as Object,
          ),
    additionalProperties: OpenLoop._extras(json, 'additionalProperties') == null
        ? const {}
        : OpenLoop._readExtras(OpenLoop._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$OpenLoopToJson(OpenLoop instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': ?instance.userId,
  'interruption_log_id': instance.interruptionLogId,
  'focus_window_id': instance.focusWindowId,
  'title': instance.title,
  'due_hint': OpenLoop._write_dueHint(instance.dueHint),
  'status': ?OpenLoop._write_status(instance.status),
  'scheduled_window_id': OpenLoop._write_scheduledWindowId(
    instance.scheduledWindowId,
  ),
  'created_at': ?OpenLoop._write_createdAt(instance.createdAt),
  'updated_at': ?OpenLoop._write_updatedAt(instance.updatedAt),
  'deleted_at': OpenLoop._write_deletedAt(instance.deletedAt),
};
