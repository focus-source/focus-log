// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_window_proposal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FocusWindowProposal _$FocusWindowProposalFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'session_objective',
      'cognitive_load',
      'suggested_focus_sec',
      'suggested_break_sec',
      'rationale',
      'conflict_warning',
    ],
    disallowNullValues: const [
      'session_objective',
      'cognitive_load',
      'suggested_focus_sec',
      'suggested_break_sec',
      'rationale',
    ],
  );
  return FocusWindowProposal(
    sessionObjective: json['session_objective'] as String,
    cognitiveLoad: FocusWindowProposal._read_cognitiveLoad(
      json['cognitive_load'],
    ),
    suggestedFocusSec: FocusWindowProposal._read_suggestedFocusSec(
      json['suggested_focus_sec'],
    ),
    suggestedBreakSec: FocusWindowProposal._read_suggestedBreakSec(
      json['suggested_break_sec'],
    ),
    rationale: json['rationale'] as String,
    conflictWarning: json['conflict_warning'] as String?,
    additionalProperties:
        FocusWindowProposal._extras(json, 'additionalProperties') == null
        ? const {}
        : FocusWindowProposal._readExtras(
            FocusWindowProposal._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FocusWindowProposalToJson(
  FocusWindowProposal instance,
) => <String, dynamic>{
  'session_objective': instance.sessionObjective,
  'cognitive_load': ?FocusWindowProposal._write_cognitiveLoad(
    instance.cognitiveLoad,
  ),
  'suggested_focus_sec': ?FocusWindowProposal._write_suggestedFocusSec(
    instance.suggestedFocusSec,
  ),
  'suggested_break_sec': ?FocusWindowProposal._write_suggestedBreakSec(
    instance.suggestedBreakSec,
  ),
  'rationale': instance.rationale,
  'conflict_warning': instance.conflictWarning,
};
