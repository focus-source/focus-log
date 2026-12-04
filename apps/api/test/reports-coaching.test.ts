import { env } from 'cloudflare:workers';
import {
  createExecutionContext,
  createScheduledController,
  waitOnExecutionContext,
} from 'cloudflare:test';
import { describe, expect, it } from 'vite-plus/test';
import { signAccessJwt } from '../src/auth/crypto.js';
import worker, { createApp } from '../src/index.js';

async function setupAnalyticsUser(userId: string): Promise<string> {
  const nowIso = new Date().toISOString();
  await env.DB.batch([
    env.DB.prepare(
      'INSERT INTO users (id, email, display_name, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
    ).bind(userId, `${userId}@example.com`, userId, nowIso, nowIso),
    env.DB.prepare(
      `INSERT INTO user_rhythm_profiles (
         user_id, peak_focus_windows_json, high_interruption_hours_json,
         preferred_block_by_load_json, default_blocklist_id, privacy_mode,
         audio_retention_days, updated_at
       ) VALUES (?, '[]', '[]', '{}', NULL, 'cloud_assisted', 7, ?)`,
    ).bind(userId, nowIso),
  ]);
  const { token } = await signAccessJwt(userId, env.JWT_SIGNING_SECRET, 900);
  return token;
}

describe('Reports, Exports, Coaching Decisions (QA-17), AI Heuristics (QA-06, QA-08) & Rhythm Cron', () => {
  it('computes summary metrics, CSV/JSON exports, coaching apply/dismiss side effects, and rhythm cron', async () => {
    const app = createApp();
    const userId = 'usr_reports_1';
    const token = await setupAnalyticsUser(userId);

    const now = new Date();
    const dayStr = now.toISOString().slice(0, 10);
    const t09 = `${dayStr}T09:00:00.000Z`;
    const t09End = `${dayStr}T09:45:00.000Z`;
    const t09Intr = `${dayStr}T09:20:00.000Z`;
    const t09BrkEnd = `${dayStr}T09:55:00.000Z`;
    const t10 = `${dayStr}T09:56:00.000Z`;
    const t10End = `${dayStr}T10:36:00.000Z`;
    const t14 = `${dayStr}T14:00:00.000Z`;
    const t14End = `${dayStr}T14:15:00.000Z`;
    const t14Intr1 = `${dayStr}T14:05:00.000Z`;
    const t14Intr2 = `${dayStr}T14:10:00.000Z`;

    const syncRes = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          app_block_rules: [
            {
              id: 'rule_rep_1',
              label: 'Social',
              platform: 'android',
              platform_app_tokens: ['com.instagram.android'],
              mode: 'focus_window',
              shield_attempts_count: 3,
              active: true,
              created_at: t09,
              updated_at: t09,
            },
          ],
          focus_windows: [
            {
              id: 'fw_rep_1',
              task_title: 'Write "Focus, Deep" RFC',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2700,
              suggested_break_sec: 600,
              actual_focus_sec: 2700,
              blocklist_enabled: true,
              selected_app_rule_ids: ['rule_rep_1'],
              status: 'completed',
              drain_rating: 'medium',
              started_at: t09,
              ended_at: t09End,
              updated_at: t09End,
            },
            {
              id: 'fw_rep_2',
              task_title: 'Design auth endpoints',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2400,
              suggested_break_sec: 600,
              actual_focus_sec: 2400,
              blocklist_enabled: true,
              selected_app_rule_ids: ['rule_rep_1'],
              status: 'completed',
              drain_rating: 'low',
              started_at: t10,
              ended_at: t10End,
              updated_at: t10End,
            },
            {
              id: 'fw_rep_3',
              task_title: 'Triage afternoon inbox',
              cognitive_load: 'routine_admin',
              energy_level: 'low',
              suggested_focus_sec: 1800,
              suggested_break_sec: 300,
              actual_focus_sec: 900,
              blocklist_enabled: false,
              status: 'ended_early',
              drain_rating: 'high',
              started_at: t14,
              ended_at: t14End,
              updated_at: t14End,
            },
          ],
          interruption_logs: [
            {
              id: 'int_rep_1',
              focus_window_id: 'fw_rep_1',
              category: 'call_meeting',
              duration_sec: 120,
              resumed_session: true,
              created_at: t09Intr,
              updated_at: t09Intr,
            },
            {
              id: 'int_rep_2',
              focus_window_id: 'fw_rep_3',
              category: 'message_email',
              duration_sec: 180,
              resumed_session: false,
              created_at: t14Intr1,
              updated_at: t14Intr1,
            },
            {
              id: 'int_rep_3',
              focus_window_id: 'fw_rep_3',
              category: 'message_email',
              duration_sec: 60,
              resumed_session: false,
              created_at: t14Intr2,
              updated_at: t14Intr2,
            },
          ],
          break_sessions: [
            {
              id: 'brk_rep_1',
              focus_window_id: 'fw_rep_1',
              suggested_sec: 600,
              actual_sec: 600,
              prompt_selected: 'Walk outside',
              completed: true,
              started_at: t09End,
              ended_at: t09BrkEnd,
              updated_at: t09BrkEnd,
            },
          ],
        }),
      },
      env,
    );
    expect(syncRes.status).toBe(200);

    // Summary report
    const summaryRes = await app.request(
      'https://example.com/v1/reports/summary?range=30d',
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(summaryRes.status).toBe(200);
    const summary = (await summaryRes.json()) as {
      planned_focus_minutes: number;
      actual_focus_minutes: number;
      net_focus_minutes: number;
      windows_started: number;
      windows_completed: number;
      windows_ended_early: number;
      interruptions_count: number;
      session_resume_rate: number;
      shield_attempts_count: number;
      category_counts: Record<string, number>;
      hourly_heatmap: Record<string, number>;
      shield_comparison: {
        shielded_windows: number;
        shielded_completion_rate: number;
        unshielded_windows: number;
        unshielded_completion_rate: number;
      };
    };

    expect(summary.windows_started).toBe(3);
    expect(summary.windows_completed).toBe(2);
    expect(summary.windows_ended_early).toBe(1);
    expect(summary.planned_focus_minutes).toBe(115);
    expect(summary.actual_focus_minutes).toBe(100);
    expect(summary.net_focus_minutes).toBe(94); // 6000s - 360s = 5640s = 94m
    expect(summary.interruptions_count).toBe(3);
    expect(summary.shield_attempts_count).toBe(3);
    expect(summary.category_counts.message_email).toBe(2);
    expect(summary.hourly_heatmap['14']).toBe(2);
    expect(summary.shield_comparison.shielded_windows).toBe(2);
    expect(summary.shield_comparison.shielded_completion_rate).toBe(1);
    expect(summary.shield_comparison.unshielded_windows).toBe(1);
    expect(summary.shield_comparison.unshielded_completion_rate).toBe(0);

    // JSON & CSV export with RFC-4180 quoting
    const jsonExport = await app.request(
      `https://example.com/v1/reports/export?format=json&from=${dayStr}&to=${dayStr}`,
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(jsonExport.status).toBe(200);
    const exportedJson = (await jsonExport.json()) as { focus_windows: unknown[] };
    expect(exportedJson.focus_windows).toHaveLength(3);

    const csvExport = await app.request(
      `https://example.com/v1/reports/export?format=csv&from=${dayStr}&to=${dayStr}`,
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(csvExport.status).toBe(200);
    const csvText = await csvExport.text();
    expect(csvText).toContain('"Write ""Focus, Deep"" RFC"');

    // QA-06: Propose window with calendar conflict warning
    const proposeRes = await app.request(
      'https://example.com/v1/ai/propose-window',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          raw_task_input: 'Write Q1 API design spec',
          energy_level: 'high',
          upcoming_calendar_conflicts: [
            {
              title: 'Architecture Sync',
              starts_at: `${dayStr}T10:30:00.000Z`,
              ends_at: `${dayStr}T11:00:00.000Z`,
            },
          ],
        }),
      },
      env,
    );
    expect(proposeRes.status).toBe(200);
    const proposal = (await proposeRes.json()) as {
      cognitive_load: string;
      conflict_warning: string | null;
    };
    expect(proposal.cognitive_load).toBe('deep_creative');
    expect(proposal.conflict_warning).toContain('Architecture Sync');

    // QA-08: Break plan recommends longer recovery on high drain
    const breakRes = await app.request(
      'https://example.com/v1/ai/break-plan',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          cognitive_load: 'deep_creative',
          actual_focus_sec: 2700,
          drain_rating: 'high',
          interruption_count: 1,
          proposed_break_sec: 300,
          keep_blocklist_active_on_break: false,
        }),
      },
      env,
    );
    expect(breakRes.status).toBe(200);
    const breakPlan = (await breakRes.json()) as {
      break_sec: number;
      recommend_longer_recovery: boolean;
      anti_scroll_nudge: string;
      reset_prompts: unknown[];
    };
    expect(breakPlan.recommend_longer_recovery).toBe(true);
    expect(breakPlan.break_sec).toBeGreaterThanOrEqual(600);
    expect(breakPlan.reset_prompts.length).toBeGreaterThanOrEqual(2);
    expect(breakPlan.anti_scroll_nudge.toLowerCase()).toContain('scroll');

    // QA-17: Seed coaching suggestions, apply app_block_interval & window_sizing, dismiss third
    const nowIso = now.toISOString();
    await env.DB.batch([
      env.DB.prepare(
        `INSERT INTO coaching_suggestions (
           id, user_id, period_start, period_end, suggestion_type, title, description,
           rationale_metrics_json, recommended_action_json, status, created_at, updated_at
         ) VALUES (?, ?, ?, ?, 'app_block_interval', ?, ?, ?, ?, 'proposed', ?, ?)`,
      ).bind(
        'sug_block_1',
        userId,
        dayStr,
        dayStr,
        'Shield afternoon distractions (2–4 PM)',
        'Observed 2 afternoon interruptions in unshielded blocks.',
        JSON.stringify({ unshielded_interruptions: 2 }),
        JSON.stringify({
          label: 'Afternoon Shield (2-4 PM)',
          platform: 'all',
          platform_app_tokens: ['com.instagram.android'],
          starts_at: `${dayStr}T14:00:00.000Z`,
          ends_at: `${dayStr}T16:00:00.000Z`,
          keep_active_on_break: false,
        }),
        nowIso,
        nowIso,
      ),
      env.DB.prepare(
        `INSERT INTO coaching_suggestions (
           id, user_id, period_start, period_end, suggestion_type, title, description,
           rationale_metrics_json, recommended_action_json, status, created_at, updated_at
         ) VALUES (?, ?, ?, ?, 'window_sizing', ?, ?, ?, ?, 'proposed', ?, ?)`,
      ).bind(
        'sug_size_1',
        userId,
        dayStr,
        dayStr,
        'Shorten routine blocks to 20m',
        'Routine block ended early at 15m.',
        JSON.stringify({ early_exit_rate: 1 }),
        JSON.stringify({ cognitive_load: 'routine_admin', focus_sec: 1200, break_sec: 300 }),
        nowIso,
        nowIso,
      ),
      env.DB.prepare(
        `INSERT INTO coaching_suggestions (
           id, user_id, period_start, period_end, suggestion_type, title, description,
           rationale_metrics_json, recommended_action_json, status, created_at, updated_at
         ) VALUES (?, ?, ?, ?, 'break_restoration', ?, ?, ?, ?, 'proposed', ?, ?)`,
      ).bind(
        'sug_dismiss_1',
        userId,
        dayStr,
        dayStr,
        'Take longer post-lunch breaks',
        'High afternoon drain observed.',
        JSON.stringify({ high_drain_count: 1 }),
        JSON.stringify({ break_sec: 600 }),
        nowIso,
        nowIso,
      ),
    ]);

    const listSug = await app.request(
      'https://example.com/v1/coaching/suggestions',
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(listSug.status).toBe(200);
    expect(((await listSug.json()) as { items: unknown[] }).items).toHaveLength(3);

    const applyBlock = await app.request(
      'https://example.com/v1/coaching/suggestions/sug_block_1/decision',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ decision: 'applied' }),
      },
      env,
    );
    expect(applyBlock.status).toBe(200);
    const applyBlockJson = (await applyBlock.json()) as {
      suggestion: { status: string };
      applied_rule: { id: string; mode: string; label: string } | null;
    };
    expect(applyBlockJson.suggestion.status).toBe('applied');
    expect(applyBlockJson.applied_rule?.mode).toBe('scheduled_interval');

    const applySizing = await app.request(
      'https://example.com/v1/coaching/suggestions/sug_size_1/decision',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ decision: 'applied' }),
      },
      env,
    );
    expect(applySizing.status).toBe(200);

    const dismissRes = await app.request(
      'https://example.com/v1/coaching/suggestions/sug_dismiss_1/decision',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ decision: 'dismissed' }),
      },
      env,
    );
    expect(dismissRes.status).toBe(200);

    const meAfterApply = (await (
      await app.request(
        'https://example.com/v1/me',
        {
          headers: { Authorization: `Bearer ${token}` },
        },
        env,
      )
    ).json()) as {
      rhythm_profile: { preferred_block_by_load: Record<string, { focus_sec: number }> };
    };
    expect(meAfterApply.rhythm_profile.preferred_block_by_load.routine_admin?.focus_sec).toBe(1200);

    // Run 0 * * * * rollup & rhythm cron job
    const controller = createScheduledController({
      cron: '0 * * * *',
      scheduledTime: now,
    });
    const ctx = createExecutionContext();
    await worker.scheduled(controller, env, ctx);
    await waitOnExecutionContext(ctx);

    const meAfterCron = (await (
      await app.request(
        'https://example.com/v1/me',
        {
          headers: { Authorization: `Bearer ${token}` },
        },
        env,
      )
    ).json()) as {
      rhythm_profile: {
        peak_focus_windows: Array<{ start_hour_utc: number }>;
        high_interruption_hours: number[];
      };
    };
    expect(meAfterCron.rhythm_profile.peak_focus_windows[0]?.start_hour_utc).toBe(9);
    expect(meAfterCron.rhythm_profile.high_interruption_hours).toContain(14);
  });
});
