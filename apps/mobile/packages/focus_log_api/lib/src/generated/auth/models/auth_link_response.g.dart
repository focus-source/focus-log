// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_link_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthLinkResponse _$AuthLinkResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['linked', 'identities'],
    disallowNullValues: const ['linked', 'identities'],
  );
  return AuthLinkResponse(
    linked: json['linked'] as bool,
    identities: (json['identities'] as List<dynamic>)
        .map((e) => AuthIdentity.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        AuthLinkResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthLinkResponse._readExtras(
            AuthLinkResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthLinkResponseToJson(AuthLinkResponse instance) =>
    <String, dynamic>{
      'linked': instance.linked,
      'identities': instance.identities.map((e) => e.toJson()).toList(),
    };
