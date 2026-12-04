// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restorative_break_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestorativeBreakPlan _$RestorativeBreakPlanFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'break_sec',
      'reset_prompts',
      'anti_scroll_nudge',
      'recommend_longer_recovery',
    ],
    disallowNullValues: const [
      'break_sec',
      'reset_prompts',
      'anti_scroll_nudge',
      'recommend_longer_recovery',
    ],
  );
  return RestorativeBreakPlan(
    breakSec: RestorativeBreakPlan._read_breakSec(json['break_sec']),
    resetPrompts: (json['reset_prompts'] as List<dynamic>)
        .map((e) => ResetPrompt.fromJson(e as Map<String, dynamic>))
        .toList(),
    antiScrollNudge: json['anti_scroll_nudge'] as String,
    recommendLongerRecovery: json['recommend_longer_recovery'] as bool,
    additionalProperties:
        RestorativeBreakPlan._extras(json, 'additionalProperties') == null
        ? const {}
        : RestorativeBreakPlan._readExtras(
            RestorativeBreakPlan._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RestorativeBreakPlanToJson(
  RestorativeBreakPlan instance,
) => <String, dynamic>{
  'break_sec': ?RestorativeBreakPlan._write_breakSec(instance.breakSec),
  'reset_prompts': instance.resetPrompts.map((e) => e.toJson()).toList(),
  'anti_scroll_nudge': instance.antiScrollNudge,
  'recommend_longer_recovery': instance.recommendLongerRecovery,
};
