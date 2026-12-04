// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_rhythm_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserRhythmProfile _$UserRhythmProfileFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'user_id',
      'peak_focus_windows',
      'high_interruption_hours',
      'preferred_block_by_load',
      'default_blocklist_id',
      'privacy_mode',
      'audio_retention_days',
      'updated_at',
    ],
    disallowNullValues: const [
      'user_id',
      'peak_focus_windows',
      'high_interruption_hours',
      'preferred_block_by_load',
      'privacy_mode',
      'audio_retention_days',
      'updated_at',
    ],
  );
  return UserRhythmProfile(
    userId: json['user_id'] as String,
    peakFocusWindows: (json['peak_focus_windows'] as List<dynamic>)
        .map((e) => PeakFocusWindow.fromJson(e as Map<String, dynamic>))
        .toList(),
    highInterruptionHours: UserRhythmProfile._read_highInterruptionHours(
      json['high_interruption_hours'],
    ),
    preferredBlockByLoad:
        (json['preferred_block_by_load'] as Map<String, dynamic>).map(
          (k, e) => MapEntry(
            k,
            PreferredBlockDuration.fromJson(e as Map<String, dynamic>),
          ),
        ),
    defaultBlocklistId: json['default_blocklist_id'] as String?,
    privacyMode: UserRhythmProfile._read_privacyMode(json['privacy_mode']),
    audioRetentionDays: UserRhythmProfile._read_audioRetentionDays(
      json['audio_retention_days'],
    ),
    updatedAt: UserRhythmProfile._read_updatedAt(json['updated_at']),
    additionalProperties:
        UserRhythmProfile._extras(json, 'additionalProperties') == null
        ? const {}
        : UserRhythmProfile._readExtras(
            UserRhythmProfile._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserRhythmProfileToJson(
  UserRhythmProfile instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'peak_focus_windows': instance.peakFocusWindows
      .map((e) => e.toJson())
      .toList(),
  'high_interruption_hours': ?UserRhythmProfile._write_highInterruptionHours(
    instance.highInterruptionHours,
  ),
  'preferred_block_by_load': instance.preferredBlockByLoad.map(
    (k, e) => MapEntry(k, e.toJson()),
  ),
  'default_blocklist_id': instance.defaultBlocklistId,
  'privacy_mode': ?UserRhythmProfile._write_privacyMode(instance.privacyMode),
  'audio_retention_days': ?UserRhythmProfile._write_audioRetentionDays(
    instance.audioRetentionDays,
  ),
  'updated_at': ?UserRhythmProfile._write_updatedAt(instance.updatedAt),
};
