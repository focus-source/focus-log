// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HealthResponse _$HealthResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['status', 'timestamp'],
    disallowNullValues: const ['status', 'timestamp'],
  );
  return HealthResponse(
    status: HealthResponse._read_status(json['status']),
    timestamp: HealthResponse._read_timestamp(json['timestamp']),
    additionalProperties:
        HealthResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : HealthResponse._readExtras(
            HealthResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$HealthResponseToJson(HealthResponse instance) =>
    <String, dynamic>{
      'status': ?HealthResponse._write_status(instance.status),
      'timestamp': ?HealthResponse._write_timestamp(instance.timestamp),
    };
