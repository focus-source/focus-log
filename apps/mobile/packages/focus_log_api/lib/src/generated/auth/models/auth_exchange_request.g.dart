// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_exchange_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthExchangeRequest _$AuthExchangeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['provider', 'id_token'],
    disallowNullValues: const [
      'provider',
      'id_token',
      'nonce',
      'display_name',
      'device_id',
    ],
  );
  return AuthExchangeRequest(
    provider: AuthExchangeRequest._read_provider(json['provider']),
    idToken: json['id_token'] as String,
    nonce: json['nonce'] as String?,
    displayName: json['display_name'] as String?,
    deviceId: json['device_id'] as String?,
    additionalProperties:
        AuthExchangeRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthExchangeRequest._readExtras(
            AuthExchangeRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthExchangeRequestToJson(
  AuthExchangeRequest instance,
) => <String, dynamic>{
  'provider': ?AuthExchangeRequest._write_provider(instance.provider),
  'id_token': instance.idToken,
  'nonce': ?instance.nonce,
  'display_name': ?instance.displayName,
  'device_id': ?instance.deviceId,
};
