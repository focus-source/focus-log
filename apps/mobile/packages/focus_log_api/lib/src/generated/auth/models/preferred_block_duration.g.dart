// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferred_block_duration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PreferredBlockDuration _$PreferredBlockDurationFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['focus_sec', 'break_sec'],
    disallowNullValues: const ['focus_sec', 'break_sec'],
  );
  return PreferredBlockDuration(
    focusSec: PreferredBlockDuration._read_focusSec(json['focus_sec']),
    breakSec: PreferredBlockDuration._read_breakSec(json['break_sec']),
    additionalProperties:
        PreferredBlockDuration._extras(json, 'additionalProperties') == null
        ? const {}
        : PreferredBlockDuration._readExtras(
            PreferredBlockDuration._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PreferredBlockDurationToJson(
  PreferredBlockDuration instance,
) => <String, dynamic>{
  'focus_sec': ?PreferredBlockDuration._write_focusSec(instance.focusSec),
  'break_sec': ?PreferredBlockDuration._write_breakSec(instance.breakSec),
};
