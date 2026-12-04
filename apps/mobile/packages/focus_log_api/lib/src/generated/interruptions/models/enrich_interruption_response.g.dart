// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrich_interruption_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrichInterruptionResponse _$EnrichInterruptionResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['interruption_log', 'open_loops'],
    disallowNullValues: const ['interruption_log', 'open_loops'],
  );
  return EnrichInterruptionResponse(
    interruptionLog: InterruptionLog.fromJson(
      json['interruption_log'] as Map<String, dynamic>,
    ),
    openLoops: (json['open_loops'] as List<dynamic>)
        .map((e) => OpenLoop.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        EnrichInterruptionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : EnrichInterruptionResponse._readExtras(
            EnrichInterruptionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EnrichInterruptionResponseToJson(
  EnrichInterruptionResponse instance,
) => <String, dynamic>{
  'interruption_log': instance.interruptionLog.toJson(),
  'open_loops': instance.openLoops.map((e) => e.toJson()).toList(),
};
