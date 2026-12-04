// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_focus_rollup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyFocusRollup _$DailyFocusRollupFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'user_id',
      'date_utc',
      'planned_focus_sec',
      'actual_focus_sec',
      'net_focus_sec',
      'windows_started',
      'windows_completed',
      'windows_ended_early',
      'interruptions_count',
      'interruptions_total_sec',
      'interruptions_resumed',
      'breaks_suggested',
      'breaks_completed',
      'shield_attempts_count',
      'hourly_interruptions',
      'category_counts',
      'updated_at',
    ],
    disallowNullValues: const [
      'user_id',
      'date_utc',
      'planned_focus_sec',
      'actual_focus_sec',
      'net_focus_sec',
      'windows_started',
      'windows_completed',
      'windows_ended_early',
      'interruptions_count',
      'interruptions_total_sec',
      'interruptions_resumed',
      'breaks_suggested',
      'breaks_completed',
      'shield_attempts_count',
      'hourly_interruptions',
      'category_counts',
      'updated_at',
    ],
  );
  return DailyFocusRollup(
    userId: json['user_id'] as String,
    dateUtc: json['date_utc'] as String,
    plannedFocusSec: DailyFocusRollup._read_plannedFocusSec(
      json['planned_focus_sec'],
    ),
    actualFocusSec: DailyFocusRollup._read_actualFocusSec(
      json['actual_focus_sec'],
    ),
    netFocusSec: DailyFocusRollup._read_netFocusSec(json['net_focus_sec']),
    windowsStarted: DailyFocusRollup._read_windowsStarted(
      json['windows_started'],
    ),
    windowsCompleted: DailyFocusRollup._read_windowsCompleted(
      json['windows_completed'],
    ),
    windowsEndedEarly: DailyFocusRollup._read_windowsEndedEarly(
      json['windows_ended_early'],
    ),
    interruptionsCount: DailyFocusRollup._read_interruptionsCount(
      json['interruptions_count'],
    ),
    interruptionsTotalSec: DailyFocusRollup._read_interruptionsTotalSec(
      json['interruptions_total_sec'],
    ),
    interruptionsResumed: DailyFocusRollup._read_interruptionsResumed(
      json['interruptions_resumed'],
    ),
    breaksSuggested: DailyFocusRollup._read_breaksSuggested(
      json['breaks_suggested'],
    ),
    breaksCompleted: DailyFocusRollup._read_breaksCompleted(
      json['breaks_completed'],
    ),
    shieldAttemptsCount: DailyFocusRollup._read_shieldAttemptsCount(
      json['shield_attempts_count'],
    ),
    hourlyInterruptions: DailyFocusRollup._read_hourlyInterruptions(
      json['hourly_interruptions'],
    ),
    categoryCounts: DailyFocusRollup._read_categoryCounts(
      json['category_counts'],
    ),
    updatedAt: DailyFocusRollup._read_updatedAt(json['updated_at']),
    additionalProperties:
        DailyFocusRollup._extras(json, 'additionalProperties') == null
        ? const {}
        : DailyFocusRollup._readExtras(
            DailyFocusRollup._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DailyFocusRollupToJson(
  DailyFocusRollup instance,
) => <String, dynamic>{
  'user_id': instance.userId,
  'date_utc': instance.dateUtc,
  'planned_focus_sec': ?DailyFocusRollup._write_plannedFocusSec(
    instance.plannedFocusSec,
  ),
  'actual_focus_sec': ?DailyFocusRollup._write_actualFocusSec(
    instance.actualFocusSec,
  ),
  'net_focus_sec': ?DailyFocusRollup._write_netFocusSec(instance.netFocusSec),
  'windows_started': ?DailyFocusRollup._write_windowsStarted(
    instance.windowsStarted,
  ),
  'windows_completed': ?DailyFocusRollup._write_windowsCompleted(
    instance.windowsCompleted,
  ),
  'windows_ended_early': ?DailyFocusRollup._write_windowsEndedEarly(
    instance.windowsEndedEarly,
  ),
  'interruptions_count': ?DailyFocusRollup._write_interruptionsCount(
    instance.interruptionsCount,
  ),
  'interruptions_total_sec': ?DailyFocusRollup._write_interruptionsTotalSec(
    instance.interruptionsTotalSec,
  ),
  'interruptions_resumed': ?DailyFocusRollup._write_interruptionsResumed(
    instance.interruptionsResumed,
  ),
  'breaks_suggested': ?DailyFocusRollup._write_breaksSuggested(
    instance.breaksSuggested,
  ),
  'breaks_completed': ?DailyFocusRollup._write_breaksCompleted(
    instance.breaksCompleted,
  ),
  'shield_attempts_count': ?DailyFocusRollup._write_shieldAttemptsCount(
    instance.shieldAttemptsCount,
  ),
  'hourly_interruptions': ?DailyFocusRollup._write_hourlyInterruptions(
    instance.hourlyInterruptions,
  ),
  'category_counts': ?DailyFocusRollup._write_categoryCounts(
    instance.categoryCounts,
  ),
  'updated_at': ?DailyFocusRollup._write_updatedAt(instance.updatedAt),
};
