// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiError _$ApiErrorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['error'],
    disallowNullValues: const ['error'],
  );
  return ApiError(
    error: ApiErrorError.fromJson(json['error'] as Map<String, dynamic>),
    additionalProperties: ApiError._extras(json, 'additionalProperties') == null
        ? const {}
        : ApiError._readExtras(ApiError._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ApiErrorToJson(ApiError instance) => <String, dynamic>{
  'error': instance.error.toJson(),
};
