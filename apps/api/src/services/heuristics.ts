export type HeuristicCognitiveLoad = 'deep_creative' | 'analytical' | 'routine_admin';
export type HeuristicEnergyLevel = 'low' | 'medium' | 'high';
export type HeuristicDrainRating = 'low' | 'medium' | 'high';
export type HeuristicCategory =
  | 'call_meeting'
  | 'message_email'
  | 'person_walkup'
  | 'internal_urge'
  | 'other';

export interface ProposeWindowInput {
  raw_task_input: string;
  energy_level: HeuristicEnergyLevel;
  available_window_sec?: number | null;
  upcoming_calendar_conflicts?: Array<{ title: string; starts_at: string; ends_at: string }>;
  rhythm_context?: {
    recent_avg_focus_sec_for_load?: number | null;
    recent_completion_rate?: number | null;
    typical_drain_for_load?: HeuristicDrainRating | null;
  };
}

export interface ProposeWindowOutput {
  session_objective: string;
  cognitive_load: HeuristicCognitiveLoad;
  suggested_focus_sec: number;
  suggested_break_sec: number;
  rationale: string;
  conflict_warning: string | null;
}

const LOAD_BASE_FOCUS_SEC: Record<HeuristicCognitiveLoad, number> = {
  deep_creative: 2700,
  analytical: 2400,
  routine_admin: 1500,
};

const ENERGY_SCALE: Record<HeuristicEnergyLevel, number> = {
  low: 0.75,
  medium: 1.0,
  high: 1.15,
};

function clampInt(val: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, Math.round(val)));
}

function roundToFiveMinutes(sec: number): number {
  return Math.round(sec / 300) * 300;
}

export function inferCognitiveLoad(rawTask: string): HeuristicCognitiveLoad {
  const lower = rawTask.toLowerCase();
  if (
    /\b(write|draft|design|spec|architect|create|brainstorm|essay|prototype|compose|roadmap)\b/.test(
      lower,
    )
  ) {
    return 'deep_creative';
  }
  if (
    /\b(debug|review|analyze|benchmark|query|audit|model|refactor|research|math|test|investigate)\b/.test(
      lower,
    )
  ) {
    return 'analytical';
  }
  return 'routine_admin';
}

export function proposeWindowDeterministic(input: ProposeWindowInput): ProposeWindowOutput {
  const load = inferCognitiveLoad(input.raw_task_input);
  const baseSec = input.rhythm_context?.recent_avg_focus_sec_for_load ?? LOAD_BASE_FOCUS_SEC[load];
  let focusSec = roundToFiveMinutes(baseSec * ENERGY_SCALE[input.energy_level]);

  if (
    input.rhythm_context?.recent_completion_rate !== undefined &&
    input.rhythm_context?.recent_completion_rate !== null &&
    input.rhythm_context.recent_completion_rate < 0.6
  ) {
    focusSec = roundToFiveMinutes(focusSec * 0.85);
  }

  if (input.available_window_sec && input.available_window_sec >= 300) {
    focusSec = Math.min(focusSec, input.available_window_sec);
  }
  focusSec = clampInt(focusSec, 300, 7200);

  let breakSec = focusSec >= 2700 ? 600 : focusSec >= 1800 ? 420 : 300;
  if (input.energy_level === 'low' || input.rhythm_context?.typical_drain_for_load === 'high') {
    breakSec = Math.min(1800, breakSec + 180);
  }
  breakSec = clampInt(breakSec, 180, 1800);

  const trimmed = input.raw_task_input.trim().replace(/\s+/g, ' ');
  const objective = trimmed.length > 136 ? `${trimmed.slice(0, 133)}...` : trimmed;

  const firstConflict = input.upcoming_calendar_conflicts?.[0];
  const conflictWarning = firstConflict
    ? `Overlaps with "${firstConflict.title}" starting at ${firstConflict.starts_at}.`
    : null;

  const loadLabel =
    load === 'deep_creative'
      ? 'Deep / Creative'
      : load === 'analytical'
        ? 'Analytical'
        : 'Routine / Admin';

  return {
    session_objective: objective.length >= 3 ? objective : 'Complete focused work block',
    cognitive_load: load,
    suggested_focus_sec: focusSec,
    suggested_break_sec: breakSec,
    rationale: `Sized as a ${Math.round(focusSec / 60)}m ${loadLabel} experiment with ${Math.round(breakSec / 60)}m recovery based on ${input.energy_level} energy.`,
    conflict_warning: conflictWarning,
  };
}

export interface BreakPlanInput {
  cognitive_load: HeuristicCognitiveLoad;
  actual_focus_sec: number;
  drain_rating: HeuristicDrainRating | null;
  interruption_count: number;
  proposed_break_sec: number;
  keep_blocklist_active_on_break: boolean;
}

export interface BreakPlanOutput {
  break_sec: number;
  reset_prompts: Array<{
    label: string;
    duration_sec: number;
    type: 'movement' | 'outdoor_or_view' | 'hydration_or_nutrition' | 'breathing_or_rest';
  }>;
  anti_scroll_nudge: string;
  recommend_longer_recovery: boolean;
}

export function buildBreakPlanDeterministic(input: BreakPlanInput): BreakPlanOutput {
  const highLoadOrDrain =
    input.drain_rating === 'high' ||
    (input.cognitive_load === 'deep_creative' && input.actual_focus_sec >= 2400) ||
    input.interruption_count >= 3;

  const baseBreak = clampInt(input.proposed_break_sec, 180, 1800);
  const breakSec = highLoadOrDrain ? clampInt(Math.max(baseBreak, 600), 180, 1800) : baseBreak;

  const prompts: BreakPlanOutput['reset_prompts'] = [
    {
      label: 'Step outside or look 20+ feet out a window to rest your eyes',
      duration_sec: clampInt(Math.round(breakSec * 0.4), 60, 1200),
      type: 'outdoor_or_view',
    },
    {
      label: 'Drink a full glass of water and stretch neck and shoulders',
      duration_sec: clampInt(Math.round(breakSec * 0.35), 60, 1200),
      type: 'hydration_or_nutrition',
    },
    {
      label: 'Slow physiological sigh breathing away from screens',
      duration_sec: clampInt(Math.round(breakSec * 0.25), 60, 1200),
      type: 'breathing_or_rest',
    },
  ];

  const nudge = input.keep_blocklist_active_on_break
    ? 'Feed apps stay shielded so your directed attention can genuinely recover.'
    : 'Shields lifted for your break — avoid feed scrolling ("hard fascination") so attention actually restores.';

  return {
    break_sec: breakSec,
    reset_prompts: prompts,
    anti_scroll_nudge: nudge,
    recommend_longer_recovery: highLoadOrDrain,
  };
}

export interface InterruptionEnrichInput {
  transcript: string;
  task_title: string;
  session_objective?: string | null;
  remaining_focus_sec: number;
  interruption_elapsed_sec: number;
}

export interface InterruptionEnrichOutput {
  ai_category: HeuristicCategory;
  ai_summary: string;
  ai_extracted_todos: Array<{ title: string; due_hint: string | null }>;
  ai_reentry_brief: string;
}

export function parseInterruptionDeterministic(
  input: InterruptionEnrichInput,
): InterruptionEnrichOutput {
  const text = input.transcript.trim().replace(/\s+/g, ' ');
  const lower = text.toLowerCase();

  let category: HeuristicCategory = 'other';
  if (/\b(call|called|phone|zoom|meet|meeting|huddle|sync)\b/.test(lower)) {
    category = 'call_meeting';
  } else if (/\b(slack|teams|email|mail|text|dm|message|ping|discord)\b/.test(lower)) {
    category = 'message_email';
  } else if (/\b(walked|desk|stopped by|colleague|person|door|tap|asked me)\b/.test(lower)) {
    category = 'person_walkup';
  } else if (/\b(thought|remembered|urge|check|idea|distracted|myself)\b/.test(lower)) {
    category = 'internal_urge';
  }

  const todos: Array<{ title: string; due_hint: string | null }> = [];
  const actionMatch = text.match(
    /(?:need to|have to|should|todo|follow up(?: to)?|send|reply to|check)\s+([^.;!\n]+)/i,
  );
  if (actionMatch && actionMatch[0]) {
    const rawTodo = actionMatch[0].trim();
    const cleaned = rawTodo.charAt(0).toUpperCase() + rawTodo.slice(1);
    todos.push({
      title: cleaned.length > 136 ? `${cleaned.slice(0, 133)}...` : cleaned,
      due_hint: /\btoday|later|eod\b/i.test(text) ? 'later today' : null,
    });
  }

  const summary = text.length > 236 ? `${text.slice(0, 233)}...` : text || 'Logged interruption';
  const remMin = Math.max(1, Math.round(input.remaining_focus_sec / 60));
  const goal = input.session_objective || input.task_title;
  const trimmedGoal = goal.length > 90 ? `${goal.slice(0, 87)}...` : goal;
  const todoNote = todos[0] ? ` Saved follow-up: "${todos[0].title}".` : '';
  const reentryBrief = `Resume "${trimmedGoal}" (${remMin}m left).${todoNote}`.slice(0, 280);

  return {
    ai_category: category,
    ai_summary: summary.length >= 3 ? summary : 'Interruption recorded',
    ai_extracted_todos: todos,
    ai_reentry_brief: reentryBrief,
  };
}
