import { env } from 'cloudflare:workers';
import {
  createExecutionContext,
  createScheduledController,
  waitOnExecutionContext,
} from 'cloudflare:test';
import { describe, expect, it, vi } from 'vite-plus/test';
import { signAccessJwt } from '../src/auth/crypto.js';
import worker, { createApp } from '../src/index.js';

async function createPrivacyUser(
  userId: string,
  privacyMode: 'on_device_only' | 'on_device_preferred' | 'cloud_assisted',
): Promise<string> {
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
       ) VALUES (?, '[]', '[]', '{}', NULL, ?, 7, ?)`,
    ).bind(userId, privacyMode, nowIso),
  ]);
  const { token } = await signAccessJwt(userId, env.JWT_SIGNING_SECRET, 900);
  return token;
}

describe('Privacy Boundaries (QA-04), R2 Audio Upload & Retention Cron', () => {
  it('blocks cloud audio/AI when privacy_mode = on_device_only and redacts transcripts in on_device_preferred logs', async () => {
    const app = createApp();
    const token = await createPrivacyUser('usr_priv_1', 'on_device_preferred');

    const nowIso = new Date().toISOString();
    await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          focus_windows: [
            {
              id: 'fw_priv_1',
              task_title: 'Top secret M&A memo',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 1800,
              suggested_break_sec: 300,
              started_at: nowIso,
              updated_at: nowIso,
            },
          ],
          interruption_logs: [
            {
              id: 'int_priv_1',
              focus_window_id: 'fw_priv_1',
              duration_sec: 20,
              resumed_session: true,
              created_at: nowIso,
              updated_at: nowIso,
            },
          ],
        }),
      },
      env,
    );

    const logSpy = vi.spyOn(console, 'log');
    const secretTranscript = 'Confidential client name ACME Corp follow up today';
    const enrichRes = await app.request(
      'https://example.com/v1/interruptions/int_priv_1/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ transcript: secretTranscript }),
      },
      env,
    );
    expect(enrichRes.status).toBe(200);
    const loggedJoined = logSpy.mock.calls.map((c) => c.join(' ')).join('\n');
    expect(loggedJoined).not.toContain('ACME Corp');
    logSpy.mockRestore();

    // Switch to on_device_only and verify cloud endpoints return 403
    const patchRes = await app.request(
      'https://example.com/v1/me/rhythm-profile',
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ privacy_mode: 'on_device_only' }),
      },
      env,
    );
    expect(patchRes.status).toBe(200);

    const blockedAudio = await app.request(
      'https://example.com/v1/interruptions/int_priv_1/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'audio/mp4', Authorization: `Bearer ${token}` },
        body: new Uint8Array([10, 20, 30]),
      },
      env,
    );
    expect(blockedAudio.status).toBe(403);

    const blockedEnrich = await app.request(
      'https://example.com/v1/interruptions/int_priv_1/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ transcript: 'should not execute in cloud' }),
      },
      env,
    );
    expect(blockedEnrich.status).toBe(403);

    const blockedPropose = await app.request(
      'https://example.com/v1/ai/propose-window',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ raw_task_input: 'Write spec', energy_level: 'medium' }),
      },
      env,
    );
    expect(blockedPropose.status).toBe(403);
  });

  it('validates R2 audio upload limits and deletes expired audio via 0 3 * * * cron while preserving transcripts', async () => {
    const app = createApp();
    const token = await createPrivacyUser('usr_audio_1', 'cloud_assisted');

    const oldDate = '2026-11-20T10:00:00.000Z';
    const freshDate = '2026-12-02T10:00:00.000Z';

    await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          focus_windows: [
            {
              id: 'fw_ret_1',
              task_title: 'Testing audio retention',
              cognitive_load: 'analytical',
              energy_level: 'medium',
              suggested_focus_sec: 1800,
              suggested_break_sec: 300,
              started_at: oldDate,
              updated_at: oldDate,
            },
          ],
          interruption_logs: [
            {
              id: 'int_expired',
              focus_window_id: 'fw_ret_1',
              transcript: 'Expired audio transcript must stay',
              ai_reentry_brief: 'Expired audio reentry brief must stay',
              duration_sec: 30,
              resumed_session: true,
              created_at: oldDate,
              updated_at: oldDate,
            },
            {
              id: 'int_fresh',
              focus_window_id: 'fw_ret_1',
              transcript: 'Fresh audio transcript',
              duration_sec: 15,
              resumed_session: true,
              created_at: freshDate,
              updated_at: freshDate,
            },
          ],
        }),
      },
      env,
    );

    const badMime = await app.request(
      'https://example.com/v1/interruptions/int_expired/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'text/plain', Authorization: `Bearer ${token}` },
        body: 'not-audio',
      },
      env,
    );
    expect(badMime.status).toBe(400);

    const tooLarge = await app.request(
      'https://example.com/v1/interruptions/int_expired/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'audio/wav', Authorization: `Bearer ${token}` },
        body: new Uint8Array(2 * 1024 * 1024 + 128),
      },
      env,
    );
    expect(tooLarge.status).toBe(413);

    const upExpired = await app.request(
      'https://example.com/v1/interruptions/int_expired/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'audio/mp4', Authorization: `Bearer ${token}` },
        body: new Uint8Array([1, 2, 3]),
      },
      env,
    );
    expect(upExpired.status).toBe(200);
    const expiredKey = ((await upExpired.json()) as { audio_r2_key: string }).audio_r2_key;

    const upFresh = await app.request(
      'https://example.com/v1/interruptions/int_fresh/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'audio/mp4', Authorization: `Bearer ${token}` },
        body: new Uint8Array([4, 5, 6]),
      },
      env,
    );
    expect(upFresh.status).toBe(200);
    const freshKey = ((await upFresh.json()) as { audio_r2_key: string }).audio_r2_key;

    // Trigger 0 3 * * * cleanup cron at 2026-12-03T03:00:00Z (13 days after oldDate, 1 day after freshDate)
    const controller = createScheduledController({
      cron: '0 3 * * *',
      scheduledTime: new Date('2026-12-03T03:00:00.000Z'),
    });
    const ctx = createExecutionContext();
    await worker.scheduled(controller, env, ctx);
    await waitOnExecutionContext(ctx);

    expect(await env.AUDIO_BUCKET.get(expiredKey)).toBeNull();
    expect(await env.AUDIO_BUCKET.get(freshKey)).not.toBeNull();

    const expiredRow = await env.DB.prepare(
      'SELECT audio_r2_key, transcript, ai_reentry_brief FROM interruption_logs WHERE id = ?',
    )
      .bind('int_expired')
      .first<{
        audio_r2_key: string | null;
        transcript: string | null;
        ai_reentry_brief: string | null;
      }>();

    expect(expiredRow?.audio_r2_key).toBeNull();
    expect(expiredRow?.transcript).toBe('Expired audio transcript must stay');
    expect(expiredRow?.ai_reentry_brief).toBe('Expired audio reentry brief must stay');
  });
});
