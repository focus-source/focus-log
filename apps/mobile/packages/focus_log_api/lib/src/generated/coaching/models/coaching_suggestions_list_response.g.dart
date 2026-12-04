// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coaching_suggestions_list_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachingSuggestionsListResponse _$CoachingSuggestionsListResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return CoachingSuggestionsListResponse(
    items: (json['items'] as List<dynamic>)
        .map((e) => CoachingSuggestion.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        CoachingSuggestionsListResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : CoachingSuggestionsListResponse._readExtras(
            CoachingSuggestionsListResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$CoachingSuggestionsListResponseToJson(
  CoachingSuggestionsListResponse instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
