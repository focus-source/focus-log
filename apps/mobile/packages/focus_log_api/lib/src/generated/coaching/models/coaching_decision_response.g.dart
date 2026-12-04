// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coaching_decision_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachingDecisionResponse _$CoachingDecisionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['suggestion', 'applied_rule'],
    disallowNullValues: const ['suggestion', 'applied_rule'],
  );
  return CoachingDecisionResponse(
    suggestion: CoachingSuggestion.fromJson(
      json['suggestion'] as Map<String, dynamic>,
    ),
    appliedRule: CoachingDecisionResponseAppliedRule.fromJson(
      json['applied_rule'] as Map<String, dynamic>,
    ),
    additionalProperties:
        CoachingDecisionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CoachingDecisionResponse._readExtras(
            CoachingDecisionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CoachingDecisionResponseToJson(
  CoachingDecisionResponse instance,
) => <String, dynamic>{
  'suggestion': instance.suggestion.toJson(),
  'applied_rule': instance.appliedRule.toJson(),
};
