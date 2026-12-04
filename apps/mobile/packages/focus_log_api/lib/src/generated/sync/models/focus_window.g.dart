// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_window.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FocusWindow _$FocusWindowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'task_title',
      'cognitive_load',
      'energy_level',
      'suggested_focus_sec',
      'started_at',
      'updated_at',
    ],
    disallowNullValues: const [
      'id',
      'user_id',
      'task_title',
      'cognitive_load',
      'energy_level',
      'suggested_focus_sec',
      'suggested_break_sec',
      'actual_focus_sec',
      'blocklist_enabled',
      'selected_app_rule_ids',
      'status',
      'started_at',
      'conflict_warning_shown',
      'updated_at',
    ],
  );
  return FocusWindow(
    id: json['id'] as String,
    userId: json['user_id'] as String?,
    taskTitle: json['task_title'] as String,
    reentryAnchor: FocusWindow._presentValue(json, 'reentry_anchor') == null
        ? null
        : FocusWindow._read_reentryAnchor(
            FocusWindow._presentValue(json, 'reentry_anchor') as Object,
          ),
    cognitiveLoad: FocusWindow._read_cognitiveLoad(json['cognitive_load']),
    energyLevel: FocusWindow._read_energyLevel(json['energy_level']),
    suggestedFocusSec: FocusWindow._read_suggestedFocusSec(
      json['suggested_focus_sec'],
    ),
    suggestedBreakSec:
        FocusWindow._presentValue(json, 'suggested_break_sec') == null
        ? 300
        : FocusWindow._read_suggestedBreakSec(
            FocusWindow._presentValue(json, 'suggested_break_sec') as Object,
          ),
    actualFocusSec: FocusWindow._presentValue(json, 'actual_focus_sec') == null
        ? 0
        : FocusWindow._read_actualFocusSec(
            FocusWindow._presentValue(json, 'actual_focus_sec') as Object,
          ),
    blocklistEnabled:
        FocusWindow._presentValue(json, 'blocklist_enabled') == null
        ? false
        : FocusWindow._read_blocklistEnabled(
            FocusWindow._presentValue(json, 'blocklist_enabled') as Object,
          ),
    selectedAppRuleIds:
        FocusWindow._presentValue(json, 'selected_app_rule_ids') == null
        ? const []
        : FocusWindow._read_selectedAppRuleIds(
            FocusWindow._presentValue(json, 'selected_app_rule_ids') as Object,
          ),
    status: FocusWindow._presentValue(json, 'status') == null
        ? FocusWindowStatus.inProgress
        : FocusWindow._read_status(
            FocusWindow._presentValue(json, 'status') as Object,
          ),
    drainRating: FocusWindow._presentValue(json, 'drain_rating') == null
        ? null
        : FocusWindow._read_drainRating(
            FocusWindow._presentValue(json, 'drain_rating') as Object,
          ),
    startedAt: FocusWindow._read_startedAt(json['started_at']),
    endedAt: FocusWindow._presentValue(json, 'ended_at') == null
        ? null
        : FocusWindow._read_endedAt(
            FocusWindow._presentValue(json, 'ended_at') as Object,
          ),
    aiSuggestedObjective:
        FocusWindow._presentValue(json, 'ai_suggested_objective') == null
        ? null
        : FocusWindow._read_aiSuggestedObjective(
            FocusWindow._presentValue(json, 'ai_suggested_objective') as Object,
          ),
    aiSuggestedFocusSec:
        FocusWindow._presentValue(json, 'ai_suggested_focus_sec') == null
        ? null
        : FocusWindow._read_aiSuggestedFocusSec(
            FocusWindow._presentValue(json, 'ai_suggested_focus_sec') as Object,
          ),
    aiSuggestedBreakSec:
        FocusWindow._presentValue(json, 'ai_suggested_break_sec') == null
        ? null
        : FocusWindow._read_aiSuggestedBreakSec(
            FocusWindow._presentValue(json, 'ai_suggested_break_sec') as Object,
          ),
    conflictWarningShown:
        FocusWindow._presentValue(json, 'conflict_warning_shown') == null
        ? false
        : FocusWindow._read_conflictWarningShown(
            FocusWindow._presentValue(json, 'conflict_warning_shown') as Object,
          ),
    syncedAt: FocusWindow._read_syncedAt(json['synced_at']),
    updatedAt: FocusWindow._read_updatedAt(json['updated_at']),
    deletedAt: FocusWindow._presentValue(json, 'deleted_at') == null
        ? null
        : FocusWindow._read_deletedAt(
            FocusWindow._presentValue(json, 'deleted_at') as Object,
          ),
    additionalProperties:
        FocusWindow._extras(json, 'additionalProperties') == null
        ? const {}
        : FocusWindow._readExtras(
            FocusWindow._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FocusWindowToJson(
  FocusWindow instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': ?instance.userId,
  'task_title': instance.taskTitle,
  'reentry_anchor': FocusWindow._write_reentryAnchor(instance.reentryAnchor),
  'cognitive_load': ?FocusWindow._write_cognitiveLoad(instance.cognitiveLoad),
  'energy_level': ?FocusWindow._write_energyLevel(instance.energyLevel),
  'suggested_focus_sec': ?FocusWindow._write_suggestedFocusSec(
    instance.suggestedFocusSec,
  ),
  'suggested_break_sec': ?FocusWindow._write_suggestedBreakSec(
    instance.suggestedBreakSec,
  ),
  'actual_focus_sec': ?FocusWindow._write_actualFocusSec(
    instance.actualFocusSec,
  ),
  'blocklist_enabled': ?FocusWindow._write_blocklistEnabled(
    instance.blocklistEnabled,
  ),
  'selected_app_rule_ids': ?FocusWindow._write_selectedAppRuleIds(
    instance.selectedAppRuleIds,
  ),
  'status': ?FocusWindow._write_status(instance.status),
  'drain_rating': FocusWindow._write_drainRating(instance.drainRating),
  'started_at': ?FocusWindow._write_startedAt(instance.startedAt),
  'ended_at': FocusWindow._write_endedAt(instance.endedAt),
  'ai_suggested_objective': FocusWindow._write_aiSuggestedObjective(
    instance.aiSuggestedObjective,
  ),
  'ai_suggested_focus_sec': FocusWindow._write_aiSuggestedFocusSec(
    instance.aiSuggestedFocusSec,
  ),
  'ai_suggested_break_sec': FocusWindow._write_aiSuggestedBreakSec(
    instance.aiSuggestedBreakSec,
  ),
  'conflict_warning_shown': ?FocusWindow._write_conflictWarningShown(
    instance.conflictWarningShown,
  ),
  'synced_at': ?FocusWindow._write_syncedAt(instance.syncedAt),
  'updated_at': ?FocusWindow._write_updatedAt(instance.updatedAt),
  'deleted_at': FocusWindow._write_deletedAt(instance.deletedAt),
};
