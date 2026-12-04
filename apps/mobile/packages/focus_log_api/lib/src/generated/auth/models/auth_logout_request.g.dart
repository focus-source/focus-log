// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_logout_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthLogoutRequest _$AuthLogoutRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['refresh_token'],
    disallowNullValues: const ['refresh_token'],
  );
  return AuthLogoutRequest(
    refreshToken: json['refresh_token'] as String,
    additionalProperties:
        AuthLogoutRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthLogoutRequest._readExtras(
            AuthLogoutRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthLogoutRequestToJson(AuthLogoutRequest instance) =>
    <String, dynamic>{'refresh_token': instance.refreshToken};
