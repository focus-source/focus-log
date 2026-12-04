// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_logout_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthLogoutResponse _$AuthLogoutResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['revoked'],
    disallowNullValues: const ['revoked'],
  );
  return AuthLogoutResponse(
    revoked: json['revoked'] as bool,
    additionalProperties:
        AuthLogoutResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthLogoutResponse._readExtras(
            AuthLogoutResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthLogoutResponseToJson(AuthLogoutResponse instance) =>
    <String, dynamic>{'revoked': instance.revoked};
