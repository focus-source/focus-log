// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'peak_focus_window.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PeakFocusWindow _$PeakFocusWindowFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'start_hour_utc',
      'end_hour_utc',
      'completion_rate',
      'sample_count',
    ],
    disallowNullValues: const [
      'start_hour_utc',
      'end_hour_utc',
      'completion_rate',
      'sample_count',
    ],
  );
  return PeakFocusWindow(
    startHourUtc: PeakFocusWindow._read_startHourUtc(json['start_hour_utc']),
    endHourUtc: PeakFocusWindow._read_endHourUtc(json['end_hour_utc']),
    completionRate: json['completion_rate'] as num,
    sampleCount: PeakFocusWindow._read_sampleCount(json['sample_count']),
    additionalProperties:
        PeakFocusWindow._extras(json, 'additionalProperties') == null
        ? const {}
        : PeakFocusWindow._readExtras(
            PeakFocusWindow._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PeakFocusWindowToJson(
  PeakFocusWindow instance,
) => <String, dynamic>{
  'start_hour_utc': ?PeakFocusWindow._write_startHourUtc(instance.startHourUtc),
  'end_hour_utc': ?PeakFocusWindow._write_endHourUtc(instance.endHourUtc),
  'completion_rate': instance.completionRate,
  'sample_count': ?PeakFocusWindow._write_sampleCount(instance.sampleCount),
};
