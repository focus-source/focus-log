// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'propose_window_request_rhythm_context.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProposeWindowRequestRhythmContext _$ProposeWindowRequestRhythmContextFromJson(
  Map<String, dynamic> json,
) => ProposeWindowRequestRhythmContext(
  recentAvgFocusSecForLoad:
      ProposeWindowRequestRhythmContext._read_recentAvgFocusSecForLoad(
        json['recent_avg_focus_sec_for_load'],
      ),
  recentCompletionRate: json['recent_completion_rate'] as num?,
  typicalDrainForLoad:
      ProposeWindowRequestRhythmContext._presentValue(
            json,
            'typical_drain_for_load',
          ) ==
          null
      ? null
      : ProposeWindowRequestRhythmContext._read_typicalDrainForLoad(
          ProposeWindowRequestRhythmContext._presentValue(
                json,
                'typical_drain_for_load',
              )
              as Object,
        ),
  additionalProperties:
      ProposeWindowRequestRhythmContext._extras(json, 'additionalProperties') ==
          null
      ? const {}
      : ProposeWindowRequestRhythmContext._readExtras(
          ProposeWindowRequestRhythmContext._extras(
            json,
            'additionalProperties',
          ),
        ),
);

Map<String, dynamic> _$ProposeWindowRequestRhythmContextToJson(
  ProposeWindowRequestRhythmContext instance,
) => <String, dynamic>{
  'recent_avg_focus_sec_for_load':
      ?ProposeWindowRequestRhythmContext._write_recentAvgFocusSecForLoad(
        instance.recentAvgFocusSecForLoad,
      ),
  'recent_completion_rate': ?instance.recentCompletionRate,
  'typical_drain_for_load':
      ProposeWindowRequestRhythmContext._write_typicalDrainForLoad(
        instance.typicalDrainForLoad,
      ),
};
