import { z } from '@hono/zod-openapi';
import { ExtractedTodoItemSchema, IsoDateSchema, IsoDateTimeSchema } from './entities.js';
import {
  CognitiveLoadSchema,
  DrainRatingSchema,
  EnergyLevelSchema,
  InterruptionCategorySchema,
  ResetPromptTypeSchema,
  SuggestionTypeSchema,
} from './enums.js';

export const CalendarConflictItemSchema = z
  .object({
    title: z.string().min(1).max(160),
    starts_at: IsoDateTimeSchema,
    ends_at: IsoDateTimeSchema,
  })
  .openapi('CalendarConflictItem');

export const ProposeWindowRequestSchema = z
  .object({
    raw_task_input: z.string().min(1).max(500),
    energy_level: EnergyLevelSchema,
    available_window_sec: z.number().int().min(300).max(28800).nullable().optional(),
    upcoming_calendar_conflicts: z.array(CalendarConflictItemSchema).max(10).optional(),
    rhythm_context: z
      .object({
        recent_avg_focus_sec_for_load: z.number().int().min(300).max(7200).nullable().optional(),
        recent_completion_rate: z.number().min(0).max(1).nullable().optional(),
        typical_drain_for_load: DrainRatingSchema.nullable().optional(),
      })
      .optional(),
  })
  .openapi('ProposeWindowRequest');

export const FocusWindowProposalSchema = z
  .object({
    session_objective: z.string().min(3).max(140),
    cognitive_load: CognitiveLoadSchema,
    suggested_focus_sec: z.number().int().min(300).max(7200),
    suggested_break_sec: z.number().int().min(180).max(1800),
    rationale: z.string().max(260),
    conflict_warning: z.string().max(200).nullable(),
  })
  .openapi('FocusWindowProposal');

export const EnrichInterruptionRequestSchema = z
  .object({
    transcript: z.string().min(1).max(4000).optional(),
    remaining_focus_sec: z.number().int().min(0).max(14400).default(1200),
    interruption_elapsed_sec: z.number().int().min(0).max(14400).default(30),
  })
  .openapi('EnrichInterruptionRequest');

export const InterruptionParseAndReentrySchema = z
  .object({
    ai_category: InterruptionCategorySchema,
    ai_summary: z.string().min(3).max(240),
    ai_extracted_todos: z.array(ExtractedTodoItemSchema).max(5),
    ai_reentry_brief: z.string().min(5).max(280),
  })
  .openapi('InterruptionParseAndReentry');

export const BreakPlanRequestSchema = z
  .object({
    cognitive_load: CognitiveLoadSchema,
    actual_focus_sec: z.number().int().min(0).max(14400),
    drain_rating: DrainRatingSchema.nullable().optional(),
    interruption_count: z.number().int().min(0).max(100),
    time_of_day_local: z.string().max(32).optional(),
    proposed_break_sec: z.number().int().min(180).max(1800),
    keep_blocklist_active_on_break: z.boolean().default(false),
  })
  .openapi('BreakPlanRequest');

export const ResetPromptSchema = z
  .object({
    label: z.string().min(3).max(120),
    duration_sec: z.number().int().min(60).max(1200),
    type: ResetPromptTypeSchema,
  })
  .openapi('ResetPrompt');

export const RestorativeBreakPlanSchema = z
  .object({
    break_sec: z.number().int().min(180).max(1800),
    reset_prompts: z.array(ResetPromptSchema).min(2).max(3),
    anti_scroll_nudge: z.string().min(5).max(200),
    recommend_longer_recovery: z.boolean(),
  })
  .openapi('RestorativeBreakPlan');

export const EffectivenessCoachingSuggestionItemSchema = z
  .object({
    suggestion_type: SuggestionTypeSchema,
    title: z.string().min(5).max(140),
    description: z.string().min(10).max(320),
    rationale_metrics: z.record(z.string(), z.unknown()),
    recommended_action: z.record(z.string(), z.unknown()),
  })
  .openapi('EffectivenessCoachingSuggestionItem');

export const EffectivenessCoachingResponseSchema = z
  .object({
    period_start: IsoDateSchema,
    period_end: IsoDateSchema,
    summary_headline: z.string().min(5).max(220),
    suggestions: z.array(EffectivenessCoachingSuggestionItemSchema).max(3),
  })
  .openapi('EffectivenessCoachingResponse');
