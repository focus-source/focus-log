// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_link_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthLinkRequest _$AuthLinkRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['provider', 'id_token'],
    disallowNullValues: const ['provider', 'id_token', 'nonce'],
  );
  return AuthLinkRequest(
    provider: AuthLinkRequest._read_provider(json['provider']),
    idToken: json['id_token'] as String,
    nonce: json['nonce'] as String?,
    additionalProperties:
        AuthLinkRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthLinkRequest._readExtras(
            AuthLinkRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthLinkRequestToJson(AuthLinkRequest instance) =>
    <String, dynamic>{
      'provider': ?AuthLinkRequest._write_provider(instance.provider),
      'id_token': instance.idToken,
      'nonce': ?instance.nonce,
    };
