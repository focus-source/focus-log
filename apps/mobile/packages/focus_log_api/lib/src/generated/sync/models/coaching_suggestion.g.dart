// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coaching_suggestion.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CoachingSuggestion _$CoachingSuggestionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'user_id',
      'period_start',
      'period_end',
      'suggestion_type',
      'title',
      'description',
      'rationale_metrics',
      'recommended_action',
      'status',
      'created_at',
      'updated_at',
    ],
    disallowNullValues: const [
      'id',
      'user_id',
      'period_start',
      'period_end',
      'suggestion_type',
      'title',
      'description',
      'rationale_metrics',
      'recommended_action',
      'status',
      'created_at',
      'updated_at',
    ],
  );
  return CoachingSuggestion(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    periodStart: json['period_start'] as String,
    periodEnd: json['period_end'] as String,
    suggestionType: CoachingSuggestion._read_suggestionType(
      json['suggestion_type'],
    ),
    title: json['title'] as String,
    description: json['description'] as String,
    rationaleMetrics: json['rationale_metrics'] as Map<String, dynamic>,
    recommendedAction: json['recommended_action'] as Map<String, dynamic>,
    status: CoachingSuggestion._read_status(json['status']),
    createdAt: CoachingSuggestion._read_createdAt(json['created_at']),
    updatedAt: CoachingSuggestion._read_updatedAt(json['updated_at']),
    additionalProperties:
        CoachingSuggestion._extras(json, 'additionalProperties') == null
        ? const {}
        : CoachingSuggestion._readExtras(
            CoachingSuggestion._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CoachingSuggestionToJson(CoachingSuggestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'period_start': instance.periodStart,
      'period_end': instance.periodEnd,
      'suggestion_type': ?CoachingSuggestion._write_suggestionType(
        instance.suggestionType,
      ),
      'title': instance.title,
      'description': instance.description,
      'rationale_metrics': instance.rationaleMetrics,
      'recommended_action': instance.recommendedAction,
      'status': ?CoachingSuggestion._write_status(instance.status),
      'created_at': ?CoachingSuggestion._write_createdAt(instance.createdAt),
      'updated_at': ?CoachingSuggestion._write_updatedAt(instance.updatedAt),
    };
