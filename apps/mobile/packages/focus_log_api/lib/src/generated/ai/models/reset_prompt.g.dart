// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reset_prompt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResetPrompt _$ResetPromptFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['label', 'duration_sec', 'type'],
    disallowNullValues: const ['label', 'duration_sec', 'type'],
  );
  return ResetPrompt(
    label: json['label'] as String,
    durationSec: ResetPrompt._read_durationSec(json['duration_sec']),
    type: ResetPrompt._read_type(json['type']),
    additionalProperties:
        ResetPrompt._extras(json, 'additionalProperties') == null
        ? const {}
        : ResetPrompt._readExtras(
            ResetPrompt._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ResetPromptToJson(ResetPrompt instance) =>
    <String, dynamic>{
      'label': instance.label,
      'duration_sec': ?ResetPrompt._write_durationSec(instance.durationSec),
      'type': ?ResetPrompt._write_type(instance.type),
    };
