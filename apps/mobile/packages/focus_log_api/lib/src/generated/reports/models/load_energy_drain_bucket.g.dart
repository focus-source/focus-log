// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'load_energy_drain_bucket.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoadEnergyDrainBucket _$LoadEnergyDrainBucketFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'cognitive_load',
      'energy_level',
      'windows_count',
      'completed_count',
      'completion_rate',
      'avg_focus_sec',
      'drain_counts',
    ],
    disallowNullValues: const [
      'cognitive_load',
      'energy_level',
      'windows_count',
      'completed_count',
      'completion_rate',
      'avg_focus_sec',
      'drain_counts',
    ],
  );
  return LoadEnergyDrainBucket(
    cognitiveLoad: json['cognitive_load'] as String,
    energyLevel: json['energy_level'] as String,
    windowsCount: LoadEnergyDrainBucket._read_windowsCount(
      json['windows_count'],
    ),
    completedCount: LoadEnergyDrainBucket._read_completedCount(
      json['completed_count'],
    ),
    completionRate: json['completion_rate'] as num,
    avgFocusSec: json['avg_focus_sec'] as num,
    drainCounts: LoadEnergyDrainBucket._read_drainCounts(json['drain_counts']),
    additionalProperties:
        LoadEnergyDrainBucket._extras(json, 'additionalProperties') == null
        ? const {}
        : LoadEnergyDrainBucket._readExtras(
            LoadEnergyDrainBucket._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LoadEnergyDrainBucketToJson(
  LoadEnergyDrainBucket instance,
) => <String, dynamic>{
  'cognitive_load': instance.cognitiveLoad,
  'energy_level': instance.energyLevel,
  'windows_count': ?LoadEnergyDrainBucket._write_windowsCount(
    instance.windowsCount,
  ),
  'completed_count': ?LoadEnergyDrainBucket._write_completedCount(
    instance.completedCount,
  ),
  'completion_rate': instance.completionRate,
  'avg_focus_sec': instance.avgFocusSec,
  'drain_counts': ?LoadEnergyDrainBucket._write_drainCounts(
    instance.drainCounts,
  ),
};
