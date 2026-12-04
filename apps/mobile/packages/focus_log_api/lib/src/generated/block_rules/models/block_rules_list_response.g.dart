// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_rules_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockRulesListResponse _$BlockRulesListResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return BlockRulesListResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => AppBlockRule.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        BlockRulesListResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockRulesListResponse._readExtras(
            BlockRulesListResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockRulesListResponseToJson(
  BlockRulesListResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
