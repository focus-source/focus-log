// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'open_loop_patch_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpenLoopPatchRequest _$OpenLoopPatchRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['status', 'title']);
  return OpenLoopPatchRequest(
    status: OpenLoopPatchRequest._presentValue(json, 'status') == null
        ? OpenLoopStatus.open
        : OpenLoopPatchRequest._read_status(
            OpenLoopPatchRequest._presentValue(json, 'status') as Object,
          ),
    title: json['title'] as String?,
    dueHint: json['due_hint'] as String?,
    scheduledWindowId: json['scheduled_window_id'] as String?,
    additionalProperties:
        OpenLoopPatchRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : OpenLoopPatchRequest._readExtras(
            OpenLoopPatchRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OpenLoopPatchRequestToJson(
  OpenLoopPatchRequest instance,
) => <String, dynamic>{
  'status': ?OpenLoopPatchRequest._write_status(instance.status),
  'title': ?instance.title,
  'due_hint': ?instance.dueHint,
  'scheduled_window_id': ?instance.scheduledWindowId,
};
