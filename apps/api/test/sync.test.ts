import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import { signAccessJwt } from '../src/auth/crypto.js';
import { createApp } from '../src/index.js';

async function seedTestUser(userId: string): Promise<string> {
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

describe('Offline Sync (QA-16), Window Overrides (QA-05), Open Loops (QA-11) & Block Rules', () => {
  it('handles idempotent sync replays, LWW ordering, open loops resolution, and cross-user isolation', async () => {
    const app = createApp();
    const tokenA = await seedTestUser('usr_sync_a');
    const tokenB = await seedTestUser('usr_sync_b');

    const batchPayload = {
      app_block_rules: [
        {
          id: 'rule_sync_1',
          label: 'Social Feeds',
          platform: 'android',
          platform_app_tokens: ['com.instagram.android'],
          mode: 'focus_window',
          keep_active_on_break: false,
          shield_attempts_count: 2,
          active: true,
          created_at: '2026-12-03T04:00:00.000Z',
          updated_at: '2026-12-03T04:45:00.000Z',
        },
      ],
      focus_windows: [
        {
          id: 'fw_sync_1',
          task_title: 'Draft Q1 roadmap and review PRs',
          reentry_anchor: 'Finish retry table',
          cognitive_load: 'deep_creative',
          energy_level: 'high',
          suggested_focus_sec: 3000,
          suggested_break_sec: 900,
          actual_focus_sec: 2700,
          blocklist_enabled: true,
          selected_app_rule_ids: ['rule_sync_1'],
          status: 'completed',
          drain_rating: 'medium',
          started_at: '2026-12-03T04:00:00.000Z',
          ended_at: '2026-12-03T04:50:00.000Z',
          ai_suggested_objective: 'Draft Q1 roadmap',
          ai_suggested_focus_sec: 2700,
          ai_suggested_break_sec: 600,
          conflict_warning_shown: false,
          updated_at: '2026-12-03T04:50:00.000Z',
        },
      ],
      interruption_logs: [
        {
          id: 'int_sync_1',
          focus_window_id: 'fw_sync_1',
          duration_sec: 180,
          resumed_session: true,
          created_at: '2026-12-03T04:20:00.000Z',
          updated_at: '2026-12-03T04:23:00.000Z',
        },
      ],
      break_sessions: [
        {
          id: 'brk_sync_1',
          focus_window_id: 'fw_sync_1',
          suggested_sec: 900,
          actual_sec: 840,
          prompt_selected: 'Step outside for fresh air',
          completed: true,
          started_at: '2026-12-03T04:50:00.000Z',
          ended_at: '2026-12-03T05:04:00.000Z',
          updated_at: '2026-12-03T05:04:00.000Z',
        },
      ],
    };

    const res1 = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify(batchPayload),
      },
      env,
    );
    expect(res1.status).toBe(200);

    // Replay identical batch (QA-16 idempotency)
    const res2 = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify(batchPayload),
      },
      env,
    );
    expect(res2.status).toBe(200);

    // Stale updated_at should NOT overwrite newer task_title (QA-05 & LWW)
    const stalePayload = {
      focus_windows: [
        {
          ...batchPayload.focus_windows[0],
          suggested_break_sec: 300,
          task_title: 'Stale title should not win',
          updated_at: '2026-12-03T04:30:00.000Z',
        },
      ],
    };
    const resStale = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify(stalePayload),
      },
      env,
    );
    expect(resStale.status).toBe(200);

    const savedWindow = await env.DB.prepare('SELECT * FROM focus_windows WHERE id = ?')
      .bind('fw_sync_1')
      .first<{
        task_title: string;
        suggested_focus_sec: number;
        suggested_break_sec: number;
        ai_suggested_break_sec: number;
      }>();
    expect(savedWindow?.task_title).toBe('Draft Q1 roadmap and review PRs');
    expect(savedWindow?.suggested_focus_sec).toBe(3000);
    expect(savedWindow?.suggested_break_sec).toBe(900);
    expect(savedWindow?.ai_suggested_break_sec).toBe(600);

    // QA-11: Enrich interruption and resolve generated open loop individually
    const enrichRes = await app.request(
      'https://example.com/v1/interruptions/int_sync_1/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify({
          transcript: 'Quick call from Sam, need to send retry timeout table later today',
          remaining_focus_sec: 1200,
          interruption_elapsed_sec: 180,
        }),
      },
      env,
    );
    expect(enrichRes.status).toBe(200);
    const enriched = (await enrichRes.json()) as {
      interruption_log: { ai_category: string; ai_reentry_brief: string };
      open_loops: Array<{ id: string; title: string; status: string }>;
    };
    expect(enriched.interruption_log.ai_category).toBe('call_meeting');
    expect(enriched.interruption_log.ai_reentry_brief.length).toBeGreaterThan(10);
    expect(enriched.open_loops.length).toBeGreaterThanOrEqual(1);

    const loopId = enriched.open_loops[0]!.id;
    const patchLoopRes = await app.request(
      `https://example.com/v1/open-loops/${loopId}`,
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify({ status: 'resolved' }),
      },
      env,
    );
    expect(patchLoopRes.status).toBe(200);

    const resolvedListRes = await app.request(
      'https://example.com/v1/open-loops?status=resolved',
      { headers: { Authorization: `Bearer ${tokenA}` } },
      env,
    );
    expect(resolvedListRes.status).toBe(200);
    const resolvedList = (await resolvedListRes.json()) as { items: Array<{ id: string }> };
    expect(resolvedList.items.some((i) => i.id === loopId)).toBe(true);

    // Cross-user isolation check
    const crossUserRes = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenB}` },
        body: JSON.stringify({
          focus_windows: [batchPayload.focus_windows[0]],
        }),
      },
      env,
    );
    expect(crossUserRes.status).toBe(403);

    // Block rules CRUD
    const createRuleRes = await app.request(
      'https://example.com/v1/block-rules',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${tokenA}` },
        body: JSON.stringify({
          label: 'Afternoon Shield',
          platform: 'all',
          platform_app_tokens: ['com.twitter.android'],
          mode: 'scheduled_interval',
          starts_at: '2026-12-03T14:00:00.000Z',
          ends_at: '2026-12-03T16:30:00.000Z',
        }),
      },
      env,
    );
    expect(createRuleRes.status).toBe(201);
    const createdRule = (await createRuleRes.json()) as { id: string };

    const deleteRuleRes = await app.request(
      `https://example.com/v1/block-rules/${createdRule.id}`,
      {
        method: 'DELETE',
        headers: { Authorization: `Bearer ${tokenA}` },
      },
      env,
    );
    expect(deleteRuleRes.status).toBe(200);
  });
});
