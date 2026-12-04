// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_refresh_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthRefreshResponse _$AuthRefreshResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'access_token',
      'token_type',
      'expires_in',
      'refresh_token',
    ],
    disallowNullValues: const [
      'access_token',
      'token_type',
      'expires_in',
      'refresh_token',
    ],
  );
  return AuthRefreshResponse(
    accessToken: json['access_token'] as String,
    tokenType: AuthRefreshResponse._read_tokenType(json['token_type']),
    expiresIn: AuthRefreshResponse._read_expiresIn(json['expires_in']),
    refreshToken: json['refresh_token'] as String,
    additionalProperties:
        AuthRefreshResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthRefreshResponse._readExtras(
            AuthRefreshResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthRefreshResponseToJson(
  AuthRefreshResponse instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'token_type': ?AuthRefreshResponse._write_tokenType(instance.tokenType),
  'expires_in': ?AuthRefreshResponse._write_expiresIn(instance.expiresIn),
  'refresh_token': instance.refreshToken,
};
