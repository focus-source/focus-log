// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_conflict_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarConflictItem _$CalendarConflictItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'starts_at', 'ends_at'],
    disallowNullValues: const ['title', 'starts_at', 'ends_at'],
  );
  return CalendarConflictItem(
    title: json['title'] as String,
    startsAt: CalendarConflictItem._read_startsAt(json['starts_at']),
    endsAt: CalendarConflictItem._read_endsAt(json['ends_at']),
    additionalProperties:
        CalendarConflictItem._extras(json, 'additionalProperties') == null
        ? const {}
        : CalendarConflictItem._readExtras(
            CalendarConflictItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CalendarConflictItemToJson(
  CalendarConflictItem instance,
) => <String, dynamic>{
  'title': instance.title,
  'starts_at': ?CalendarConflictItem._write_startsAt(instance.startsAt),
  'ends_at': ?CalendarConflictItem._write_endsAt(instance.endsAt),
};
