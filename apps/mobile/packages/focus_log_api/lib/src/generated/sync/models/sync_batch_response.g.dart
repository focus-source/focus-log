// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_batch_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBatchResponse _$SyncBatchResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'synced_at',
      'accepted_ids',
      'coaching_suggestions',
      'server_changes',
    ],
    disallowNullValues: const [
      'synced_at',
      'accepted_ids',
      'coaching_suggestions',
      'server_changes',
    ],
  );
  return SyncBatchResponse(
    syncedAt: SyncBatchResponse._read_syncedAt(json['synced_at']),
    acceptedIds: SyncBatchResponseAcceptedIds.fromJson(
      json['accepted_ids'] as Map<String, dynamic>,
    ),
    coachingSuggestions: (json['coaching_suggestions'] as List<dynamic>)
        .map((e) => CoachingSuggestion.fromJson(e as Map<String, dynamic>))
        .toList(),
    serverChanges: SyncBatchResponseServerChanges.fromJson(
      json['server_changes'] as Map<String, dynamic>,
    ),
    additionalProperties:
        SyncBatchResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SyncBatchResponse._readExtras(
            SyncBatchResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SyncBatchResponseToJson(SyncBatchResponse instance) =>
    <String, dynamic>{
      'synced_at': ?SyncBatchResponse._write_syncedAt(instance.syncedAt),
      'accepted_ids': instance.acceptedIds.toJson(),
      'coaching_suggestions': instance.coachingSuggestions
          .map((e) => e.toJson())
          .toList(),
      'server_changes': instance.serverChanges.toJson(),
    };
