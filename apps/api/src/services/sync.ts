import type { z } from '@hono/zod-openapi';
import { AppError, toSqliteBool } from '../lib/errors.js';
import {
  type DbAppBlockRuleRow,
  type DbBreakSessionRow,
  type DbCoachingSuggestionRow,
  type DbFocusWindowRow,
  type DbInterruptionLogRow,
  type DbOpenLoopRow,
  mapBlockRuleRow,
  mapBreakSessionRow,
  mapCoachingSuggestionRow,
  mapFocusWindowRow,
  mapInterruptionLogRow,
  mapOpenLoopRow,
} from '../lib/mappers.js';
import type { SyncBatchRequestSchema, SyncBatchResponseSchema } from '../schemas/sync.js';
import { recomputeDailyRollupsForDates, toUtcDate } from './rollups.js';

type SyncBatchRequest = z.infer<typeof SyncBatchRequestSchema>;
type SyncBatchResponse = z.infer<typeof SyncBatchResponseSchema>;

async function assertRecordOwnership(
  db: D1Database,
  table:
    | 'app_block_rules'
    | 'focus_windows'
    | 'interruption_logs'
    | 'open_loops'
    | 'break_sessions',
  id: string,
  userId: string,
): Promise<void> {
  const existing = await db
    .prepare(`SELECT user_id FROM ${table} WHERE id = ?`)
    .bind(id)
    .first<{ user_id: string }>();
  if (existing && existing.user_id !== userId) {
    throw new AppError(403, 'FORBIDDEN_RECORD', `Record ${id} in ${table} belongs to another user`);
  }
}

async function assertParentOwned(
  db: D1Database,
  table: 'focus_windows' | 'interruption_logs',
  id: string,
  userId: string,
): Promise<void> {
  const parent = await db
    .prepare(`SELECT user_id FROM ${table} WHERE id = ?`)
    .bind(id)
    .first<{ user_id: string }>();
  if (!parent) {
    throw new AppError(400, 'MISSING_PARENT', `Referenced ${table} record ${id} does not exist`);
  }
  if (parent.user_id !== userId) {
    throw new AppError(
      403,
      'FORBIDDEN_PARENT',
      `Referenced ${table} record ${id} belongs to another user`,
    );
  }
}

export async function processSyncBatch(
  db: D1Database,
  userId: string,
  payload: SyncBatchRequest,
  nowIso: string,
): Promise<SyncBatchResponse> {
  const impactedDates = new Set<string>();
  const acceptedRules: string[] = [];
  const acceptedWindows: string[] = [];
  const acceptedInterruptions: string[] = [];
  const acceptedLoops: string[] = [];
  const acceptedBreaks: string[] = [];

  for (const rule of payload.app_block_rules) {
    await assertRecordOwnership(db, 'app_block_rules', rule.id, userId);
    await db
      .prepare(
        `INSERT INTO app_block_rules (
           id, user_id, label, platform, platform_app_tokens_json, mode,
           starts_at, ends_at, keep_active_on_break, shield_attempts_count, active,
           created_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           label = excluded.label,
           platform = excluded.platform,
           platform_app_tokens_json = excluded.platform_app_tokens_json,
           mode = excluded.mode,
           starts_at = excluded.starts_at,
           ends_at = excluded.ends_at,
           keep_active_on_break = excluded.keep_active_on_break,
           shield_attempts_count = excluded.shield_attempts_count,
           active = excluded.active,
           updated_at = excluded.updated_at,
           deleted_at = excluded.deleted_at
         WHERE excluded.updated_at >= app_block_rules.updated_at
           AND app_block_rules.user_id = excluded.user_id`,
      )
      .bind(
        rule.id,
        userId,
        rule.label,
        rule.platform,
        JSON.stringify(rule.platform_app_tokens),
        rule.mode,
        rule.starts_at,
        rule.ends_at,
        toSqliteBool(rule.keep_active_on_break),
        rule.shield_attempts_count,
        toSqliteBool(rule.active),
        rule.created_at,
        rule.updated_at,
        rule.deleted_at,
      )
      .run();
    impactedDates.add(toUtcDate(rule.starts_at ?? rule.updated_at));
    acceptedRules.push(rule.id);
  }

  for (const win of payload.focus_windows) {
    await assertRecordOwnership(db, 'focus_windows', win.id, userId);
    await db
      .prepare(
        `INSERT INTO focus_windows (
           id, user_id, task_title, reentry_anchor, cognitive_load, energy_level,
           suggested_focus_sec, suggested_break_sec, actual_focus_sec,
           blocklist_enabled, selected_app_rule_ids_json, status, drain_rating,
           started_at, ended_at, ai_suggested_objective, ai_suggested_focus_sec,
           ai_suggested_break_sec, conflict_warning_shown, synced_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           task_title = excluded.task_title,
           reentry_anchor = excluded.reentry_anchor,
           cognitive_load = excluded.cognitive_load,
           energy_level = excluded.energy_level,
           suggested_focus_sec = excluded.suggested_focus_sec,
           suggested_break_sec = excluded.suggested_break_sec,
           actual_focus_sec = excluded.actual_focus_sec,
           blocklist_enabled = excluded.blocklist_enabled,
           selected_app_rule_ids_json = excluded.selected_app_rule_ids_json,
           status = excluded.status,
           drain_rating = excluded.drain_rating,
           started_at = excluded.started_at,
           ended_at = excluded.ended_at,
           ai_suggested_objective = excluded.ai_suggested_objective,
           ai_suggested_focus_sec = excluded.ai_suggested_focus_sec,
           ai_suggested_break_sec = excluded.ai_suggested_break_sec,
           conflict_warning_shown = excluded.conflict_warning_shown,
           synced_at = excluded.synced_at,
           updated_at = excluded.updated_at,
           deleted_at = excluded.deleted_at
         WHERE excluded.updated_at >= focus_windows.updated_at
           AND focus_windows.user_id = excluded.user_id`,
      )
      .bind(
        win.id,
        userId,
        win.task_title,
        win.reentry_anchor,
        win.cognitive_load,
        win.energy_level,
        win.suggested_focus_sec,
        win.suggested_break_sec,
        win.actual_focus_sec,
        toSqliteBool(win.blocklist_enabled),
        JSON.stringify(win.selected_app_rule_ids),
        win.status,
        win.drain_rating,
        win.started_at,
        win.ended_at,
        win.ai_suggested_objective,
        win.ai_suggested_focus_sec,
        win.ai_suggested_break_sec,
        toSqliteBool(win.conflict_warning_shown),
        nowIso,
        win.updated_at,
        win.deleted_at,
      )
      .run();
    impactedDates.add(toUtcDate(win.started_at));
    acceptedWindows.push(win.id);
  }

  for (const intr of payload.interruption_logs) {
    await assertRecordOwnership(db, 'interruption_logs', intr.id, userId);
    await assertParentOwned(db, 'focus_windows', intr.focus_window_id, userId);
    await db
      .prepare(
        `INSERT INTO interruption_logs (
           id, focus_window_id, user_id, audio_r2_key, transcript, category,
           duration_sec, resumed_session, created_at, ai_category, ai_summary,
           ai_extracted_todos_json, ai_reentry_brief, synced_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           audio_r2_key = COALESCE(excluded.audio_r2_key, interruption_logs.audio_r2_key),
           transcript = COALESCE(excluded.transcript, interruption_logs.transcript),
           category = COALESCE(excluded.category, interruption_logs.category),
           duration_sec = excluded.duration_sec,
           resumed_session = excluded.resumed_session,
           ai_category = COALESCE(excluded.ai_category, interruption_logs.ai_category),
           ai_summary = COALESCE(excluded.ai_summary, interruption_logs.ai_summary),
           ai_extracted_todos_json = CASE
             WHEN excluded.ai_extracted_todos_json != '[]' THEN excluded.ai_extracted_todos_json
             ELSE interruption_logs.ai_extracted_todos_json
           END,
           ai_reentry_brief = COALESCE(excluded.ai_reentry_brief, interruption_logs.ai_reentry_brief),
           synced_at = excluded.synced_at,
           updated_at = excluded.updated_at,
           deleted_at = excluded.deleted_at
         WHERE excluded.updated_at >= interruption_logs.updated_at
           AND interruption_logs.user_id = excluded.user_id`,
      )
      .bind(
        intr.id,
        intr.focus_window_id,
        userId,
        intr.audio_r2_key,
        intr.transcript,
        intr.category,
        intr.duration_sec,
        toSqliteBool(intr.resumed_session),
        intr.created_at,
        intr.ai_category,
        intr.ai_summary,
        JSON.stringify(intr.ai_extracted_todos),
        intr.ai_reentry_brief,
        nowIso,
        intr.updated_at,
        intr.deleted_at,
      )
      .run();
    impactedDates.add(toUtcDate(intr.created_at));
    acceptedInterruptions.push(intr.id);
  }

  for (const loop of payload.open_loops) {
    await assertRecordOwnership(db, 'open_loops', loop.id, userId);
    await assertParentOwned(db, 'interruption_logs', loop.interruption_log_id, userId);
    await assertParentOwned(db, 'focus_windows', loop.focus_window_id, userId);
    if (loop.scheduled_window_id) {
      await assertParentOwned(db, 'focus_windows', loop.scheduled_window_id, userId);
    }

    await db
      .prepare(
        `INSERT INTO open_loops (
           id, user_id, interruption_log_id, focus_window_id, title, due_hint,
           status, scheduled_window_id, created_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           title = excluded.title,
           due_hint = excluded.due_hint,
           status = excluded.status,
           scheduled_window_id = excluded.scheduled_window_id,
           updated_at = excluded.updated_at,
           deleted_at = excluded.deleted_at
         WHERE excluded.updated_at >= open_loops.updated_at
           AND open_loops.user_id = excluded.user_id`,
      )
      .bind(
        loop.id,
        userId,
        loop.interruption_log_id,
        loop.focus_window_id,
        loop.title,
        loop.due_hint,
        loop.status,
        loop.scheduled_window_id,
        loop.created_at,
        loop.updated_at,
        loop.deleted_at,
      )
      .run();
    acceptedLoops.push(loop.id);
  }

  for (const brk of payload.break_sessions) {
    await assertRecordOwnership(db, 'break_sessions', brk.id, userId);
    await assertParentOwned(db, 'focus_windows', brk.focus_window_id, userId);

    await db
      .prepare(
        `INSERT INTO break_sessions (
           id, focus_window_id, user_id, suggested_sec, actual_sec,
           prompt_selected, completed, started_at, ended_at, synced_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET
           suggested_sec = excluded.suggested_sec,
           actual_sec = excluded.actual_sec,
           prompt_selected = excluded.prompt_selected,
           completed = excluded.completed,
           started_at = excluded.started_at,
           ended_at = excluded.ended_at,
           synced_at = excluded.synced_at,
           updated_at = excluded.updated_at,
           deleted_at = excluded.deleted_at
         WHERE excluded.updated_at >= break_sessions.updated_at
           AND break_sessions.user_id = excluded.user_id`,
      )
      .bind(
        brk.id,
        brk.focus_window_id,
        userId,
        brk.suggested_sec,
        brk.actual_sec,
        brk.prompt_selected,
        toSqliteBool(brk.completed),
        brk.started_at,
        brk.ended_at,
        nowIso,
        brk.updated_at,
        brk.deleted_at,
      )
      .run();
    impactedDates.add(toUtcDate(brk.started_at));
    acceptedBreaks.push(brk.id);
  }

  await recomputeDailyRollupsForDates(db, userId, impactedDates, nowIso);

  const cursor = payload.last_synced_at ?? '1970-01-01T00:00:00.000Z';

  const [
    suggestionsRes,
    rulesDeltaRes,
    windowsDeltaRes,
    intrDeltaRes,
    loopsDeltaRes,
    breaksDeltaRes,
  ] = await Promise.all([
    db
      .prepare(
        `SELECT * FROM coaching_suggestions
           WHERE user_id = ? AND status = 'proposed'
           ORDER BY created_at DESC LIMIT 10`,
      )
      .bind(userId)
      .all<DbCoachingSuggestionRow>(),
    db
      .prepare(
        `SELECT * FROM app_block_rules WHERE user_id = ? AND updated_at > ? ORDER BY updated_at ASC`,
      )
      .bind(userId, cursor)
      .all<DbAppBlockRuleRow>(),
    db
      .prepare(
        `SELECT * FROM focus_windows WHERE user_id = ? AND updated_at > ? ORDER BY updated_at ASC`,
      )
      .bind(userId, cursor)
      .all<DbFocusWindowRow>(),
    db
      .prepare(
        `SELECT * FROM interruption_logs WHERE user_id = ? AND updated_at > ? ORDER BY updated_at ASC`,
      )
      .bind(userId, cursor)
      .all<DbInterruptionLogRow>(),
    db
      .prepare(
        `SELECT * FROM open_loops WHERE user_id = ? AND updated_at > ? ORDER BY updated_at ASC`,
      )
      .bind(userId, cursor)
      .all<DbOpenLoopRow>(),
    db
      .prepare(
        `SELECT * FROM break_sessions WHERE user_id = ? AND updated_at > ? ORDER BY updated_at ASC`,
      )
      .bind(userId, cursor)
      .all<DbBreakSessionRow>(),
  ]);

  return {
    synced_at: nowIso,
    accepted_ids: {
      app_block_rules: acceptedRules,
      focus_windows: acceptedWindows,
      interruption_logs: acceptedInterruptions,
      open_loops: acceptedLoops,
      break_sessions: acceptedBreaks,
    },
    coaching_suggestions: suggestionsRes.results.map(mapCoachingSuggestionRow),
    server_changes: {
      app_block_rules: rulesDeltaRes.results.map(mapBlockRuleRow),
      focus_windows: windowsDeltaRes.results.map(mapFocusWindowRow),
      interruption_logs: intrDeltaRes.results.map(mapInterruptionLogRow),
      open_loops: loopsDeltaRes.results.map(mapOpenLoopRow),
      break_sessions: breaksDeltaRes.results.map(mapBreakSessionRow),
    },
  };
}
