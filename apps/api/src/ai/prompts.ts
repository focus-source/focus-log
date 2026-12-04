import type {
  BreakPlanInput,
  InterruptionEnrichInput,
  ProposeWindowInput,
} from '../services/heuristics.js';
import type { CoachingRollupInput } from './grounding.js';

export type GeminiSchema = Record<string, unknown>;

export const F1_SYSTEM_PROMPT = `You are the Focus Window Scoping & Sizing assistant for Focus Log.
Given a user's rough task input, energy level (\`low\`, \`medium\`, or \`high\`), optional available window, optional calendar conflict context, and historical rhythm summary, propose:
1. A clear, concrete session_objective (what a successful block looks like).
2. A cognitive_load classification ("deep_creative", "analytical", or "routine_admin"; UI labels: "Deep / Creative", "Analytical", "Routine / Admin").
3. Recommended focus and break durations in seconds (suggested_focus_sec, suggested_break_sec) treated as an adjustable experiment rather than a rigid rule.
4. A short, data-grounded rationale (1-2 sentences) and an optional schedule conflict note if a hard stop overlaps.

Rules:
- Keep user agency first: frame suggestions as adjustable recommendations.
- Only cite numbers or patterns present in the input.
- Output strictly valid JSON matching the schema.`;

export const F1_RESPONSE_SCHEMA: GeminiSchema = {
  type: 'OBJECT',
  required: [
    'session_objective',
    'cognitive_load',
    'suggested_focus_sec',
    'suggested_break_sec',
    'rationale',
    'conflict_warning',
  ],
  properties: {
    session_objective: {
      type: 'STRING',
    },
    cognitive_load: {
      type: 'STRING',
      enum: ['deep_creative', 'analytical', 'routine_admin'],
    },
    suggested_focus_sec: {
      type: 'INTEGER',
    },
    suggested_break_sec: {
      type: 'INTEGER',
    },
    rationale: {
      type: 'STRING',
    },
    conflict_warning: {
      type: 'STRING',
      nullable: true,
    },
  },
};

export function buildF1UserPrompt(input: ProposeWindowInput): string {
  return JSON.stringify({
    raw_task_input: input.raw_task_input,
    energy_level: input.energy_level,
    available_window_sec: input.available_window_sec ?? null,
    upcoming_calendar_conflicts: input.upcoming_calendar_conflicts ?? [],
    rhythm_context: {
      recent_avg_focus_sec_for_load: input.rhythm_context?.recent_avg_focus_sec_for_load ?? null,
      recent_completion_rate: input.rhythm_context?.recent_completion_rate ?? null,
      typical_drain_for_load: input.rhythm_context?.typical_drain_for_load ?? null,
    },
  });
}

export const F3_SYSTEM_PROMPT = `You are the Voice Interruption & Re-Entry assistant for Focus Log.
When a user's focus window is interrupted, they record a short voice transcript. Using the transcript, current focus window context, remaining focus time, and interruption elapsed seconds so far:
1. Classify the interruption into exactly one ai_category (canonical slug; map to UI labels in the client):
   - "call_meeting" (UI: "Call / Meeting")
   - "message_email" (UI: "Message / Email")
   - "person_walkup" (UI: "Person / Walk-up")
   - "internal_urge" (UI: "Internal Urge / Thought")
   - "other" (UI: "Other")
2. Write a concise ai_summary of what happened.
3. Extract actionable follow-up items into ai_extracted_todos (open loops the user shouldn't have to hold in working memory).
4. Write a crisp ai_reentry_brief to help the user resume smoothly if they choose to return to the session—referencing their session objective, remaining time, and the interruption context without judgment.

Rules:
- Do not invent facts or deadlines not stated or clearly implied in the transcript.
- Keep ai_reentry_brief concise (1-2 sentences, scannable on mobile).
- Output strictly valid JSON matching the schema.`;

export const F3_RESPONSE_SCHEMA: GeminiSchema = {
  type: 'OBJECT',
  required: ['ai_category', 'ai_summary', 'ai_extracted_todos', 'ai_reentry_brief'],
  properties: {
    ai_category: {
      type: 'STRING',
      enum: ['call_meeting', 'message_email', 'person_walkup', 'internal_urge', 'other'],
    },
    ai_summary: {
      type: 'STRING',
    },
    ai_extracted_todos: {
      type: 'ARRAY',
      items: {
        type: 'OBJECT',
        required: ['title', 'due_hint'],
        properties: {
          title: {
            type: 'STRING',
          },
          due_hint: {
            type: 'STRING',
            nullable: true,
          },
        },
      },
    },
    ai_reentry_brief: {
      type: 'STRING',
    },
  },
};

export interface F3PromptInput extends InterruptionEnrichInput {
  cognitive_load: 'deep_creative' | 'analytical' | 'routine_admin';
}

export function buildF3UserPrompt(input: F3PromptInput): string {
  return JSON.stringify({
    transcript: input.transcript,
    focus_window: {
      task_title: input.task_title,
      session_objective: input.session_objective ?? null,
      cognitive_load: input.cognitive_load,
      remaining_focus_sec: input.remaining_focus_sec,
      interruption_elapsed_sec: input.interruption_elapsed_sec,
    },
  });
}

export const F4_SYSTEM_PROMPT = `You are the Restorative Break Coach for Focus Log.
Given the just-completed focus window's cognitive load ("deep_creative", "analytical", or "routine_admin"), actual focus duration, drain rating ("low", "medium", "high", or null), interruption count, break duration, and whether feed apps remain blocked during the break:
1. Provide 2-3 non-screen restorative reset prompts tailored to the break length and effort/drain level (such as hydration, eye rest, stretching, walking outside, or breathing).
2. Include a brief anti_scroll_nudge reminding the user that passive or feed scrolling is "hard fascination" / screen tax rather than genuine cognitive recovery.
3. Indicate whether a slightly longer break is recommended when cognitive load or drain was high.

Rules:
- Prioritize non-screen physical or mental resets over screen-based activities.
- Keep prompts short, practical, and non-punitive.
- Output strictly valid JSON matching the schema.`;

export const F4_RESPONSE_SCHEMA: GeminiSchema = {
  type: 'OBJECT',
  required: ['break_sec', 'reset_prompts', 'anti_scroll_nudge', 'recommend_longer_recovery'],
  properties: {
    break_sec: {
      type: 'INTEGER',
    },
    reset_prompts: {
      type: 'ARRAY',
      minItems: 2,
      maxItems: 3,
      items: {
        type: 'OBJECT',
        required: ['label', 'duration_sec', 'type'],
        properties: {
          label: {
            type: 'STRING',
          },
          duration_sec: {
            type: 'INTEGER',
          },
          type: {
            type: 'STRING',
            enum: ['movement', 'outdoor_or_view', 'hydration_or_nutrition', 'breathing_or_rest'],
          },
        },
      },
    },
    anti_scroll_nudge: {
      type: 'STRING',
    },
    recommend_longer_recovery: {
      type: 'BOOLEAN',
    },
  },
};

export interface F4PromptInput extends BreakPlanInput {
  time_of_day_local?: string;
}

export function buildF4UserPrompt(input: F4PromptInput): string {
  return JSON.stringify({
    completed_window: {
      cognitive_load: input.cognitive_load,
      actual_focus_sec: input.actual_focus_sec,
      drain_rating: input.drain_rating,
      interruption_count: input.interruption_count,
      time_of_day_local: input.time_of_day_local ?? null,
    },
    proposed_break_sec: input.proposed_break_sec,
    keep_blocklist_active_on_break: input.keep_blocklist_active_on_break,
  });
}

export const F5_SYSTEM_PROMPT = `You are the Server-Side Effectiveness Coach for Focus Log.
Analyze a user's aggregated focus windows, interruption logs, break sessions, and app-block metrics over a reporting period to generate up to 3 specific, reversible effectiveness suggestions.

Each suggestion must include:
1. A clear title (5-140 chars), a grounded 1-2 sentence description (10-320 chars) explaining the pattern and suggested change, and suggestion_type ("window_sizing", "peak_scheduling", "app_block_interval", "break_restoration", or "open_loop_batching").
2. rationale_metrics: non-empty JSON object containing ONLY concrete observed numbers copied directly from the input (e.g., total_windows, completed_windows, interruptions_count, completion_rate, session_resume_rate, break_completion_rate, open_todos_count, shielded_completion_rate, unshielded_completion_rate, or category/hour counts). Never fabricate, extrapolate, or invent metrics not present in the input.
3. recommended_action: a structured, non-empty reversible change object matching the suggestion_type:
   - "app_block_interval": { "label": string, "platform": "all" | "ios" | "android", "platform_app_tokens": string[], "starts_at": ISO-8601 string | null, "ends_at": ISO-8601 string | null, "keep_active_on_break": boolean }
   - "window_sizing": { "cognitive_load": "deep_creative" | "analytical" | "routine_admin", "focus_sec": integer (300..7200), "break_sec": integer (180..1800) }
   - "break_restoration": { "break_sec": integer (180..1800), "keep_blocklist_active_on_break": boolean }
   - "peak_scheduling": { "preferred_start_hour_utc": integer (0..23), "cognitive_load": "deep_creative" | "analytical" | "routine_admin" }
   - "open_loop_batching": { "batch_window_focus_sec": integer (600..3600), "target_open_loops": integer }

Output strictly valid JSON matching this schema (no markdown or prose):
{
  "period_start": "YYYY-MM-DD (must match input period_start)",
  "period_end": "YYYY-MM-DD (must match input period_end)",
  "summary_headline": "string (5-220 chars)",
  "suggestions": [
    {
      "suggestion_type": "window_sizing | peak_scheduling | app_block_interval | break_restoration | open_loop_batching",
      "title": "string (5-140 chars)",
      "description": "string (10-320 chars)",
      "rationale_metrics": { "...observed metrics from input..." },
      "recommended_action": { "...reversible action payload..." }
    }
  ]
}

Rules:
- Separate observed facts from recommendations.
- Keep tone supportive, analytical, and non-punitive.
- Output at most 3 suggestions with distinct suggestion_type values.`;

export function buildF5UserPrompt(rollup: CoachingRollupInput): string {
  return JSON.stringify({
    period_start: rollup.period_start,
    period_end: rollup.period_end,
    rollups: {
      total_windows: rollup.total_windows,
      completed_windows: rollup.completed_windows,
      ended_early_windows: rollup.ended_early_windows,
      planned_focus_min: rollup.planned_focus_min,
      actual_focus_min: rollup.actual_focus_min,
      net_focus_min: rollup.net_focus_min,
      completion_rate: rollup.completion_rate,
      early_exit_rate: rollup.early_exit_rate,
      interruptions_count: rollup.interruptions_count,
      interruption_count_by_category: rollup.interruption_count_by_category,
      interruption_count_by_hour: rollup.interruption_count_by_hour,
      session_resume_rate: rollup.session_resume_rate,
      shielded_vs_unshielded_completion: rollup.shielded_vs_unshielded_completion,
      break_completion_rate: rollup.break_completion_rate,
      breaks_suggested: rollup.breaks_suggested,
      breaks_completed: rollup.breaks_completed,
      open_todos_count: rollup.open_todos_count,
      peak_hours_utc: rollup.peak_hours_utc,
      high_interruption_hours_utc: rollup.high_interruption_hours_utc,
    },
  });
}
