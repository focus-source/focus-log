// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_me_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteMeResponse _$DeleteMeResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deleted', 'purged_audio_objects'],
    disallowNullValues: const ['deleted', 'purged_audio_objects'],
  );
  return DeleteMeResponse(
    deleted: DeleteMeResponse._read_deleted(json['deleted']),
    purgedAudioObjects: DeleteMeResponse._read_purgedAudioObjects(
      json['purged_audio_objects'],
    ),
    additionalProperties:
        DeleteMeResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : DeleteMeResponse._readExtras(
            DeleteMeResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeleteMeResponseToJson(DeleteMeResponse instance) =>
    <String, dynamic>{
      'deleted': ?DeleteMeResponse._write_deleted(instance.deleted),
      'purged_audio_objects': ?DeleteMeResponse._write_purgedAudioObjects(
        instance.purgedAudioObjects,
      ),
    };
