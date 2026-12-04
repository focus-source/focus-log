// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_error_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiErrorError _$ApiErrorErrorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'message'],
    disallowNullValues: const ['code', 'message', 'details'],
  );
  return ApiErrorError(
    code: json['code'] as String,
    message: json['message'] as String,
    details: json['details'] as Map<String, dynamic>?,
    additionalProperties:
        ApiErrorError._extras(json, 'additionalProperties') == null
        ? const {}
        : ApiErrorError._readExtras(
            ApiErrorError._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ApiErrorErrorToJson(ApiErrorError instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'details': ?instance.details,
    };
