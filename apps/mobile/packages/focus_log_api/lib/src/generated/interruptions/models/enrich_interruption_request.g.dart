// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enrich_interruption_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EnrichInterruptionRequest _$EnrichInterruptionRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'transcript',
      'remaining_focus_sec',
      'interruption_elapsed_sec',
    ],
  );
  return EnrichInterruptionRequest(
    transcript: json['transcript'] as String?,
    remainingFocusSec:
        EnrichInterruptionRequest._presentValue(json, 'remaining_focus_sec') ==
            null
        ? 1200
        : EnrichInterruptionRequest._read_remainingFocusSec(
            EnrichInterruptionRequest._presentValue(json, 'remaining_focus_sec')
                as Object,
          ),
    interruptionElapsedSec:
        EnrichInterruptionRequest._presentValue(
              json,
              'interruption_elapsed_sec',
            ) ==
            null
        ? 30
        : EnrichInterruptionRequest._read_interruptionElapsedSec(
            EnrichInterruptionRequest._presentValue(
                  json,
                  'interruption_elapsed_sec',
                )
                as Object,
          ),
    additionalProperties:
        EnrichInterruptionRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : EnrichInterruptionRequest._readExtras(
            EnrichInterruptionRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EnrichInterruptionRequestToJson(
  EnrichInterruptionRequest instance,
) => <String, dynamic>{
  'transcript': ?instance.transcript,
  'remaining_focus_sec': ?EnrichInterruptionRequest._write_remainingFocusSec(
    instance.remainingFocusSec,
  ),
  'interruption_elapsed_sec':
      ?EnrichInterruptionRequest._write_interruptionElapsedSec(
        instance.interruptionElapsedSec,
      ),
};
