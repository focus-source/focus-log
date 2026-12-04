import { z } from '@hono/zod-openapi';
import {
  AuthProviderSchema,
  BlockRuleModeSchema,
  BlockRulePlatformSchema,
  CognitiveLoadSchema,
  DrainRatingSchema,
  EnergyLevelSchema,
  FocusWindowStatusSchema,
  InterruptionCategorySchema,
  OpenLoopStatusSchema,
  PrivacyModeSchema,
  SuggestionStatusSchema,
  SuggestionTypeSchema,
} from './enums.js';

export const IsoDateTimeSchema = z.iso.datetime().openapi({ example: '2026-12-03T04:00:00.000Z' });
export const IsoDateSchema = z.iso.date().openapi({ example: '2026-12-03' });

export const ApiErrorSchema = z
  .object({
    error: z.object({
      code: z.string(),
      message: z.string(),
      details: z.record(z.string(), z.unknown()).optional(),
    }),
  })
  .openapi('ApiError');

export const HealthResponseSchema = z
  .object({
    status: z.literal('ok'),
    timestamp: IsoDateTimeSchema,
  })
  .openapi('HealthResponse');

export const UserSchema = z
  .object({
    id: z.string(),
    email: z.string().nullable(),
    display_name: z.string().nullable(),
    created_at: IsoDateTimeSchema,
    updated_at: IsoDateTimeSchema,
  })
  .openapi('User');

export const AuthIdentitySchema = z
  .object({
    id: z.string(),
    user_id: z.string(),
    provider: AuthProviderSchema,
    provider_subject: z.string(),
    provider_email: z.string().nullable(),
    created_at: IsoDateTimeSchema,
  })
  .openapi('AuthIdentity');

export const PeakFocusWindowSchema = z
  .object({
    start_hour_utc: z.number().int().min(0).max(23),
    end_hour_utc: z.number().int().min(0).max(23),
    completion_rate: z.number().min(0).max(1),
    sample_count: z.number().int().min(0),
  })
  .openapi('PeakFocusWindow');

export const PreferredBlockDurationSchema = z
  .object({
    focus_sec: z.number().int().min(300).max(7200),
    break_sec: z.number().int().min(180).max(1800),
  })
  .openapi('PreferredBlockDuration');

export const UserRhythmProfileSchema = z
  .object({
    user_id: z.string(),
    peak_focus_windows: z.array(PeakFocusWindowSchema),
    high_interruption_hours: z.array(z.number().int().min(0).max(23)),
    preferred_block_by_load: z.record(z.string(), PreferredBlockDurationSchema),
    default_blocklist_id: z.string().nullable(),
    privacy_mode: PrivacyModeSchema,
    audio_retention_days: z.number().int().min(1).max(90),
    updated_at: IsoDateTimeSchema,
  })
  .openapi('UserRhythmProfile');

export const AppBlockRuleSchema = z
  .object({
    id: z.string().min(1),
    user_id: z.string().optional(),
    label: z.string().min(1).max(120),
    platform: BlockRulePlatformSchema,
    platform_app_tokens: z.array(z.string()),
    mode: BlockRuleModeSchema,
    starts_at: IsoDateTimeSchema.nullable().default(null),
    ends_at: IsoDateTimeSchema.nullable().default(null),
    keep_active_on_break: z.boolean().default(false),
    shield_attempts_count: z.number().int().min(0).default(0),
    active: z.boolean().default(true),
    created_at: IsoDateTimeSchema,
    updated_at: IsoDateTimeSchema,
    deleted_at: IsoDateTimeSchema.nullable().default(null),
  })
  .openapi('AppBlockRule');

export const ExtractedTodoItemSchema = z
  .object({
    title: z.string().min(2).max(140),
    due_hint: z.string().max(80).nullable(),
  })
  .openapi('ExtractedTodoItem');

export const FocusWindowSchema = z
  .object({
    id: z.string().min(1),
    user_id: z.string().optional(),
    task_title: z.string().min(1).max(240),
    reentry_anchor: z.string().max(240).nullable().default(null),
    cognitive_load: CognitiveLoadSchema,
    energy_level: EnergyLevelSchema,
    suggested_focus_sec: z.number().int().min(60).max(14400),
    suggested_break_sec: z.number().int().min(60).max(3600).default(300),
    actual_focus_sec: z.number().int().min(0).default(0),
    blocklist_enabled: z.boolean().default(false),
    selected_app_rule_ids: z.array(z.string()).default([]),
    status: FocusWindowStatusSchema.default('in_progress'),
    drain_rating: DrainRatingSchema.nullable().default(null),
    started_at: IsoDateTimeSchema,
    ended_at: IsoDateTimeSchema.nullable().default(null),
    ai_suggested_objective: z.string().max(240).nullable().default(null),
    ai_suggested_focus_sec: z.number().int().min(60).max(14400).nullable().default(null),
    ai_suggested_break_sec: z.number().int().min(60).max(3600).nullable().default(null),
    conflict_warning_shown: z.boolean().default(false),
    synced_at: IsoDateTimeSchema.nullable().optional(),
    updated_at: IsoDateTimeSchema,
    deleted_at: IsoDateTimeSchema.nullable().default(null),
  })
  .openapi('FocusWindow');

export const InterruptionLogSchema = z
  .object({
    id: z.string().min(1),
    focus_window_id: z.string().min(1),
    user_id: z.string().optional(),
    audio_r2_key: z.string().nullable().default(null),
    transcript: z.string().max(4000).nullable().default(null),
    category: InterruptionCategorySchema.nullable().default(null),
    duration_sec: z.number().int().min(0).default(0),
    resumed_session: z.boolean().default(false),
    created_at: IsoDateTimeSchema,
    ai_category: InterruptionCategorySchema.nullable().default(null),
    ai_summary: z.string().max(500).nullable().default(null),
    ai_extracted_todos: z.array(ExtractedTodoItemSchema).default([]),
    ai_reentry_brief: z.string().max(500).nullable().default(null),
    synced_at: IsoDateTimeSchema.nullable().optional(),
    updated_at: IsoDateTimeSchema,
    deleted_at: IsoDateTimeSchema.nullable().default(null),
  })
  .openapi('InterruptionLog');

export const OpenLoopSchema = z
  .object({
    id: z.string().min(1),
    user_id: z.string().optional(),
    interruption_log_id: z.string().min(1),
    focus_window_id: z.string().min(1),
    title: z.string().min(1).max(200),
    due_hint: z.string().max(80).nullable().default(null),
    status: OpenLoopStatusSchema.default('open'),
    scheduled_window_id: z.string().nullable().default(null),
    created_at: IsoDateTimeSchema,
    updated_at: IsoDateTimeSchema,
    deleted_at: IsoDateTimeSchema.nullable().default(null),
  })
  .openapi('OpenLoop');

export const BreakSessionSchema = z
  .object({
    id: z.string().min(1),
    focus_window_id: z.string().min(1),
    user_id: z.string().optional(),
    suggested_sec: z.number().int().min(60).max(3600),
    actual_sec: z.number().int().min(0).default(0),
    prompt_selected: z.string().max(200).nullable().default(null),
    completed: z.boolean().default(false),
    started_at: IsoDateTimeSchema,
    ended_at: IsoDateTimeSchema.nullable().default(null),
    synced_at: IsoDateTimeSchema.nullable().optional(),
    updated_at: IsoDateTimeSchema,
    deleted_at: IsoDateTimeSchema.nullable().default(null),
  })
  .openapi('BreakSession');

export const CoachingSuggestionSchema = z
  .object({
    id: z.string(),
    user_id: z.string(),
    period_start: IsoDateSchema,
    period_end: IsoDateSchema,
    suggestion_type: SuggestionTypeSchema,
    title: z.string(),
    description: z.string(),
    rationale_metrics: z.record(z.string(), z.unknown()),
    recommended_action: z.record(z.string(), z.unknown()),
    status: SuggestionStatusSchema,
    created_at: IsoDateTimeSchema,
    updated_at: IsoDateTimeSchema,
  })
  .openapi('CoachingSuggestion');

export const DailyFocusRollupSchema = z
  .object({
    user_id: z.string(),
    date_utc: IsoDateSchema,
    planned_focus_sec: z.number().int().min(0),
    actual_focus_sec: z.number().int().min(0),
    net_focus_sec: z.number().int().min(0),
    windows_started: z.number().int().min(0),
    windows_completed: z.number().int().min(0),
    windows_ended_early: z.number().int().min(0),
    interruptions_count: z.number().int().min(0),
    interruptions_total_sec: z.number().int().min(0),
    interruptions_resumed: z.number().int().min(0),
    breaks_suggested: z.number().int().min(0),
    breaks_completed: z.number().int().min(0),
    shield_attempts_count: z.number().int().min(0),
    hourly_interruptions: z.record(z.string(), z.number().int().min(0)),
    category_counts: z.record(z.string(), z.number().int().min(0)),
    updated_at: IsoDateTimeSchema,
  })
  .openapi('DailyFocusRollup');
