// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_loops_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenLoopsListResponse _$OpenLoopsListResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return OpenLoopsListResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => OpenLoop.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        OpenLoopsListResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OpenLoopsListResponse._readExtras(
            OpenLoopsListResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OpenLoopsListResponseToJson(
  OpenLoopsListResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
