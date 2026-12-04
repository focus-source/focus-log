// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'break_plan_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BreakPlanRequest _$BreakPlanRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'cognitive_load',
      'actual_focus_sec',
      'interruption_count',
      'proposed_break_sec',
    ],
    disallowNullValues: const [
      'cognitive_load',
      'actual_focus_sec',
      'interruption_count',
      'time_of_day_local',
      'proposed_break_sec',
      'keep_blocklist_active_on_break',
    ],
  );
  return BreakPlanRequest(
    cognitiveLoad: BreakPlanRequest._read_cognitiveLoad(json['cognitive_load']),
    actualFocusSec: BreakPlanRequest._read_actualFocusSec(
      json['actual_focus_sec'],
    ),
    drainRating: BreakPlanRequest._presentValue(json, 'drain_rating') == null
        ? null
        : BreakPlanRequest._read_drainRating(
            BreakPlanRequest._presentValue(json, 'drain_rating') as Object,
          ),
    interruptionCount: BreakPlanRequest._read_interruptionCount(
      json['interruption_count'],
    ),
    timeOfDayLocal: json['time_of_day_local'] as String?,
    proposedBreakSec: BreakPlanRequest._read_proposedBreakSec(
      json['proposed_break_sec'],
    ),
    keepBlocklistActiveOnBreak:
        BreakPlanRequest._presentValue(
              json,
              'keep_blocklist_active_on_break',
            ) ==
            null
        ? false
        : BreakPlanRequest._read_keepBlocklistActiveOnBreak(
            BreakPlanRequest._presentValue(
                  json,
                  'keep_blocklist_active_on_break',
                )
                as Object,
          ),
    additionalProperties:
        BreakPlanRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : BreakPlanRequest._readExtras(
            BreakPlanRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BreakPlanRequestToJson(BreakPlanRequest instance) =>
    <String, dynamic>{
      'cognitive_load': ?BreakPlanRequest._write_cognitiveLoad(
        instance.cognitiveLoad,
      ),
      'actual_focus_sec': ?BreakPlanRequest._write_actualFocusSec(
        instance.actualFocusSec,
      ),
      'drain_rating': BreakPlanRequest._write_drainRating(instance.drainRating),
      'interruption_count': ?BreakPlanRequest._write_interruptionCount(
        instance.interruptionCount,
      ),
      'time_of_day_local': ?instance.timeOfDayLocal,
      'proposed_break_sec': ?BreakPlanRequest._write_proposedBreakSec(
        instance.proposedBreakSec,
      ),
      'keep_blocklist_active_on_break':
          ?BreakPlanRequest._write_keepBlocklistActiveOnBreak(
            instance.keepBlocklistActiveOnBreak,
          ),
    };
