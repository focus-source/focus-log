// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthSessionResponse _$AuthSessionResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'access_token',
      'token_type',
      'expires_in',
      'refresh_token',
      'user',
      'rhythm_profile',
      'identities',
    ],
    disallowNullValues: const [
      'access_token',
      'token_type',
      'expires_in',
      'refresh_token',
      'user',
      'rhythm_profile',
      'identities',
    ],
  );
  return AuthSessionResponse(
    accessToken: json['access_token'] as String,
    tokenType: AuthSessionResponse._read_tokenType(json['token_type']),
    expiresIn: AuthSessionResponse._read_expiresIn(json['expires_in']),
    refreshToken: json['refresh_token'] as String,
    user: User.fromJson(json['user'] as Map<String, dynamic>),
    rhythmProfile: UserRhythmProfile.fromJson(
      json['rhythm_profile'] as Map<String, dynamic>,
    ),
    identities: (json['identities'] as List<dynamic>)
        .map((e) => AuthIdentity.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        AuthSessionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthSessionResponse._readExtras(
            AuthSessionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthSessionResponseToJson(
  AuthSessionResponse instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'token_type': ?AuthSessionResponse._write_tokenType(instance.tokenType),
  'expires_in': ?AuthSessionResponse._write_expiresIn(instance.expiresIn),
  'refresh_token': instance.refreshToken,
  'user': instance.user.toJson(),
  'rhythm_profile': instance.rhythmProfile.toJson(),
  'identities': instance.identities.map((e) => e.toJson()).toList(),
};
