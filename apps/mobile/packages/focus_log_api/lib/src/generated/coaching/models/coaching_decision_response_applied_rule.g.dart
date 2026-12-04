// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coaching_decision_response_applied_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachingDecisionResponseAppliedRule
_$CoachingDecisionResponseAppliedRuleFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'label',
      'platform',
      'platform_app_tokens',
      'mode',
      'created_at',
      'updated_at',
    ],
    disallowNullValues: const [
      'id',
      'user_id',
      'label',
      'platform',
      'platform_app_tokens',
      'mode',
      'keep_active_on_break',
      'shield_attempts_count',
      'active',
      'created_at',
      'updated_at',
    ],
  );
  return CoachingDecisionResponseAppliedRule(
    id: json['id'] as String,
    userId: json['user_id'] as String?,
    label: json['label'] as String,
    platform: CoachingDecisionResponseAppliedRule._read_platform(
      json['platform'],
    ),
    platformAppTokens: (json['platform_app_tokens'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    mode: CoachingDecisionResponseAppliedRule._read_mode(json['mode']),
    startsAt:
        CoachingDecisionResponseAppliedRule._presentValue(json, 'starts_at') ==
            null
        ? null
        : CoachingDecisionResponseAppliedRule._read_startsAt(
            CoachingDecisionResponseAppliedRule._presentValue(json, 'starts_at')
                as Object,
          ),
    endsAt:
        CoachingDecisionResponseAppliedRule._presentValue(json, 'ends_at') ==
            null
        ? null
        : CoachingDecisionResponseAppliedRule._read_endsAt(
            CoachingDecisionResponseAppliedRule._presentValue(json, 'ends_at')
                as Object,
          ),
    keepActiveOnBreak:
        CoachingDecisionResponseAppliedRule._presentValue(
              json,
              'keep_active_on_break',
            ) ==
            null
        ? false
        : CoachingDecisionResponseAppliedRule._read_keepActiveOnBreak(
            CoachingDecisionResponseAppliedRule._presentValue(
                  json,
                  'keep_active_on_break',
                )
                as Object,
          ),
    shieldAttemptsCount:
        CoachingDecisionResponseAppliedRule._presentValue(
              json,
              'shield_attempts_count',
            ) ==
            null
        ? 0
        : CoachingDecisionResponseAppliedRule._read_shieldAttemptsCount(
            CoachingDecisionResponseAppliedRule._presentValue(
                  json,
                  'shield_attempts_count',
                )
                as Object,
          ),
    active:
        CoachingDecisionResponseAppliedRule._presentValue(json, 'active') ==
            null
        ? true
        : CoachingDecisionResponseAppliedRule._read_active(
            CoachingDecisionResponseAppliedRule._presentValue(json, 'active')
                as Object,
          ),
    createdAt: CoachingDecisionResponseAppliedRule._read_createdAt(
      json['created_at'],
    ),
    updatedAt: CoachingDecisionResponseAppliedRule._read_updatedAt(
      json['updated_at'],
    ),
    deletedAt:
        CoachingDecisionResponseAppliedRule._presentValue(json, 'deleted_at') ==
            null
        ? null
        : CoachingDecisionResponseAppliedRule._read_deletedAt(
            CoachingDecisionResponseAppliedRule._presentValue(
                  json,
                  'deleted_at',
                )
                as Object,
          ),
    additionalProperties:
        CoachingDecisionResponseAppliedRule._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : CoachingDecisionResponseAppliedRule._readExtras(
            CoachingDecisionResponseAppliedRule._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CoachingDecisionResponseAppliedRuleToJson(
  CoachingDecisionResponseAppliedRule instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': ?instance.userId,
  'label': instance.label,
  'platform': ?CoachingDecisionResponseAppliedRule._write_platform(
    instance.platform,
  ),
  'platform_app_tokens': instance.platformAppTokens,
  'mode': ?CoachingDecisionResponseAppliedRule._write_mode(instance.mode),
  'starts_at': CoachingDecisionResponseAppliedRule._write_startsAt(
    instance.startsAt,
  ),
  'ends_at': CoachingDecisionResponseAppliedRule._write_endsAt(instance.endsAt),
  'keep_active_on_break':
      ?CoachingDecisionResponseAppliedRule._write_keepActiveOnBreak(
        instance.keepActiveOnBreak,
      ),
  'shield_attempts_count':
      ?CoachingDecisionResponseAppliedRule._write_shieldAttemptsCount(
        instance.shieldAttemptsCount,
      ),
  'active': ?CoachingDecisionResponseAppliedRule._write_active(instance.active),
  'created_at': ?CoachingDecisionResponseAppliedRule._write_createdAt(
    instance.createdAt,
  ),
  'updated_at': ?CoachingDecisionResponseAppliedRule._write_updatedAt(
    instance.updatedAt,
  ),
  'deleted_at': CoachingDecisionResponseAppliedRule._write_deletedAt(
    instance.deletedAt,
  ),
};
