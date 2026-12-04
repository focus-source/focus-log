// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_block_rule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppBlockRule _$AppBlockRuleFromJson(Map<String, dynamic> json) {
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
  return AppBlockRule(
    id: json['id'] as String,
    userId: json['user_id'] as String?,
    label: json['label'] as String,
    platform: AppBlockRule._read_platform(json['platform']),
    platformAppTokens: (json['platform_app_tokens'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    mode: AppBlockRule._read_mode(json['mode']),
    startsAt: AppBlockRule._presentValue(json, 'starts_at') == null
        ? null
        : AppBlockRule._read_startsAt(
            AppBlockRule._presentValue(json, 'starts_at') as Object,
          ),
    endsAt: AppBlockRule._presentValue(json, 'ends_at') == null
        ? null
        : AppBlockRule._read_endsAt(
            AppBlockRule._presentValue(json, 'ends_at') as Object,
          ),
    keepActiveOnBreak:
        AppBlockRule._presentValue(json, 'keep_active_on_break') == null
        ? false
        : AppBlockRule._read_keepActiveOnBreak(
            AppBlockRule._presentValue(json, 'keep_active_on_break') as Object,
          ),
    shieldAttemptsCount:
        AppBlockRule._presentValue(json, 'shield_attempts_count') == null
        ? 0
        : AppBlockRule._read_shieldAttemptsCount(
            AppBlockRule._presentValue(json, 'shield_attempts_count') as Object,
          ),
    active: AppBlockRule._presentValue(json, 'active') == null
        ? true
        : AppBlockRule._read_active(
            AppBlockRule._presentValue(json, 'active') as Object,
          ),
    createdAt: AppBlockRule._read_createdAt(json['created_at']),
    updatedAt: AppBlockRule._read_updatedAt(json['updated_at']),
    deletedAt: AppBlockRule._presentValue(json, 'deleted_at') == null
        ? null
        : AppBlockRule._read_deletedAt(
            AppBlockRule._presentValue(json, 'deleted_at') as Object,
          ),
    additionalProperties:
        AppBlockRule._extras(json, 'additionalProperties') == null
        ? const {}
        : AppBlockRule._readExtras(
            AppBlockRule._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AppBlockRuleToJson(AppBlockRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': ?instance.userId,
      'label': instance.label,
      'platform': ?AppBlockRule._write_platform(instance.platform),
      'platform_app_tokens': instance.platformAppTokens,
      'mode': ?AppBlockRule._write_mode(instance.mode),
      'starts_at': AppBlockRule._write_startsAt(instance.startsAt),
      'ends_at': AppBlockRule._write_endsAt(instance.endsAt),
      'keep_active_on_break': ?AppBlockRule._write_keepActiveOnBreak(
        instance.keepActiveOnBreak,
      ),
      'shield_attempts_count': ?AppBlockRule._write_shieldAttemptsCount(
        instance.shieldAttemptsCount,
      ),
      'active': ?AppBlockRule._write_active(instance.active),
      'created_at': ?AppBlockRule._write_createdAt(instance.createdAt),
      'updated_at': ?AppBlockRule._write_updatedAt(instance.updatedAt),
      'deleted_at': AppBlockRule._write_deletedAt(instance.deletedAt),
    };
