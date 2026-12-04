// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_refresh_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRefreshRequest _$AuthRefreshRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['refresh_token'],
    disallowNullValues: const ['refresh_token', 'device_id'],
  );
  return AuthRefreshRequest(
    refreshToken: json['refresh_token'] as String,
    deviceId: json['device_id'] as String?,
    additionalProperties:
        AuthRefreshRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthRefreshRequest._readExtras(
            AuthRefreshRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthRefreshRequestToJson(AuthRefreshRequest instance) =>
    <String, dynamic>{
      'refresh_token': instance.refreshToken,
      'device_id': ?instance.deviceId,
    };
