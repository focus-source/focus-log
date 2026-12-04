// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'propose_window_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProposeWindowRequest _$ProposeWindowRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['raw_task_input', 'energy_level'],
    disallowNullValues: const [
      'raw_task_input',
      'energy_level',
      'upcoming_calendar_conflicts',
      'rhythm_context',
    ],
  );
  return ProposeWindowRequest(
    rawTaskInput: json['raw_task_input'] as String,
    energyLevel: ProposeWindowRequest._read_energyLevel(json['energy_level']),
    availableWindowSec: ProposeWindowRequest._read_availableWindowSec(
      json['available_window_sec'],
    ),
    upcomingCalendarConflicts:
        (json['upcoming_calendar_conflicts'] as List<dynamic>?)
            ?.map(
              (e) => CalendarConflictItem.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
    rhythmContext: json['rhythm_context'] == null
        ? null
        : ProposeWindowRequestRhythmContext.fromJson(
            json['rhythm_context'] as Map<String, dynamic>,
          ),
    additionalProperties:
        ProposeWindowRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProposeWindowRequest._readExtras(
            ProposeWindowRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProposeWindowRequestToJson(
  ProposeWindowRequest instance,
) => <String, dynamic>{
  'raw_task_input': instance.rawTaskInput,
  'energy_level': ?ProposeWindowRequest._write_energyLevel(
    instance.energyLevel,
  ),
  'available_window_sec': ?ProposeWindowRequest._write_availableWindowSec(
    instance.availableWindowSec,
  ),
  'upcoming_calendar_conflicts': ?instance.upcomingCalendarConflicts
      ?.map((e) => e.toJson())
      .toList(),
  'rhythm_context': ?instance.rhythmContext?.toJson(),
};
