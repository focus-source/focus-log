// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interruption_log.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InterruptionLog _$InterruptionLogFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'focus_window_id', 'created_at', 'updated_at'],
    disallowNullValues: const [
      'id',
      'focus_window_id',
      'user_id',
      'duration_sec',
      'resumed_session',
      'created_at',
      'ai_extracted_todos',
      'updated_at',
    ],
  );
  return InterruptionLog(
    id: json['id'] as String,
    focusWindowId: json['focus_window_id'] as String,
    userId: json['user_id'] as String?,
    audioR2Key: InterruptionLog._presentValue(json, 'audio_r2_key') == null
        ? null
        : InterruptionLog._read_audioR2Key(
            InterruptionLog._presentValue(json, 'audio_r2_key') as Object,
          ),
    transcript: InterruptionLog._presentValue(json, 'transcript') == null
        ? null
        : InterruptionLog._read_transcript(
            InterruptionLog._presentValue(json, 'transcript') as Object,
          ),
    category: InterruptionLog._presentValue(json, 'category') == null
        ? null
        : InterruptionLog._read_category(
            InterruptionLog._presentValue(json, 'category') as Object,
          ),
    durationSec: InterruptionLog._presentValue(json, 'duration_sec') == null
        ? 0
        : InterruptionLog._read_durationSec(
            InterruptionLog._presentValue(json, 'duration_sec') as Object,
          ),
    resumedSession:
        InterruptionLog._presentValue(json, 'resumed_session') == null
        ? false
        : InterruptionLog._read_resumedSession(
            InterruptionLog._presentValue(json, 'resumed_session') as Object,
          ),
    createdAt: InterruptionLog._read_createdAt(json['created_at']),
    aiCategory: InterruptionLog._presentValue(json, 'ai_category') == null
        ? null
        : InterruptionLog._read_aiCategory(
            InterruptionLog._presentValue(json, 'ai_category') as Object,
          ),
    aiSummary: InterruptionLog._presentValue(json, 'ai_summary') == null
        ? null
        : InterruptionLog._read_aiSummary(
            InterruptionLog._presentValue(json, 'ai_summary') as Object,
          ),
    aiExtractedTodos:
        InterruptionLog._presentValue(json, 'ai_extracted_todos') == null
        ? const []
        : InterruptionLog._read_aiExtractedTodos(
            InterruptionLog._presentValue(json, 'ai_extracted_todos') as Object,
          ),
    aiReentryBrief:
        InterruptionLog._presentValue(json, 'ai_reentry_brief') == null
        ? null
        : InterruptionLog._read_aiReentryBrief(
            InterruptionLog._presentValue(json, 'ai_reentry_brief') as Object,
          ),
    syncedAt: InterruptionLog._read_syncedAt(json['synced_at']),
    updatedAt: InterruptionLog._read_updatedAt(json['updated_at']),
    deletedAt: InterruptionLog._presentValue(json, 'deleted_at') == null
        ? null
        : InterruptionLog._read_deletedAt(
            InterruptionLog._presentValue(json, 'deleted_at') as Object,
          ),
    additionalProperties:
        InterruptionLog._extras(json, 'additionalProperties') == null
        ? const {}
        : InterruptionLog._readExtras(
            InterruptionLog._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InterruptionLogToJson(InterruptionLog instance) =>
    <String, dynamic>{
      'id': instance.id,
      'focus_window_id': instance.focusWindowId,
      'user_id': ?instance.userId,
      'audio_r2_key': InterruptionLog._write_audioR2Key(instance.audioR2Key),
      'transcript': InterruptionLog._write_transcript(instance.transcript),
      'category': InterruptionLog._write_category(instance.category),
      'duration_sec': ?InterruptionLog._write_durationSec(instance.durationSec),
      'resumed_session': ?InterruptionLog._write_resumedSession(
        instance.resumedSession,
      ),
      'created_at': ?InterruptionLog._write_createdAt(instance.createdAt),
      'ai_category': InterruptionLog._write_aiCategory(instance.aiCategory),
      'ai_summary': InterruptionLog._write_aiSummary(instance.aiSummary),
      'ai_extracted_todos': ?InterruptionLog._write_aiExtractedTodos(
        instance.aiExtractedTodos,
      ),
      'ai_reentry_brief': InterruptionLog._write_aiReentryBrief(
        instance.aiReentryBrief,
      ),
      'synced_at': ?InterruptionLog._write_syncedAt(instance.syncedAt),
      'updated_at': ?InterruptionLog._write_updatedAt(instance.updatedAt),
      'deleted_at': InterruptionLog._write_deletedAt(instance.deletedAt),
    };
