// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_rule_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockRuleCreateRequest _$BlockRuleCreateRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['label', 'platform', 'mode'],
    disallowNullValues: const [
      'id',
      'label',
      'platform',
      'platform_app_tokens',
      'mode',
      'keep_active_on_break',
      'active',
    ],
  );
  return BlockRuleCreateRequest(
    id: json['id'] as String?,
    label: json['label'] as String,
    platform: BlockRuleCreateRequest._read_platform(json['platform']),
    platformAppTokens:
        BlockRuleCreateRequest._presentValue(json, 'platform_app_tokens') ==
            null
        ? const []
        : BlockRuleCreateRequest._read_platformAppTokens(
            BlockRuleCreateRequest._presentValue(json, 'platform_app_tokens')
                as Object,
          ),
    mode: BlockRuleCreateRequest._read_mode(json['mode']),
    startsAt: BlockRuleCreateRequest._read_startsAt(json['starts_at']),
    endsAt: BlockRuleCreateRequest._read_endsAt(json['ends_at']),
    keepActiveOnBreak:
        BlockRuleCreateRequest._presentValue(json, 'keep_active_on_break') ==
            null
        ? false
        : BlockRuleCreateRequest._read_keepActiveOnBreak(
            BlockRuleCreateRequest._presentValue(json, 'keep_active_on_break')
                as Object,
          ),
    active: BlockRuleCreateRequest._presentValue(json, 'active') == null
        ? true
        : BlockRuleCreateRequest._read_active(
            BlockRuleCreateRequest._presentValue(json, 'active') as Object,
          ),
    additionalProperties:
        BlockRuleCreateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockRuleCreateRequest._readExtras(
            BlockRuleCreateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockRuleCreateRequestToJson(
  BlockRuleCreateRequest instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'label': instance.label,
  'platform': ?BlockRuleCreateRequest._write_platform(instance.platform),
  'platform_app_tokens': ?BlockRuleCreateRequest._write_platformAppTokens(
    instance.platformAppTokens,
  ),
  'mode': ?BlockRuleCreateRequest._write_mode(instance.mode),
  'starts_at': ?BlockRuleCreateRequest._write_startsAt(instance.startsAt),
  'ends_at': ?BlockRuleCreateRequest._write_endsAt(instance.endsAt),
  'keep_active_on_break': ?BlockRuleCreateRequest._write_keepActiveOnBreak(
    instance.keepActiveOnBreak,
  ),
  'active': ?BlockRuleCreateRequest._write_active(instance.active),
};
