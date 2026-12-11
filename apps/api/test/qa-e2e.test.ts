import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import { signAccessJwt } from '../src/auth/crypto.js';
import { createApp } from '../src/index.js';

async function seedQaUser(userId: string): Promise<string> {
  const nowIso = new Date().toISOString();
  await env.DB.batch([
    env.DB.prepare(
      'INSERT INTO users (id, email, display_name, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
    ).bind(userId, `${userId}@example.com`, 'QA User', nowIso, nowIso),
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

describe('Phase 6 End-to-End API QA Scenarios (QA-12–QA-17 & Health)', () => {
  it('returns healthy status from /v1/health', async () => {
    const app = createApp();
    const res = await app.request('https://example.com/v1/health', {}, env);
    expect(res.status).toBe(200);
    const body = (await res.json()) as { status: string; timestamp: string };
    expect(body.status).toBe('ok');
    expect(Date.parse(body.timestamp)).not.toBeNaN();
    expect(res.headers.get('X-Request-Id')).toBeTruthy();
  });

  it('persists QA-14 keep_active_on_break, QA-15 timed intervals & attempt counts, QA-12/13 ended_early short blocks, and QA-17 reports/exports', async () => {
    const app = createApp();
    const userId = 'usr_qa_e2e';
    const token = await seedQaUser(userId);

    const dayStr = new Date().toISOString().slice(0, 10);
    const schedStartsAt = `${dayStr}T14:00:00.000Z`;
    const schedEndsAt = `${dayStr}T15:30:00.000Z`;

    // QA-15: Create standalone scheduled interval rule without an active focus window
    const createSchedRes = await app.request(
      'https://example.com/v1/block-rules',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          label: 'Standalone 90m Interval',
          platform: 'all',
          platform_app_tokens: ['com.instagram.android', 'com.zhiliaoapp.musically'],
          mode: 'scheduled_interval',
          starts_at: schedStartsAt,
          ends_at: schedEndsAt,
          keep_active_on_break: false,
        }),
      },
      env,
    );
    expect(createSchedRes.status).toBe(201);
    const schedRule = (await createSchedRes.json()) as { id: string };

    const t0 = `${dayStr}T08:00:00.000Z`;
    const t1 = `${dayStr}T08:06:00.000Z`;
    const ruleUpdatedAt = new Date(Date.now() + 60_000).toISOString();

    // Sync updated shield_attempts_count (QA-15), keep_active_on_break rule (QA-14), and 10m ended_early block (QA-12/13)
    const syncRes = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          app_block_rules: [
            {
              id: schedRule.id,
              label: 'Standalone 90m Interval',
              platform: 'all',
              platform_app_tokens: ['com.instagram.android', 'com.zhiliaoapp.musically'],
              mode: 'scheduled_interval',
              starts_at: schedStartsAt,
              ends_at: schedEndsAt,
              keep_active_on_break: false,
              shield_attempts_count: 4,
              active: true,
              created_at: t0,
              updated_at: ruleUpdatedAt,
            },
            {
              id: 'rule_qa14_break',
              label: 'Break-Persistent Shield',
              platform: 'android',
              platform_app_tokens: ['com.twitter.android'],
              mode: 'focus_window',
              keep_active_on_break: true,
              shield_attempts_count: 1,
              active: true,
              created_at: t0,
              updated_at: ruleUpdatedAt,
            },
          ],
          focus_windows: [
            {
              id: 'fw_qa13_short',
              task_title: 'Hotfix deploy verification',
              cognitive_load: 'analytical',
              energy_level: 'medium',
              suggested_focus_sec: 600,
              suggested_break_sec: 300,
              actual_focus_sec: 360,
              blocklist_enabled: true,
              selected_app_rule_ids: ['rule_qa14_break'],
              status: 'ended_early',
              drain_rating: 'medium',
              started_at: t0,
              ended_at: t1,
              updated_at: t1,
            },
          ],
          interruption_logs: [
            {
              id: 'int_qa13_1',
              focus_window_id: 'fw_qa13_short',
              duration_sec: 45,
              resumed_session: false,
              ai_category: 'call_meeting',
              ai_summary: 'Incident bridge call',
              created_at: t1,
              updated_at: t1,
            },
          ],
        }),
      },
      env,
    );
    expect(syncRes.status).toBe(200);

    const rulesListRes = await app.request(
      'https://example.com/v1/block-rules',
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(rulesListRes.status).toBe(200);
    const rulesList = (await rulesListRes.json()) as {
      items: Array<{
        id: string;
        keep_active_on_break: boolean;
        shield_attempts_count: number;
      }>;
    };
    const persistedSched = rulesList.items.find((r) => r.id === schedRule.id);
    const persistedBreakRule = rulesList.items.find((r) => r.id === 'rule_qa14_break');
    expect(persistedSched?.shield_attempts_count).toBe(4);
    expect(persistedBreakRule?.keep_active_on_break).toBe(true);

    // QA-17: Summary & CSV export reflect the ended_early window, shield attempts, and interruption
    const summaryRes = await app.request(
      'https://example.com/v1/reports/summary?range=7d',
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(summaryRes.status).toBe(200);
    const summary = (await summaryRes.json()) as {
      actual_focus_minutes: number;
      windows_ended_early: number;
      interruptions_count: number;
      shield_attempts_count: number;
    };
    expect(summary.actual_focus_minutes).toBe(6);
    expect(summary.windows_ended_early).toBe(1);
    expect(summary.interruptions_count).toBe(1);
    expect(summary.shield_attempts_count).toBe(5);

    const csvRes = await app.request(
      `https://example.com/v1/reports/export?format=csv&from=${dayStr}&to=${dayStr}`,
      { headers: { Authorization: `Bearer ${token}` } },
      env,
    );
    expect(csvRes.status).toBe(200);
    const csvText = await csvRes.text();
    expect(csvText).toContain('Hotfix deploy verification');
    expect(csvText).toContain('ended_early');
  });
});
