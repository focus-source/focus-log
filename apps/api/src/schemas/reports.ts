import { z } from '@hono/zod-openapi';
import {
  AppBlockRuleSchema,
  BreakSessionSchema,
  CoachingSuggestionSchema,
  DailyFocusRollupSchema,
  FocusWindowSchema,
  InterruptionLogSchema,
  IsoDateSchema,
  IsoDateTimeSchema,
  OpenLoopSchema,
} from './entities.js';
import { BlockRuleModeSchema, BlockRulePlatformSchema, OpenLoopStatusSchema } from './enums.js';

export const BlockRuleCreateRequestSchema = z
  .object({
    id: z.string().min(1).optional(),
    label: z.string().min(1).max(120),
    platform: BlockRulePlatformSchema,
    platform_app_tokens: z.array(z.string()).default([]),
    mode: BlockRuleModeSchema,
    starts_at: IsoDateTimeSchema.nullable().optional(),
    ends_at: IsoDateTimeSchema.nullable().optional(),
    keep_active_on_break: z.boolean().default(false),
    active: z.boolean().default(true),
  })
  .openapi('BlockRuleCreateRequest');

export const BlockRulePatchRequestSchema = z
  .object({
    label: z.string().min(1).max(120).optional(),
    platform: BlockRulePlatformSchema.optional(),
    platform_app_tokens: z.array(z.string()).optional(),
    mode: BlockRuleModeSchema.optional(),
    starts_at: IsoDateTimeSchema.nullable().optional(),
    ends_at: IsoDateTimeSchema.nullable().optional(),
    keep_active_on_break: z.boolean().optional(),
    shield_attempts_count: z.number().int().min(0).optional(),
    active: z.boolean().optional(),
  })
  .openapi('BlockRulePatchRequest');

export const BlockRulesListResponseSchema = z
  .object({
    items: z.array(AppBlockRuleSchema),
  })
  .openapi('BlockRulesListResponse');

export const OpenLoopsQuerySchema = z.object({
  status: OpenLoopStatusSchema.optional(),
});

export const OpenLoopPatchRequestSchema = z
  .object({
    status: OpenLoopStatusSchema.optional(),
    title: z.string().min(1).max(200).optional(),
    due_hint: z.string().max(80).nullable().optional(),
    scheduled_window_id: z.string().nullable().optional(),
  })
  .openapi('OpenLoopPatchRequest');

export const OpenLoopsListResponseSchema = z
  .object({
    items: z.array(OpenLoopSchema),
  })
  .openapi('OpenLoopsListResponse');

export const AudioUploadResponseSchema = z
  .object({
    interruption_log_id: z.string(),
    audio_r2_key: z.string(),
    bytes_written: z.number().int().positive(),
    content_type: z.string(),
  })
  .openapi('AudioUploadResponse');

export const EnrichInterruptionResponseSchema = z
  .object({
    interruption_log: InterruptionLogSchema,
    open_loops: z.array(OpenLoopSchema),
  })
  .openapi('EnrichInterruptionResponse');

export const ReportRangeQuerySchema = z.object({
  range: z.enum(['7d', '30d', '90d']).default('7d'),
});

export const LoadEnergyDrainBucketSchema = z
  .object({
    cognitive_load: z.string(),
    energy_level: z.string(),
    windows_count: z.number().int().min(0),
    completed_count: z.number().int().min(0),
    completion_rate: z.number().min(0).max(1),
    avg_focus_sec: z.number().min(0),
    drain_counts: z.record(z.string(), z.number().int().min(0)),
  })
  .openapi('LoadEnergyDrainBucket');

export const ShieldComparisonSchema = z
  .object({
    shielded_windows: z.number().int().min(0),
    shielded_completion_rate: z.number().min(0).max(1),
    unshielded_windows: z.number().int().min(0),
    unshielded_completion_rate: z.number().min(0).max(1),
  })
  .openapi('ShieldComparison');

export const ReportSummaryResponseSchema = z
  .object({
    range: z.enum(['7d', '30d', '90d']),
    from_date: IsoDateSchema,
    to_date: IsoDateSchema,
    planned_focus_minutes: z.number().min(0),
    actual_focus_minutes: z.number().min(0),
    net_focus_minutes: z.number().min(0),
    windows_started: z.number().int().min(0),
    windows_completed: z.number().int().min(0),
    windows_ended_early: z.number().int().min(0),
    completion_rate: z.number().min(0).max(1),
    early_exit_rate: z.number().min(0).max(1),
    interruptions_count: z.number().int().min(0),
    avg_interruption_sec: z.number().min(0),
    session_resume_rate: z.number().min(0).max(1),
    breaks_suggested: z.number().int().min(0),
    breaks_completed: z.number().int().min(0),
    break_completion_rate: z.number().min(0).max(1),
    shield_attempts_count: z.number().int().min(0),
    category_counts: z.record(z.string(), z.number().int().min(0)),
    hourly_heatmap: z.record(z.string(), z.number().int().min(0)),
    weekday_heatmap: z.record(z.string(), z.number().int().min(0)),
    load_energy_breakdown: z.array(LoadEnergyDrainBucketSchema),
    shield_comparison: ShieldComparisonSchema,
    daily_rollups: z.array(DailyFocusRollupSchema),
  })
  .openapi('ReportSummaryResponse');

export const ReportExportQuerySchema = z.object({
  format: z.enum(['csv', 'json']).default('json'),
  from: IsoDateSchema.optional(),
  to: IsoDateSchema.optional(),
});

export const ReportExportJsonResponseSchema = z
  .object({
    from_date: IsoDateSchema,
    to_date: IsoDateSchema,
    exported_at: IsoDateTimeSchema,
    focus_windows: z.array(FocusWindowSchema),
    interruption_logs: z.array(InterruptionLogSchema),
    open_loops: z.array(OpenLoopSchema),
    break_sessions: z.array(BreakSessionSchema),
    daily_rollups: z.array(DailyFocusRollupSchema),
  })
  .openapi('ReportExportJsonResponse');

export const CoachingSuggestionsListResponseSchema = z
  .object({
    items: z.array(CoachingSuggestionSchema),
  })
  .openapi('CoachingSuggestionsListResponse');

export const CoachingDecisionRequestSchema = z
  .object({
    decision: z.enum(['applied', 'dismissed']),
  })
  .openapi('CoachingDecisionRequest');

export const CoachingDecisionResponseSchema = z
  .object({
    suggestion: CoachingSuggestionSchema,
    applied_rule: AppBlockRuleSchema.nullable(),
  })
  .openapi('CoachingDecisionResponse');
