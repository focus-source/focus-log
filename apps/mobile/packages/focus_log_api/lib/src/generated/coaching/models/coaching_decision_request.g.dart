// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coaching_decision_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachingDecisionRequest _$CoachingDecisionRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['decision'],
    disallowNullValues: const ['decision'],
  );
  return CoachingDecisionRequest(
    decision: CoachingDecisionRequest._read_decision(json['decision']),
    additionalProperties:
        CoachingDecisionRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : CoachingDecisionRequest._readExtras(
            CoachingDecisionRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CoachingDecisionRequestToJson(
  CoachingDecisionRequest instance,
) => <String, dynamic>{
  'decision': ?CoachingDecisionRequest._write_decision(instance.decision),
};
