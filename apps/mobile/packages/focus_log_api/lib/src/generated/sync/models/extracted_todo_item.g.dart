// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extracted_todo_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExtractedTodoItem _$ExtractedTodoItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'due_hint'],
    disallowNullValues: const ['title'],
  );
  return ExtractedTodoItem(
    title: json['title'] as String,
    dueHint: json['due_hint'] as String?,
    additionalProperties:
        ExtractedTodoItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExtractedTodoItem._readExtras(
            ExtractedTodoItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExtractedTodoItemToJson(ExtractedTodoItem instance) =>
    <String, dynamic>{'title': instance.title, 'due_hint': instance.dueHint};
