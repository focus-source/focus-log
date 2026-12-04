// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shield_comparison.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShieldComparison _$ShieldComparisonFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'shielded_windows',
      'shielded_completion_rate',
      'unshielded_windows',
      'unshielded_completion_rate',
    ],
    disallowNullValues: const [
      'shielded_windows',
      'shielded_completion_rate',
      'unshielded_windows',
      'unshielded_completion_rate',
    ],
  );
  return ShieldComparison(
    shieldedWindows: ShieldComparison._read_shieldedWindows(
      json['shielded_windows'],
    ),
    shieldedCompletionRate: json['shielded_completion_rate'] as num,
    unshieldedWindows: ShieldComparison._read_unshieldedWindows(
      json['unshielded_windows'],
    ),
    unshieldedCompletionRate: json['unshielded_completion_rate'] as num,
    additionalProperties:
        ShieldComparison._extras(json, 'additionalProperties') == null
        ? const {}
        : ShieldComparison._readExtras(
            ShieldComparison._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ShieldComparisonToJson(ShieldComparison instance) =>
    <String, dynamic>{
      'shielded_windows': ?ShieldComparison._write_shieldedWindows(
        instance.shieldedWindows,
      ),
      'shielded_completion_rate': instance.shieldedCompletionRate,
      'unshielded_windows': ?ShieldComparison._write_unshieldedWindows(
        instance.unshieldedWindows,
      ),
      'unshielded_completion_rate': instance.unshieldedCompletionRate,
    };
