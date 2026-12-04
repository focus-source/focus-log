// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_identity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthIdentity _$AuthIdentityFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'user_id',
      'provider',
      'provider_subject',
      'provider_email',
      'created_at',
    ],
    disallowNullValues: const [
      'id',
      'user_id',
      'provider',
      'provider_subject',
      'created_at',
    ],
  );
  return AuthIdentity(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    provider: AuthIdentity._read_provider(json['provider']),
    providerSubject: json['provider_subject'] as String,
    providerEmail: json['provider_email'] as String?,
    createdAt: AuthIdentity._read_createdAt(json['created_at']),
    additionalProperties:
        AuthIdentity._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthIdentity._readExtras(
            AuthIdentity._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthIdentityToJson(AuthIdentity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'provider': ?AuthIdentity._write_provider(instance.provider),
      'provider_subject': instance.providerSubject,
      'provider_email': instance.providerEmail,
      'created_at': ?AuthIdentity._write_createdAt(instance.createdAt),
    };
