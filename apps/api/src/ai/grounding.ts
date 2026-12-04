import type { z } from '@hono/zod-openapi';
import type {
  EffectivenessCoachingResponseSchema,
  EffectivenessCoachingSuggestionItemSchema,
} from '../schemas/ai.js';

export type CoachingResponse = z.infer<typeof EffectivenessCoachingResponseSchema>;
export type CoachingSuggestionItem = z.infer<typeof EffectivenessCoachingSuggestionItemSchema>;

export interface CoachingRollupInput {
  period_start: string;
  period_end: string;
  total_windows: number;
  completed_windows: number;
  ended_early_windows: number;
  planned_focus_min: number;
  actual_focus_min: number;
  net_focus_min: number;
  completion_rate: number;
  early_exit_rate: number;
  interruptions_count: number;
  interruption_count_by_category: Record<string, number>;
  interruption_count_by_hour: Record<string, number>;
  session_resume_rate: number;
  shielded_vs_unshielded_completion: {
    shielded_windows: number;
    shielded_completion_rate: number;
    unshielded_windows: number;
    unshielded_completion_rate: number;
  };
  break_completion_rate: number;
  breaks_suggested: number;
  breaks_completed: number;
  open_todos_count: number;
  peak_hours_utc: number[];
  high_interruption_hours_utc: number[];
}

export interface GroundingValidationResult {
  validSuggestions: CoachingSuggestionItem[];
  rejectedCount: number;
  rejectionReasons: string[];
}

interface GroundedNumberSet {
  exactCounts: Set<number>;
  allNumbers: number[];
  knownMetrics: Map<string, number>;
}

function addRateVariants(numbers: number[], rate: number): void {
  if (!Number.isFinite(rate)) {
    return;
  }
  numbers.push(rate);
  numbers.push(Math.round(rate * 100));
}

function buildGroundedNumbers(rollup: CoachingRollupInput): GroundedNumberSet {
  const exactCounts = new Set<number>();
  const allNumbers: number[] = [];
  const knownMetrics = new Map<string, number>();

  const countEntries: Array<[string, number]> = [
    ['total_windows', rollup.total_windows],
    ['windows_started', rollup.total_windows],
    ['completed_windows', rollup.completed_windows],
    ['windows_completed', rollup.completed_windows],
    ['ended_early_windows', rollup.ended_early_windows],
    ['windows_ended_early', rollup.ended_early_windows],
    ['incomplete_windows', Math.max(0, rollup.total_windows - rollup.completed_windows)],
    ['interruptions_count', rollup.interruptions_count],
    ['total_interruptions', rollup.interruptions_count],
    ['shielded_windows', rollup.shielded_vs_unshielded_completion.shielded_windows],
    ['unshielded_windows', rollup.shielded_vs_unshielded_completion.unshielded_windows],
    ['breaks_suggested', rollup.breaks_suggested],
    ['breaks_completed', rollup.breaks_completed],
    ['open_todos_count', rollup.open_todos_count],
    ['open_loops_count', rollup.open_todos_count],
  ];

  for (const [key, value] of countEntries) {
    exactCounts.add(value);
    allNumbers.push(value);
    knownMetrics.set(key, value);
  }

  const minuteEntries: Array<[string, number]> = [
    ['planned_focus_min', rollup.planned_focus_min],
    ['planned_focus_minutes', rollup.planned_focus_min],
    ['actual_focus_min', rollup.actual_focus_min],
    ['actual_focus_minutes', rollup.actual_focus_min],
    ['net_focus_min', rollup.net_focus_min],
    ['net_focus_minutes', rollup.net_focus_min],
  ];

  for (const [key, value] of minuteEntries) {
    allNumbers.push(value);
    allNumbers.push(Math.round(value));
    knownMetrics.set(key, value);
  }

  const rateEntries: Array<[string, number]> = [
    ['completion_rate', rollup.completion_rate],
    ['early_exit_rate', rollup.early_exit_rate],
    ['session_resume_rate', rollup.session_resume_rate],
    ['shielded_completion_rate', rollup.shielded_vs_unshielded_completion.shielded_completion_rate],
    [
      'unshielded_completion_rate',
      rollup.shielded_vs_unshielded_completion.unshielded_completion_rate,
    ],
    ['break_completion_rate', rollup.break_completion_rate],
  ];

  for (const [key, value] of rateEntries) {
    addRateVariants(allNumbers, value);
    knownMetrics.set(key, value);
  }

  for (const [category, count] of Object.entries(rollup.interruption_count_by_category)) {
    exactCounts.add(count);
    allNumbers.push(count);
    knownMetrics.set(category, count);
    knownMetrics.set(`${category}_interruptions`, count);
  }

  for (const [hourKey, count] of Object.entries(rollup.interruption_count_by_hour)) {
    exactCounts.add(count);
    allNumbers.push(count);
    const hourNum = Number(hourKey);
    if (Number.isInteger(hourNum) && hourNum >= 0 && hourNum <= 23) {
      allNumbers.push(hourNum);
    }
  }

  for (const hour of rollup.peak_hours_utc) {
    allNumbers.push(hour);
  }
  for (const hour of rollup.high_interruption_hours_utc) {
    allNumbers.push(hour);
  }

  return { exactCounts, allNumbers, knownMetrics };
}

function isCloseToKnownMetric(key: string, candidate: number, expected: number): boolean {
  if (key.endsWith('_rate')) {
    return Math.abs(candidate - expected) <= 0.02 || Math.abs(candidate - expected * 100) <= 1.5;
  }
  if (key.endsWith('_min') || key.endsWith('_minutes')) {
    return Math.abs(candidate - expected) <= 1;
  }
  return candidate === expected;
}

function isNumberGrounded(candidate: number, grounded: GroundedNumberSet): boolean {
  if (!Number.isFinite(candidate)) {
    return false;
  }
  if (grounded.exactCounts.has(candidate)) {
    return true;
  }
  for (const ref of grounded.allNumbers) {
    if (ref > 0 && ref < 1) {
      if (Math.abs(candidate - ref) <= 0.02) {
        return true;
      }
      continue;
    }
    if (!Number.isInteger(ref) && Math.abs(candidate - ref) <= 1) {
      return true;
    }
    if (Number.isInteger(ref) && candidate === ref) {
      return true;
    }
  }
  return false;
}

function extractNumericEntries(
  obj: Record<string, unknown>,
  prefix = '',
): Array<{ key: string; value: number }> {
  const entries: Array<{ key: string; value: number }> = [];
  for (const [rawKey, val] of Object.entries(obj)) {
    const key = prefix ? `${prefix}.${rawKey}` : rawKey;
    if (typeof val === 'number') {
      entries.push({ key: rawKey, value: val });
    } else if (Array.isArray(val)) {
      for (const item of val) {
        if (typeof item === 'number') {
          entries.push({ key: rawKey, value: item });
        } else if (item && typeof item === 'object' && !Array.isArray(item)) {
          entries.push(...extractNumericEntries(item as Record<string, unknown>, key));
        }
      }
    } else if (val && typeof val === 'object') {
      entries.push(...extractNumericEntries(val as Record<string, unknown>, key));
    }
  }
  return entries;
}

function checkDomainEligibility(
  suggestion: CoachingSuggestionItem,
  rollup: CoachingRollupInput,
): string | null {
  const action = suggestion.recommended_action;

  switch (suggestion.suggestion_type) {
    case 'app_block_interval': {
      if (
        rollup.interruptions_count <= 0 &&
        rollup.shielded_vs_unshielded_completion.unshielded_windows <= 0
      ) {
        return 'app_block_interval requires interruptions or unshielded windows';
      }
      return null;
    }
    case 'open_loop_batching': {
      if (rollup.open_todos_count <= 0) {
        return 'open_loop_batching requires open_todos_count > 0';
      }
      return null;
    }
    case 'break_restoration': {
      if (rollup.breaks_suggested <= 0 && rollup.total_windows <= 0) {
        return 'break_restoration requires breaks_suggested > 0 or total_windows > 0';
      }
      if (
        typeof action.break_sec === 'number' &&
        (action.break_sec < 180 || action.break_sec > 1800)
      ) {
        return 'break_restoration break_sec out of bounds [180, 1800]';
      }
      return null;
    }
    case 'window_sizing': {
      if (rollup.total_windows <= 0) {
        return 'window_sizing requires total_windows > 0';
      }
      if (
        typeof action.focus_sec === 'number' &&
        (action.focus_sec < 300 || action.focus_sec > 7200)
      ) {
        return 'window_sizing focus_sec out of bounds [300, 7200]';
      }
      if (
        typeof action.break_sec === 'number' &&
        (action.break_sec < 180 || action.break_sec > 1800)
      ) {
        return 'window_sizing break_sec out of bounds [180, 1800]';
      }
      return null;
    }
    case 'peak_scheduling': {
      if (rollup.completed_windows <= 0) {
        return 'peak_scheduling requires completed_windows > 0';
      }
      if (
        typeof action.preferred_start_hour_utc === 'number' &&
        (!Number.isInteger(action.preferred_start_hour_utc) ||
          action.preferred_start_hour_utc < 0 ||
          action.preferred_start_hour_utc > 23)
      ) {
        return 'peak_scheduling preferred_start_hour_utc out of bounds [0, 23]';
      }
      return null;
    }
  }
}

export function validateCoachingResponse(
  response: CoachingResponse,
  rollup: CoachingRollupInput,
): GroundingValidationResult {
  const rejectionReasons: string[] = [];

  if (response.period_start !== rollup.period_start || response.period_end !== rollup.period_end) {
    return {
      validSuggestions: [],
      rejectedCount: response.suggestions.length,
      rejectionReasons: ['period_mismatch'],
    };
  }

  const grounded = buildGroundedNumbers(rollup);
  const validSuggestions: CoachingSuggestionItem[] = [];
  const seenTypes = new Set<string>();
  let rejectedCount = 0;

  for (const suggestion of response.suggestions) {
    if (seenTypes.has(suggestion.suggestion_type)) {
      rejectedCount += 1;
      rejectionReasons.push(`${suggestion.suggestion_type}: duplicate_suggestion_type`);
      continue;
    }

    const metricKeys = Object.keys(suggestion.rationale_metrics);
    const actionKeys = Object.keys(suggestion.recommended_action);
    if (metricKeys.length === 0 || actionKeys.length === 0) {
      rejectedCount += 1;
      rejectionReasons.push(`${suggestion.suggestion_type}: empty_metrics_or_action`);
      continue;
    }

    const domainError = checkDomainEligibility(suggestion, rollup);
    if (domainError) {
      rejectedCount += 1;
      rejectionReasons.push(`${suggestion.suggestion_type}: ${domainError}`);
      continue;
    }

    const numericEntries = extractNumericEntries(suggestion.rationale_metrics);
    if (numericEntries.length === 0) {
      rejectedCount += 1;
      rejectionReasons.push(`${suggestion.suggestion_type}: missing_numeric_rationale_metrics`);
      continue;
    }

    let ungroundedReason: string | null = null;
    for (const { key, value } of numericEntries) {
      const known = grounded.knownMetrics.get(key);
      if (known !== undefined) {
        if (!isCloseToKnownMetric(key, value, known)) {
          ungroundedReason = `metric_mismatch(${key}=${value}, expected=${known})`;
          break;
        }
      } else if (!isNumberGrounded(value, grounded)) {
        ungroundedReason = `ungrounded_metric(${key}=${value})`;
        break;
      }
    }

    if (ungroundedReason) {
      rejectedCount += 1;
      rejectionReasons.push(`${suggestion.suggestion_type}: ${ungroundedReason}`);
      continue;
    }

    seenTypes.add(suggestion.suggestion_type);
    validSuggestions.push(suggestion);
    if (validSuggestions.length >= 3) {
      break;
    }
  }

  return {
    validSuggestions,
    rejectedCount,
    rejectionReasons,
  };
}
