// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_v1_block_rules_by_id_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteV1BlockRulesByIdResponse200 _$DeleteV1BlockRulesByIdResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['deleted', 'id'],
    disallowNullValues: const ['deleted', 'id'],
  );
  return DeleteV1BlockRulesByIdResponse200(
    deleted: DeleteV1BlockRulesByIdResponse200._read_deleted(json['deleted']),
    id: json['id'] as String,
    additionalProperties:
        DeleteV1BlockRulesByIdResponse200._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : DeleteV1BlockRulesByIdResponse200._readExtras(
            DeleteV1BlockRulesByIdResponse200._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$DeleteV1BlockRulesByIdResponse200ToJson(
  DeleteV1BlockRulesByIdResponse200 instance,
) => <String, dynamic>{
  'deleted': ?DeleteV1BlockRulesByIdResponse200._write_deleted(
    instance.deleted,
  ),
  'id': instance.id,
};
