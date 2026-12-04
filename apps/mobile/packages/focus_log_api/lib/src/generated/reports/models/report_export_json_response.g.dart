// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_export_json_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportExportJsonResponse _$ReportExportJsonResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'from_date',
      'to_date',
      'exported_at',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'break_sessions',
      'daily_rollups',
    ],
    disallowNullValues: const [
      'from_date',
      'to_date',
      'exported_at',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'break_sessions',
      'daily_rollups',
    ],
  );
  return ReportExportJsonResponse(
    fromDate: json['from_date'] as String,
    toDate: json['to_date'] as String,
    exportedAt: ReportExportJsonResponse._read_exportedAt(json['exported_at']),
    focusWindows: (json['focus_windows'] as List<dynamic>)
        .map((e) => FocusWindow.fromJson(e as Map<String, dynamic>))
        .toList(),
    interruptionLogs: (json['interruption_logs'] as List<dynamic>)
        .map((e) => InterruptionLog.fromJson(e as Map<String, dynamic>))
        .toList(),
    openLoops: (json['open_loops'] as List<dynamic>)
        .map((e) => OpenLoop.fromJson(e as Map<String, dynamic>))
        .toList(),
    breakSessions: (json['break_sessions'] as List<dynamic>)
        .map((e) => BreakSession.fromJson(e as Map<String, dynamic>))
        .toList(),
    dailyRollups: (json['daily_rollups'] as List<dynamic>)
        .map((e) => DailyFocusRollup.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ReportExportJsonResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportExportJsonResponse._readExtras(
            ReportExportJsonResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportExportJsonResponseToJson(
  ReportExportJsonResponse instance,
) => <String, dynamic>{
  'from_date': instance.fromDate,
  'to_date': instance.toDate,
  'exported_at': ?ReportExportJsonResponse._write_exportedAt(
    instance.exportedAt,
  ),
  'focus_windows': instance.focusWindows.map((e) => e.toJson()).toList(),
  'interruption_logs': instance.interruptionLogs
      .map((e) => e.toJson())
      .toList(),
  'open_loops': instance.openLoops.map((e) => e.toJson()).toList(),
  'break_sessions': instance.breakSessions.map((e) => e.toJson()).toList(),
  'daily_rollups': instance.dailyRollups.map((e) => e.toJson()).toList(),
};
