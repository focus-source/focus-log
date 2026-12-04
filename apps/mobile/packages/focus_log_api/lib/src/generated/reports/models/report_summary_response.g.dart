// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_summary_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportSummaryResponse _$ReportSummaryResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'range',
      'from_date',
      'to_date',
      'planned_focus_minutes',
      'actual_focus_minutes',
      'net_focus_minutes',
      'windows_started',
      'windows_completed',
      'windows_ended_early',
      'completion_rate',
      'early_exit_rate',
      'interruptions_count',
      'avg_interruption_sec',
      'session_resume_rate',
      'breaks_suggested',
      'breaks_completed',
      'break_completion_rate',
      'shield_attempts_count',
      'category_counts',
      'hourly_heatmap',
      'weekday_heatmap',
      'load_energy_breakdown',
      'shield_comparison',
      'daily_rollups',
    ],
    disallowNullValues: const [
      'range',
      'from_date',
      'to_date',
      'planned_focus_minutes',
      'actual_focus_minutes',
      'net_focus_minutes',
      'windows_started',
      'windows_completed',
      'windows_ended_early',
      'completion_rate',
      'early_exit_rate',
      'interruptions_count',
      'avg_interruption_sec',
      'session_resume_rate',
      'breaks_suggested',
      'breaks_completed',
      'break_completion_rate',
      'shield_attempts_count',
      'category_counts',
      'hourly_heatmap',
      'weekday_heatmap',
      'load_energy_breakdown',
      'shield_comparison',
      'daily_rollups',
    ],
  );
  return ReportSummaryResponse(
    range: ReportSummaryResponse._read_range(json['range']),
    fromDate: json['from_date'] as String,
    toDate: json['to_date'] as String,
    plannedFocusMinutes: json['planned_focus_minutes'] as num,
    actualFocusMinutes: json['actual_focus_minutes'] as num,
    netFocusMinutes: json['net_focus_minutes'] as num,
    windowsStarted: ReportSummaryResponse._read_windowsStarted(
      json['windows_started'],
    ),
    windowsCompleted: ReportSummaryResponse._read_windowsCompleted(
      json['windows_completed'],
    ),
    windowsEndedEarly: ReportSummaryResponse._read_windowsEndedEarly(
      json['windows_ended_early'],
    ),
    completionRate: json['completion_rate'] as num,
    earlyExitRate: json['early_exit_rate'] as num,
    interruptionsCount: ReportSummaryResponse._read_interruptionsCount(
      json['interruptions_count'],
    ),
    avgInterruptionSec: json['avg_interruption_sec'] as num,
    sessionResumeRate: json['session_resume_rate'] as num,
    breaksSuggested: ReportSummaryResponse._read_breaksSuggested(
      json['breaks_suggested'],
    ),
    breaksCompleted: ReportSummaryResponse._read_breaksCompleted(
      json['breaks_completed'],
    ),
    breakCompletionRate: json['break_completion_rate'] as num,
    shieldAttemptsCount: ReportSummaryResponse._read_shieldAttemptsCount(
      json['shield_attempts_count'],
    ),
    categoryCounts: ReportSummaryResponse._read_categoryCounts(
      json['category_counts'],
    ),
    hourlyHeatmap: ReportSummaryResponse._read_hourlyHeatmap(
      json['hourly_heatmap'],
    ),
    weekdayHeatmap: ReportSummaryResponse._read_weekdayHeatmap(
      json['weekday_heatmap'],
    ),
    loadEnergyBreakdown: (json['load_energy_breakdown'] as List<dynamic>)
        .map((e) => LoadEnergyDrainBucket.fromJson(e as Map<String, dynamic>))
        .toList(),
    shieldComparison: ShieldComparison.fromJson(
      json['shield_comparison'] as Map<String, dynamic>,
    ),
    dailyRollups: (json['daily_rollups'] as List<dynamic>)
        .map((e) => DailyFocusRollup.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ReportSummaryResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportSummaryResponse._readExtras(
            ReportSummaryResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportSummaryResponseToJson(
  ReportSummaryResponse instance,
) => <String, dynamic>{
  'range': ?ReportSummaryResponse._write_range(instance.range),
  'from_date': instance.fromDate,
  'to_date': instance.toDate,
  'planned_focus_minutes': instance.plannedFocusMinutes,
  'actual_focus_minutes': instance.actualFocusMinutes,
  'net_focus_minutes': instance.netFocusMinutes,
  'windows_started': ?ReportSummaryResponse._write_windowsStarted(
    instance.windowsStarted,
  ),
  'windows_completed': ?ReportSummaryResponse._write_windowsCompleted(
    instance.windowsCompleted,
  ),
  'windows_ended_early': ?ReportSummaryResponse._write_windowsEndedEarly(
    instance.windowsEndedEarly,
  ),
  'completion_rate': instance.completionRate,
  'early_exit_rate': instance.earlyExitRate,
  'interruptions_count': ?ReportSummaryResponse._write_interruptionsCount(
    instance.interruptionsCount,
  ),
  'avg_interruption_sec': instance.avgInterruptionSec,
  'session_resume_rate': instance.sessionResumeRate,
  'breaks_suggested': ?ReportSummaryResponse._write_breaksSuggested(
    instance.breaksSuggested,
  ),
  'breaks_completed': ?ReportSummaryResponse._write_breaksCompleted(
    instance.breaksCompleted,
  ),
  'break_completion_rate': instance.breakCompletionRate,
  'shield_attempts_count': ?ReportSummaryResponse._write_shieldAttemptsCount(
    instance.shieldAttemptsCount,
  ),
  'category_counts': ?ReportSummaryResponse._write_categoryCounts(
    instance.categoryCounts,
  ),
  'hourly_heatmap': ?ReportSummaryResponse._write_hourlyHeatmap(
    instance.hourlyHeatmap,
  ),
  'weekday_heatmap': ?ReportSummaryResponse._write_weekdayHeatmap(
    instance.weekdayHeatmap,
  ),
  'load_energy_breakdown': instance.loadEnergyBreakdown
      .map((e) => e.toJson())
      .toList(),
  'shield_comparison': instance.shieldComparison.toJson(),
  'daily_rollups': instance.dailyRollups.map((e) => e.toJson()).toList(),
};
