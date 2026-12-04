// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_rule_patch_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockRulePatchRequest _$BlockRulePatchRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'label',
      'platform',
      'platform_app_tokens',
      'mode',
      'keep_active_on_break',
      'shield_attempts_count',
      'active',
    ],
  );
  return BlockRulePatchRequest(
    label: json['label'] as String?,
    platform: BlockRulePatchRequest._read_platform(json['platform']),
    platformAppTokens: (json['platform_app_tokens'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    mode: BlockRulePatchRequest._read_mode(json['mode']),
    startsAt: BlockRulePatchRequest._read_startsAt(json['starts_at']),
    endsAt: BlockRulePatchRequest._read_endsAt(json['ends_at']),
    keepActiveOnBreak: json['keep_active_on_break'] as bool?,
    shieldAttemptsCount: BlockRulePatchRequest._read_shieldAttemptsCount(
      json['shield_attempts_count'],
    ),
    active: json['active'] as bool?,
    additionalProperties:
        BlockRulePatchRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockRulePatchRequest._readExtras(
            BlockRulePatchRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockRulePatchRequestToJson(
  BlockRulePatchRequest instance,
) => <String, dynamic>{
  'label': ?instance.label,
  'platform': ?BlockRulePatchRequest._write_platform(instance.platform),
  'platform_app_tokens': ?instance.platformAppTokens,
  'mode': ?BlockRulePatchRequest._write_mode(instance.mode),
  'starts_at': ?BlockRulePatchRequest._write_startsAt(instance.startsAt),
  'ends_at': ?BlockRulePatchRequest._write_endsAt(instance.endsAt),
  'keep_active_on_break': ?instance.keepActiveOnBreak,
  'shield_attempts_count': ?BlockRulePatchRequest._write_shieldAttemptsCount(
    instance.shieldAttemptsCount,
  ),
  'active': ?instance.active,
};
