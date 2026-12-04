// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patch_rhythm_profile_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PatchRhythmProfileRequest _$PatchRhythmProfileRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'privacy_mode',
      'audio_retention_days',
      'peak_focus_windows',
      'high_interruption_hours',
      'preferred_block_by_load',
    ],
  );
  return PatchRhythmProfileRequest(
    privacyMode: PatchRhythmProfileRequest._read_privacyMode(
      json['privacy_mode'],
    ),
    audioRetentionDays: PatchRhythmProfileRequest._read_audioRetentionDays(
      json['audio_retention_days'],
    ),
    defaultBlocklistId: json['default_blocklist_id'] as String?,
    peakFocusWindows: (json['peak_focus_windows'] as List<dynamic>?)
        ?.map((e) => PeakFocusWindow.fromJson(e as Map<String, dynamic>))
        .toList(),
    highInterruptionHours:
        PatchRhythmProfileRequest._read_highInterruptionHours(
          json['high_interruption_hours'],
        ),
    preferredBlockByLoad:
        (json['preferred_block_by_load'] as Map<String, dynamic>?)?.map(
          (k, e) => MapEntry(
            k,
            PreferredBlockDuration.fromJson(e as Map<String, dynamic>),
          ),
        ),
    additionalProperties:
        PatchRhythmProfileRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : PatchRhythmProfileRequest._readExtras(
            PatchRhythmProfileRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PatchRhythmProfileRequestToJson(
  PatchRhythmProfileRequest instance,
) => <String, dynamic>{
  'privacy_mode': ?PatchRhythmProfileRequest._write_privacyMode(
    instance.privacyMode,
  ),
  'audio_retention_days': ?PatchRhythmProfileRequest._write_audioRetentionDays(
    instance.audioRetentionDays,
  ),
  'default_blocklist_id': ?instance.defaultBlocklistId,
  'peak_focus_windows': ?instance.peakFocusWindows
      ?.map((e) => e.toJson())
      .toList(),
  'high_interruption_hours':
      ?PatchRhythmProfileRequest._write_highInterruptionHours(
        instance.highInterruptionHours,
      ),
  'preferred_block_by_load': ?instance.preferredBlockByLoad?.map(
    (k, e) => MapEntry(k, e.toJson()),
  ),
};
