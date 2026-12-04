// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeResponse _$MeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user', 'rhythm_profile', 'identities'],
    disallowNullValues: const ['user', 'rhythm_profile', 'identities'],
  );
  return MeResponse(
    user: User.fromJson(json['user'] as Map<String, dynamic>),
    rhythmProfile: UserRhythmProfile.fromJson(
      json['rhythm_profile'] as Map<String, dynamic>,
    ),
    identities: (json['identities'] as List<dynamic>)
        .map((e) => AuthIdentity.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        MeResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MeResponse._readExtras(
            MeResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MeResponseToJson(MeResponse instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'rhythm_profile': instance.rhythmProfile.toJson(),
      'identities': instance.identities.map((e) => e.toJson()).toList(),
    };
