import type { z } from '@hono/zod-openapi';
import type {
  AppBlockRuleSchema,
  AuthIdentitySchema,
  BreakSessionSchema,
  CoachingSuggestionSchema,
  DailyFocusRollupSchema,
  ExtractedTodoItemSchema,
  FocusWindowSchema,
  InterruptionLogSchema,
  OpenLoopSchema,
  PeakFocusWindowSchema,
  PreferredBlockDurationSchema,
  UserRhythmProfileSchema,
  UserSchema,
} from '../schemas/entities.js';
import { fromSqliteBool, parseJsonColumn } from './errors.js';

export interface DbUserRow {
  id: string;
  email: string | null;
  display_name: string | null;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbAuthIdentityRow {
  id: string;
  user_id: string;
  provider: 'apple' | 'google' | 'email';
  provider_subject: string;
  provider_email: string | null;
  created_at: string;
}

export interface DbUserRhythmProfileRow {
  user_id: string;
  peak_focus_windows_json: string;
  high_interruption_hours_json: string;
  preferred_block_by_load_json: string;
  default_blocklist_id: string | null;
  privacy_mode: 'on_device_only' | 'on_device_preferred' | 'cloud_assisted';
  audio_retention_days: number;
  updated_at: string;
}

export interface DbAppBlockRuleRow {
  id: string;
  user_id: string;
  label: string;
  platform: 'ios' | 'android' | 'all';
  platform_app_tokens_json: string;
  mode: 'focus_window' | 'scheduled_interval';
  starts_at: string | null;
  ends_at: string | null;
  keep_active_on_break: number;
  shield_attempts_count: number;
  active: number;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbFocusWindowRow {
  id: string;
  user_id: string;
  task_title: string;
  reentry_anchor: string | null;
  cognitive_load: 'deep_creative' | 'analytical' | 'routine_admin';
  energy_level: 'low' | 'medium' | 'high';
  suggested_focus_sec: number;
  suggested_break_sec: number;
  actual_focus_sec: number;
  blocklist_enabled: number;
  selected_app_rule_ids_json: string;
  status: 'in_progress' | 'completed' | 'ended_early';
  drain_rating: 'low' | 'medium' | 'high' | null;
  started_at: string;
  ended_at: string | null;
  ai_suggested_objective: string | null;
  ai_suggested_focus_sec: number | null;
  ai_suggested_break_sec: number | null;
  conflict_warning_shown: number;
  synced_at: string | null;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbInterruptionLogRow {
  id: string;
  focus_window_id: string;
  user_id: string;
  audio_r2_key: string | null;
  transcript: string | null;
  category: 'call_meeting' | 'message_email' | 'person_walkup' | 'internal_urge' | 'other' | null;
  duration_sec: number;
  resumed_session: number;
  created_at: string;
  ai_category:
    | 'call_meeting'
    | 'message_email'
    | 'person_walkup'
    | 'internal_urge'
    | 'other'
    | null;
  ai_summary: string | null;
  ai_extracted_todos_json: string;
  ai_reentry_brief: string | null;
  synced_at: string | null;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbOpenLoopRow {
  id: string;
  user_id: string;
  interruption_log_id: string;
  focus_window_id: string;
  title: string;
  due_hint: string | null;
  status: 'open' | 'resolved' | 'scheduled' | 'dismissed';
  scheduled_window_id: string | null;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbBreakSessionRow {
  id: string;
  focus_window_id: string;
  user_id: string;
  suggested_sec: number;
  actual_sec: number;
  prompt_selected: string | null;
  completed: number;
  started_at: string;
  ended_at: string | null;
  synced_at: string | null;
  updated_at: string;
  deleted_at: string | null;
}

export interface DbCoachingSuggestionRow {
  id: string;
  user_id: string;
  period_start: string;
  period_end: string;
  suggestion_type:
    | 'window_sizing'
    | 'peak_scheduling'
    | 'app_block_interval'
    | 'break_restoration'
    | 'open_loop_batching';
  title: string;
  description: string;
  rationale_metrics_json: string;
  recommended_action_json: string;
  status: 'proposed' | 'applied' | 'dismissed';
  created_at: string;
  updated_at: string;
}

export interface DbDailyFocusRollupRow {
  user_id: string;
  date_utc: string;
  planned_focus_sec: number;
  actual_focus_sec: number;
  net_focus_sec: number;
  windows_started: number;
  windows_completed: number;
  windows_ended_early: number;
  interruptions_count: number;
  interruptions_total_sec: number;
  interruptions_resumed: number;
  breaks_suggested: number;
  breaks_completed: number;
  shield_attempts_count: number;
  hourly_interruptions_json: string;
  category_counts_json: string;
  updated_at: string;
}

export function mapUserRow(row: DbUserRow): z.infer<typeof UserSchema> {
  return {
    id: row.id,
    email: row.email,
    display_name: row.display_name,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

export function mapAuthIdentityRow(row: DbAuthIdentityRow): z.infer<typeof AuthIdentitySchema> {
  return {
    id: row.id,
    user_id: row.user_id,
    provider: row.provider,
    provider_subject: row.provider_subject,
    provider_email: row.provider_email,
    created_at: row.created_at,
  };
}

export function mapRhythmProfileRow(
  row: DbUserRhythmProfileRow,
): z.infer<typeof UserRhythmProfileSchema> {
  return {
    user_id: row.user_id,
    peak_focus_windows: parseJsonColumn<z.infer<typeof PeakFocusWindowSchema>[]>(
      row.peak_focus_windows_json,
      [],
    ),
    high_interruption_hours: parseJsonColumn<number[]>(row.high_interruption_hours_json, []),
    preferred_block_by_load: parseJsonColumn<
      Record<string, z.infer<typeof PreferredBlockDurationSchema>>
    >(row.preferred_block_by_load_json, {}),
    default_blocklist_id: row.default_blocklist_id,
    privacy_mode: row.privacy_mode,
    audio_retention_days: row.audio_retention_days,
    updated_at: row.updated_at,
  };
}

export function mapBlockRuleRow(row: DbAppBlockRuleRow): z.infer<typeof AppBlockRuleSchema> {
  return {
    id: row.id,
    user_id: row.user_id,
    label: row.label,
    platform: row.platform,
    platform_app_tokens: parseJsonColumn<string[]>(row.platform_app_tokens_json, []),
    mode: row.mode,
    starts_at: row.starts_at,
    ends_at: row.ends_at,
    keep_active_on_break: fromSqliteBool(row.keep_active_on_break),
    shield_attempts_count: row.shield_attempts_count,
    active: fromSqliteBool(row.active),
    created_at: row.created_at,
    updated_at: row.updated_at,
    deleted_at: row.deleted_at,
  };
}

export function mapFocusWindowRow(row: DbFocusWindowRow): z.infer<typeof FocusWindowSchema> {
  return {
    id: row.id,
    user_id: row.user_id,
    task_title: row.task_title,
    reentry_anchor: row.reentry_anchor,
    cognitive_load: row.cognitive_load,
    energy_level: row.energy_level,
    suggested_focus_sec: row.suggested_focus_sec,
    suggested_break_sec: row.suggested_break_sec,
    actual_focus_sec: row.actual_focus_sec,
    blocklist_enabled: fromSqliteBool(row.blocklist_enabled),
    selected_app_rule_ids: parseJsonColumn<string[]>(row.selected_app_rule_ids_json, []),
    status: row.status,
    drain_rating: row.drain_rating,
    started_at: row.started_at,
    ended_at: row.ended_at,
    ai_suggested_objective: row.ai_suggested_objective,
    ai_suggested_focus_sec: row.ai_suggested_focus_sec,
    ai_suggested_break_sec: row.ai_suggested_break_sec,
    conflict_warning_shown: fromSqliteBool(row.conflict_warning_shown),
    synced_at: row.synced_at,
    updated_at: row.updated_at,
    deleted_at: row.deleted_at,
  };
}

export function mapInterruptionLogRow(
  row: DbInterruptionLogRow,
): z.infer<typeof InterruptionLogSchema> {
  return {
    id: row.id,
    focus_window_id: row.focus_window_id,
    user_id: row.user_id,
    audio_r2_key: row.audio_r2_key,
    transcript: row.transcript,
    category: row.category,
    duration_sec: row.duration_sec,
    resumed_session: fromSqliteBool(row.resumed_session),
    created_at: row.created_at,
    ai_category: row.ai_category,
    ai_summary: row.ai_summary,
    ai_extracted_todos: parseJsonColumn<z.infer<typeof ExtractedTodoItemSchema>[]>(
      row.ai_extracted_todos_json,
      [],
    ),
    ai_reentry_brief: row.ai_reentry_brief,
    synced_at: row.synced_at,
    updated_at: row.updated_at,
    deleted_at: row.deleted_at,
  };
}

export function mapOpenLoopRow(row: DbOpenLoopRow): z.infer<typeof OpenLoopSchema> {
  return {
    id: row.id,
    user_id: row.user_id,
    interruption_log_id: row.interruption_log_id,
    focus_window_id: row.focus_window_id,
    title: row.title,
    due_hint: row.due_hint,
    status: row.status,
    scheduled_window_id: row.scheduled_window_id,
    created_at: row.created_at,
    updated_at: row.updated_at,
    deleted_at: row.deleted_at,
  };
}

export function mapBreakSessionRow(row: DbBreakSessionRow): z.infer<typeof BreakSessionSchema> {
  return {
    id: row.id,
    focus_window_id: row.focus_window_id,
    user_id: row.user_id,
    suggested_sec: row.suggested_sec,
    actual_sec: row.actual_sec,
    prompt_selected: row.prompt_selected,
    completed: fromSqliteBool(row.completed),
    started_at: row.started_at,
    ended_at: row.ended_at,
    synced_at: row.synced_at,
    updated_at: row.updated_at,
    deleted_at: row.deleted_at,
  };
}

export function mapCoachingSuggestionRow(
  row: DbCoachingSuggestionRow,
): z.infer<typeof CoachingSuggestionSchema> {
  return {
    id: row.id,
    user_id: row.user_id,
    period_start: row.period_start,
    period_end: row.period_end,
    suggestion_type: row.suggestion_type,
    title: row.title,
    description: row.description,
    rationale_metrics: parseJsonColumn<Record<string, unknown>>(row.rationale_metrics_json, {}),
    recommended_action: parseJsonColumn<Record<string, unknown>>(row.recommended_action_json, {}),
    status: row.status,
    created_at: row.created_at,
    updated_at: row.updated_at,
  };
}

export function mapDailyRollupRow(
  row: DbDailyFocusRollupRow,
): z.infer<typeof DailyFocusRollupSchema> {
  return {
    user_id: row.user_id,
    date_utc: row.date_utc,
    planned_focus_sec: row.planned_focus_sec,
    actual_focus_sec: row.actual_focus_sec,
    net_focus_sec: row.net_focus_sec,
    windows_started: row.windows_started,
    windows_completed: row.windows_completed,
    windows_ended_early: row.windows_ended_early,
    interruptions_count: row.interruptions_count,
    interruptions_total_sec: row.interruptions_total_sec,
    interruptions_resumed: row.interruptions_resumed,
    breaks_suggested: row.breaks_suggested,
    breaks_completed: row.breaks_completed,
    shield_attempts_count: row.shield_attempts_count,
    hourly_interruptions: parseJsonColumn<Record<string, number>>(
      row.hourly_interruptions_json,
      {},
    ),
    category_counts: parseJsonColumn<Record<string, number>>(row.category_counts_json, {}),
    updated_at: row.updated_at,
  };
}
