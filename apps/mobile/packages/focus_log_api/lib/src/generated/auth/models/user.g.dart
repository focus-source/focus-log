// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'email',
      'display_name',
      'created_at',
      'updated_at',
    ],
    disallowNullValues: const ['id', 'created_at', 'updated_at'],
  );
  return User(
    id: json['id'] as String,
    email: json['email'] as String?,
    displayName: json['display_name'] as String?,
    createdAt: User._read_createdAt(json['created_at']),
    updatedAt: User._read_updatedAt(json['updated_at']),
    additionalProperties: User._extras(json, 'additionalProperties') == null
        ? const {}
        : User._readExtras(User._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'display_name': instance.displayName,
  'created_at': ?User._write_createdAt(instance.createdAt),
  'updated_at': ?User._write_updatedAt(instance.updatedAt),
};
