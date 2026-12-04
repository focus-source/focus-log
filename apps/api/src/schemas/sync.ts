import { z } from '@hono/zod-openapi';
import {
  AppBlockRuleSchema,
  BreakSessionSchema,
  CoachingSuggestionSchema,
  FocusWindowSchema,
  InterruptionLogSchema,
  IsoDateTimeSchema,
  OpenLoopSchema,
} from './entities.js';

export const SyncBatchRequestSchema = z
  .object({
    last_synced_at: IsoDateTimeSchema.nullable().optional(),
    app_block_rules: z.array(AppBlockRuleSchema).max(200).default([]),
    focus_windows: z.array(FocusWindowSchema).max(200).default([]),
    interruption_logs: z.array(InterruptionLogSchema).max(500).default([]),
    open_loops: z.array(OpenLoopSchema).max(500).default([]),
    break_sessions: z.array(BreakSessionSchema).max(200).default([]),
  })
  .openapi('SyncBatchRequest');

export const SyncBatchResponseSchema = z
  .object({
    synced_at: IsoDateTimeSchema,
    accepted_ids: z.object({
      app_block_rules: z.array(z.string()),
      focus_windows: z.array(z.string()),
      interruption_logs: z.array(z.string()),
      open_loops: z.array(z.string()),
      break_sessions: z.array(z.string()),
    }),
    coaching_suggestions: z.array(CoachingSuggestionSchema),
    server_changes: z.object({
      app_block_rules: z.array(AppBlockRuleSchema),
      focus_windows: z.array(FocusWindowSchema),
      interruption_logs: z.array(InterruptionLogSchema),
      open_loops: z.array(OpenLoopSchema),
      break_sessions: z.array(BreakSessionSchema),
    }),
  })
  .openapi('SyncBatchResponse');
