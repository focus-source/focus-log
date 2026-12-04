// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AudioUploadResponse _$AudioUploadResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'interruption_log_id',
      'audio_r2_key',
      'bytes_written',
      'content_type',
    ],
    disallowNullValues: const [
      'interruption_log_id',
      'audio_r2_key',
      'bytes_written',
      'content_type',
    ],
  );
  return AudioUploadResponse(
    interruptionLogId: json['interruption_log_id'] as String,
    audioR2Key: json['audio_r2_key'] as String,
    bytesWritten: AudioUploadResponse._read_bytesWritten(json['bytes_written']),
    contentType: json['content_type'] as String,
    additionalProperties:
        AudioUploadResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AudioUploadResponse._readExtras(
            AudioUploadResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AudioUploadResponseToJson(
  AudioUploadResponse instance,
) => <String, dynamic>{
  'interruption_log_id': instance.interruptionLogId,
  'audio_r2_key': instance.audioR2Key,
  'bytes_written': ?AudioUploadResponse._write_bytesWritten(
    instance.bytesWritten,
  ),
  'content_type': instance.contentType,
};
