import { env } from 'cloudflare:workers';
import { describe, expect, it, vi } from 'vite-plus/test';
import { type CoachingRollupInput, validateCoachingResponse } from '../src/ai/grounding.js';
import { transcribeAudioFromR2 } from '../src/ai/stt.js';
import { signAccessJwt } from '../src/auth/crypto.js';
import { createApp } from '../src/index.js';
import { runRollupAndRhythmJob } from '../src/services/cron.js';

const TEST_GATEWAY_URL =
  'https://gateway.ai.cloudflare.com/v1/acct-test/focus-log/google-ai-studio';

function buildTestEnv(overrides: Partial<Env> = {}): Env {
  return {
    DB: env.DB,
    AUDIO_BUCKET: env.AUDIO_BUCKET,
    AI: env.AI,
    TEST_MIGRATIONS: env.TEST_MIGRATIONS,
    ENVIRONMENT: env.ENVIRONMENT,
    APPLE_CLIENT_IDS: env.APPLE_CLIENT_IDS,
    GOOGLE_CLIENT_IDS: env.GOOGLE_CLIENT_IDS,
    AI_GATEWAY_URL: TEST_GATEWAY_URL as Env['AI_GATEWAY_URL'],
    JWT_SIGNING_SECRET: env.JWT_SIGNING_SECRET,
    GEMINI_API_KEY: env.GEMINI_API_KEY,
    ...overrides,
  };
}

function readFetchUrl(input: RequestInfo | URL): string {
  if (typeof input === 'string') {
    return input;
  }
  if (input instanceof URL) {
    return input.href;
  }
  return input.url;
}

function parseFetchJsonBody<T>(init?: RequestInit): T {
  const raw = typeof init?.body === 'string' ? init.body : '{}';
  return JSON.parse(raw) as T;
}

function geminiJsonResponse(payload: unknown, status = 200): Response {
  return new Response(
    JSON.stringify({
      candidates: [
        {
          content: {
            parts: [{ text: JSON.stringify(payload) }],
          },
        },
      ],
      usageMetadata: {
        promptTokenCount: 120,
        candidatesTokenCount: 45,
        totalTokenCount: 165,
      },
    }),
    {
      status,
      headers: { 'Content-Type': 'application/json' },
    },
  );
}

async function createTestUser(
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

describe('Phase 2 AI Pipelines: Gemini Gateway, Whisper STT, Grounding & Privacy', () => {
  it('routes F1 propose-window through AI Gateway + Gemini and falls back cleanly on errors/schema drift', async () => {
    const token = await createTestUser('usr_ai_f1', 'on_device_preferred');
    const testEnv = buildTestEnv();

    let capturedUrl = '';
    let capturedApiKey = '';
    let capturedMimeType = '';

    const happyFetch: typeof fetch = async (input, init) => {
      capturedUrl = readFetchUrl(input);
      const headers = new Headers(init?.headers);
      capturedApiKey = headers.get('x-goog-api-key') ?? '';
      const body = parseFetchJsonBody<{
        generationConfig?: { responseMimeType?: string };
      }>(init);
      capturedMimeType = body.generationConfig?.responseMimeType ?? '';

      return geminiJsonResponse({
        session_objective: 'Draft OAuth token refresh sequence diagram and error table',
        cognitive_load: 'deep_creative',
        suggested_focus_sec: 2700,
        suggested_break_sec: 600,
        rationale: 'Sized at 45m based on high energy and deep creative focus work.',
        conflict_warning: null,
      });
    };

    const app = createApp({ aiFetch: happyFetch });
    const logSpy = vi.spyOn(console, 'log');

    const res = await app.request(
      'https://example.com/v1/ai/propose-window',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          raw_task_input: 'Secret project Alpha OAuth refresh flow',
          energy_level: 'high',
        }),
      },
      testEnv,
    );

    expect(res.status).toBe(200);
    expect(capturedUrl).toBe(`${TEST_GATEWAY_URL}/v1beta/models/gemini-2.5-flash:generateContent`);
    expect(capturedApiKey).toBe(env.GEMINI_API_KEY);
    expect(capturedMimeType).toBe('application/json');

    const proposal = (await res.json()) as {
      session_objective: string;
      suggested_focus_sec: number;
    };
    expect(proposal.session_objective).toBe(
      'Draft OAuth token refresh sequence diagram and error table',
    );
    expect(proposal.suggested_focus_sec).toBe(2700);

    const logged = logSpy.mock.calls.map((c) => c.join(' ')).join('\n');
    expect(logged).not.toContain('Secret project Alpha');
    expect(logged).not.toContain('OAuth token refresh sequence diagram');
    expect(logged).not.toContain(env.GEMINI_API_KEY);
    expect(logged).toContain('"source":"gemini"');

    // Fallback on HTTP 500, malformed JSON, and Zod-invalid output
    const failureCases: Array<() => Promise<Response>> = [
      async () => new Response('upstream error', { status: 500 }),
      async () =>
        new Response(
          JSON.stringify({
            candidates: [{ content: { parts: [{ text: '{not-valid-json' }] } }],
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        ),
      async () =>
        geminiJsonResponse({
          session_objective: 'Too short block',
          cognitive_load: 'deep_creative',
          suggested_focus_sec: 10, // violates >= 300 Zod bound
          suggested_break_sec: 300,
          rationale: 'Invalid duration',
          conflict_warning: null,
        }),
    ];

    const errorSpy = vi.spyOn(console, 'error').mockImplementation(() => {});
    for (const responder of failureCases) {
      logSpy.mockClear();
      const fallbackApp = createApp({ aiFetch: responder });
      const fbRes = await fallbackApp.request(
        'https://example.com/v1/ai/propose-window',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
          body: JSON.stringify({
            raw_task_input: 'Write API retry design doc',
            energy_level: 'medium',
          }),
        },
        testEnv,
      );
      expect(fbRes.status).toBe(200);
      const fbJson = (await fbRes.json()) as { suggested_focus_sec: number };
      expect(fbJson.suggested_focus_sec).toBeGreaterThanOrEqual(300);
      const fbLogs = logSpy.mock.calls.map((c) => c.join(' ')).join('\n');
      expect(fbLogs).toContain('ai_fallback_used');
    }

    errorSpy.mockRestore();
    logSpy.mockRestore();
  });

  it('routes F4 break-plan through Gemini and falls back on schema violations', async () => {
    const token = await createTestUser('usr_ai_f4', 'cloud_assisted');
    const testEnv = buildTestEnv();

    const happyApp = createApp({
      aiFetch: async () =>
        geminiJsonResponse({
          break_sec: 720,
          reset_prompts: [
            {
              label: 'Walk outdoors without your phone',
              duration_sec: 420,
              type: 'outdoor_or_view',
            },
            {
              label: 'Hydrate with water and stretch shoulders',
              duration_sec: 300,
              type: 'hydration_or_nutrition',
            },
          ],
          anti_scroll_nudge: 'Avoid feed scrolling so directed attention can genuinely restore.',
          recommend_longer_recovery: true,
        }),
    });

    const happyRes = await happyApp.request(
      'https://example.com/v1/ai/break-plan',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          cognitive_load: 'deep_creative',
          actual_focus_sec: 2700,
          drain_rating: 'high',
          interruption_count: 1,
          proposed_break_sec: 420,
          keep_blocklist_active_on_break: false,
        }),
      },
      testEnv,
    );
    expect(happyRes.status).toBe(200);
    const happyJson = (await happyRes.json()) as { break_sec: number; reset_prompts: unknown[] };
    expect(happyJson.break_sec).toBe(720);
    expect(happyJson.reset_prompts).toHaveLength(2);

    const errorSpy = vi.spyOn(console, 'error').mockImplementation(() => {});
    const badSchemaApp = createApp({
      aiFetch: async () =>
        geminiJsonResponse({
          break_sec: 600,
          reset_prompts: [], // violates min(2)
          anti_scroll_nudge: 'Avoid scrolling.',
          recommend_longer_recovery: false,
        }),
    });

    const fbRes = await badSchemaApp.request(
      'https://example.com/v1/ai/break-plan',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          cognitive_load: 'analytical',
          actual_focus_sec: 2400,
          drain_rating: 'medium',
          interruption_count: 0,
          proposed_break_sec: 420,
          keep_blocklist_active_on_break: true,
        }),
      },
      testEnv,
    );
    expect(fbRes.status).toBe(200);
    const fbJson = (await fbRes.json()) as { reset_prompts: unknown[] };
    expect(fbJson.reset_prompts.length).toBeGreaterThanOrEqual(2);
    errorSpy.mockRestore();
  });

  it('transcribes R2 audio via Workers AI Whisper and supports Gemini audio fallback', async () => {
    const r2Key = 'audio/usr_stt_test/int_stt_1.m4a';
    const sampleBytes = new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8]);
    await env.AUDIO_BUCKET.put(r2Key, sampleBytes, {
      httpMetadata: { contentType: 'audio/mp4' },
    });

    let capturedModel = '';
    let capturedAudioBase64 = '';
    const whisperEnv = buildTestEnv({
      AI: {
        run: async (model: string, input: { audio: string }) => {
          capturedModel = model;
          capturedAudioBase64 = input.audio;
          return { text: 'Sam called about Q3 latency, need to send p99 chart today' };
        },
      } as unknown as Ai,
    });

    const whisperRes = await transcribeAudioFromR2(whisperEnv, r2Key, {
      userId: 'usr_stt_test',
      privacyMode: 'cloud_assisted',
    });

    expect(whisperRes.ok).toBe(true);
    if (whisperRes.ok) {
      expect(whisperRes.provider).toBe('workers_ai_whisper');
      expect(whisperRes.transcript).toBe(
        'Sam called about Q3 latency, need to send p99 chart today',
      );
    }
    expect(capturedModel).toBe('@cf/openai/whisper-large-v3-turbo');
    expect(capturedAudioBase64).toBe(btoa(String.fromCharCode(...sampleBytes)));

    // Gemini audio fallback when Whisper fails
    const errorSpy = vi.spyOn(console, 'error').mockImplementation(() => {});
    const failingWhisperEnv = buildTestEnv({
      AI: {
        run: async () => {
          throw new Error('Workers AI unavailable');
        },
      } as unknown as Ai,
    });

    const geminiSttRes = await transcribeAudioFromR2(
      failingWhisperEnv,
      r2Key,
      { userId: 'usr_stt_test', privacyMode: 'cloud_assisted' },
      async (_url, init) => {
        const parsedBody = parseFetchJsonBody<{
          contents: Array<{ parts: Array<{ inlineData?: { mimeType: string; data: string } }> }>;
        }>(init);
        expect(parsedBody.contents[0]?.parts[1]?.inlineData?.mimeType).toBe('audio/mp4');
        return new Response(
          JSON.stringify({
            candidates: [
              { content: { parts: [{ text: 'Need to reply to Maya about launch timeline' }] } },
            ],
          }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        );
      },
    );

    expect(geminiSttRes.ok).toBe(true);
    if (geminiSttRes.ok) {
      expect(geminiSttRes.provider).toBe('gemini_audio');
      expect(geminiSttRes.transcript).toBe('Need to reply to Maya about launch timeline');
    }
    errorSpy.mockRestore();
  });

  it('enriches R2-uploaded interruptions via STT + Gemini F3, deduplicates open loops, and enforces QA-04 privacy', async () => {
    const token = await createTestUser('usr_f3_priv', 'on_device_preferred');
    const testEnv = buildTestEnv();
    const nowIso = new Date().toISOString();

    let geminiCalls = 0;
    let sttCalls = 0;

    const app = createApp({
      aiFetch: async () => {
        geminiCalls += 1;
        return geminiJsonResponse({
          ai_category: 'call_meeting',
          ai_summary: 'Sam called regarding Project Zephyr Q3 p99 latency.',
          ai_extracted_todos: [
            { title: 'Send Sam the Q3 p99 latency chart', due_hint: 'later today' },
          ],
          ai_reentry_brief:
            'Resume writing the API retry section (20m left); follow-up for Sam saved.',
        });
      },
      sttTranscriber: async () => {
        sttCalls += 1;
        return {
          ok: true,
          transcript: 'Sam called about Project Zephyr Q3 latency, send p99 chart later today',
          provider: 'workers_ai_whisper',
        };
      },
    });

    await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({
          focus_windows: [
            {
              id: 'fw_f3_1',
              task_title: 'Write API retry section',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2700,
              suggested_break_sec: 600,
              started_at: nowIso,
              updated_at: nowIso,
            },
          ],
          interruption_logs: [
            {
              id: 'int_f3_audio',
              focus_window_id: 'fw_f3_1',
              duration_sec: 45,
              resumed_session: true,
              created_at: nowIso,
              updated_at: nowIso,
            },
            {
              id: 'int_f3_empty',
              focus_window_id: 'fw_f3_1',
              duration_sec: 15,
              resumed_session: true,
              created_at: nowIso,
              updated_at: nowIso,
            },
          ],
        }),
      },
      testEnv,
    );

    // Missing transcript and no R2 audio returns 400 TRANSCRIPT_REQUIRED
    const missingRes = await app.request(
      'https://example.com/v1/interruptions/int_f3_empty/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({}),
      },
      testEnv,
    );
    expect(missingRes.status).toBe(400);

    // Upload R2 audio without transcript, then enrich via STT + Gemini
    const uploadRes = await app.request(
      'https://example.com/v1/interruptions/int_f3_audio/audio',
      {
        method: 'PUT',
        headers: { 'Content-Type': 'audio/mp4', Authorization: `Bearer ${token}` },
        body: new Uint8Array([11, 22, 33, 44]),
      },
      testEnv,
    );
    expect(uploadRes.status).toBe(200);

    const logSpy = vi.spyOn(console, 'log');
    const enrichRes = await app.request(
      'https://example.com/v1/interruptions/int_f3_audio/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ remaining_focus_sec: 1200, interruption_elapsed_sec: 45 }),
      },
      testEnv,
    );
    expect(enrichRes.status).toBe(200);
    expect(sttCalls).toBe(1);
    expect(geminiCalls).toBe(1);

    const enrichJson = (await enrichRes.json()) as {
      interruption_log: {
        transcript: string | null;
        ai_category: string | null;
        ai_reentry_brief: string | null;
      };
      open_loops: Array<{ title: string }>;
    };
    expect(enrichJson.interruption_log.transcript).toContain('Project Zephyr');
    expect(enrichJson.interruption_log.ai_category).toBe('call_meeting');
    expect(enrichJson.interruption_log.ai_reentry_brief).toContain('API retry section');
    expect(enrichJson.open_loops).toHaveLength(1);

    // QA-04: transcript omitted in logs when on_device_preferred
    const logsText = logSpy.mock.calls.map((c) => c.join(' ')).join('\n');
    expect(logsText).not.toContain('Project Zephyr');
    logSpy.mockRestore();

    // Replay does not duplicate open_loops
    const replayRes = await app.request(
      'https://example.com/v1/interruptions/int_f3_audio/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({}),
      },
      testEnv,
    );
    expect(replayRes.status).toBe(200);
    const replayJson = (await replayRes.json()) as { open_loops: Array<{ title: string }> };
    expect(replayJson.open_loops).toHaveLength(1);

    // Switch to on_device_only and verify 403 without calling STT or Gemini
    await app.request(
      'https://example.com/v1/me/rhythm-profile',
      {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ privacy_mode: 'on_device_only' }),
      },
      testEnv,
    );

    const sttBefore = sttCalls;
    const geminiBefore = geminiCalls;
    const blockedRes = await app.request(
      'https://example.com/v1/interruptions/int_f3_audio/enrich',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
        body: JSON.stringify({ transcript: 'blocked text' }),
      },
      testEnv,
    );
    expect(blockedRes.status).toBe(403);
    expect(sttCalls).toBe(sttBefore);
    expect(geminiCalls).toBe(geminiBefore);
  });

  it('validates F5 grounding strictly and generates grounded coaching suggestions in cron', async () => {
    const rollup: CoachingRollupInput = {
      period_start: '2026-11-28',
      period_end: '2026-12-04',
      total_windows: 4,
      completed_windows: 2,
      ended_early_windows: 2,
      planned_focus_min: 160,
      actual_focus_min: 110,
      net_focus_min: 100,
      completion_rate: 0.5,
      early_exit_rate: 0.5,
      interruptions_count: 3,
      interruption_count_by_category: { message_email: 2, call_meeting: 1 },
      interruption_count_by_hour: { '14': 3 },
      session_resume_rate: 0.3333,
      shielded_vs_unshielded_completion: {
        shielded_windows: 2,
        shielded_completion_rate: 1,
        unshielded_windows: 2,
        unshielded_completion_rate: 0,
      },
      break_completion_rate: 0.5,
      breaks_suggested: 2,
      breaks_completed: 1,
      open_todos_count: 0,
      peak_hours_utc: [9],
      high_interruption_hours_utc: [14],
    };

    const validation = validateCoachingResponse(
      {
        period_start: '2026-11-28',
        period_end: '2026-12-04',
        summary_headline: 'Shielded morning sessions had 100% completion vs 0% unshielded.',
        suggestions: [
          {
            suggestion_type: 'app_block_interval',
            title: 'Shield afternoon message distractions around 14:00 UTC',
            description: 'All 3 interruptions happened at 14:00 UTC in unshielded sessions.',
            rationale_metrics: {
              interruptions_count: 3,
              unshielded_windows: 2,
              unshielded_completion_rate: 0,
            },
            recommended_action: {
              label: 'Afternoon Shield',
              platform: 'all',
              platform_app_tokens: [],
              starts_at: '2026-12-04T14:00:00.000Z',
              ends_at: '2026-12-04T16:00:00.000Z',
              keep_active_on_break: false,
            },
          },
          {
            suggestion_type: 'window_sizing',
            title: 'Out-of-bounds focus block',
            description: 'Should be rejected for invalid focus_sec.',
            rationale_metrics: { total_windows: 4 },
            recommended_action: { cognitive_load: 'analytical', focus_sec: 120, break_sec: 300 },
          },
          {
            suggestion_type: 'open_loop_batching',
            title: 'Batch open loops',
            description: 'Should be rejected when open_todos_count is 0.',
            rationale_metrics: { open_todos_count: 0 },
            recommended_action: { batch_window_focus_sec: 900, target_open_loops: 2 },
          },
          {
            suggestion_type: 'peak_scheduling',
            title: 'Hallucinated metric test',
            description: 'Should be rejected for fabricated metric.',
            rationale_metrics: { total_windows: 4, fabricated_score: 99 },
            recommended_action: { preferred_start_hour_utc: 9, cognitive_load: 'deep_creative' },
          },
        ],
      },
      rollup,
    );

    expect(validation.validSuggestions).toHaveLength(1);
    expect(validation.validSuggestions[0]?.suggestion_type).toBe('app_block_interval');
    expect(validation.rejectedCount).toBe(3);

    // Cron integration test: eligible user vs on_device_only user
    const cloudToken = await createTestUser('usr_cron_cloud', 'cloud_assisted');
    await createTestUser('usr_cron_priv', 'on_device_only');

    const now = new Date('2026-12-04T16:00:00.000Z');
    const dayStr = '2026-12-04';
    const app = createApp();
    const testEnv = buildTestEnv();

    await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${cloudToken}` },
        body: JSON.stringify({
          focus_windows: [
            {
              id: 'fw_cron_1',
              task_title: 'Deep design 1',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2700,
              suggested_break_sec: 600,
              actual_focus_sec: 2700,
              blocklist_enabled: true,
              status: 'completed',
              started_at: `${dayStr}T09:00:00.000Z`,
              ended_at: `${dayStr}T09:45:00.000Z`,
              updated_at: `${dayStr}T09:45:00.000Z`,
            },
            {
              id: 'fw_cron_2',
              task_title: 'Deep design 2',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2400,
              suggested_break_sec: 600,
              actual_focus_sec: 2400,
              blocklist_enabled: true,
              status: 'completed',
              started_at: `${dayStr}T10:00:00.000Z`,
              ended_at: `${dayStr}T10:40:00.000Z`,
              updated_at: `${dayStr}T10:40:00.000Z`,
            },
            {
              id: 'fw_cron_3',
              task_title: 'Afternoon inbox',
              cognitive_load: 'routine_admin',
              energy_level: 'low',
              suggested_focus_sec: 1800,
              suggested_break_sec: 300,
              actual_focus_sec: 900,
              blocklist_enabled: false,
              status: 'ended_early',
              started_at: `${dayStr}T14:00:00.000Z`,
              ended_at: `${dayStr}T14:15:00.000Z`,
              updated_at: `${dayStr}T14:15:00.000Z`,
            },
          ],
          interruption_logs: [
            {
              id: 'int_cron_1',
              focus_window_id: 'fw_cron_3',
              category: 'message_email',
              duration_sec: 120,
              resumed_session: false,
              created_at: `${dayStr}T14:05:00.000Z`,
              updated_at: `${dayStr}T14:05:00.000Z`,
            },
            {
              id: 'int_cron_2',
              focus_window_id: 'fw_cron_3',
              category: 'message_email',
              duration_sec: 90,
              resumed_session: false,
              created_at: `${dayStr}T14:10:00.000Z`,
              updated_at: `${dayStr}T14:10:00.000Z`,
            },
          ],
        }),
      },
      testEnv,
    );

    let cronGeminiCalls = 0;
    const cronAiFetch: typeof fetch = async (_url, init) => {
      cronGeminiCalls += 1;
      const body = parseFetchJsonBody<{
        contents: Array<{ parts: Array<{ text: string }> }>;
      }>(init);
      const promptJson = JSON.parse(body.contents[0]?.parts[0]?.text ?? '{}') as {
        period_start: string;
        period_end: string;
      };

      return geminiJsonResponse({
        period_start: promptJson.period_start,
        period_end: promptJson.period_end,
        summary_headline: 'Shielded morning blocks succeeded; afternoon had 2 interruptions.',
        suggestions: [
          {
            suggestion_type: 'app_block_interval',
            title: 'Shield afternoon messages at 14:00 UTC',
            description: 'You had 2 interruptions at 14:00 UTC during an unshielded block.',
            rationale_metrics: {
              interruptions_count: 2,
              unshielded_windows: 1,
            },
            recommended_action: {
              label: 'Afternoon Shield',
              platform: 'all',
              platform_app_tokens: ['com.slack'],
              starts_at: `${dayStr}T14:00:00.000Z`,
              ends_at: `${dayStr}T16:00:00.000Z`,
              keep_active_on_break: false,
            },
          },
          {
            suggestion_type: 'window_sizing',
            title: 'Hallucinated suggestion',
            description: 'Invented 88% metric should be dropped by grounding validator.',
            rationale_metrics: {
              invented_metric: 88,
            },
            recommended_action: {
              cognitive_load: 'routine_admin',
              focus_sec: 1200,
              break_sec: 300,
            },
          },
        ],
      });
    };

    await runRollupAndRhythmJob(testEnv, now, { aiFetch: cronAiFetch });
    expect(cronGeminiCalls).toBe(1);

    const listRes = await app.request(
      'https://example.com/v1/coaching/suggestions',
      { headers: { Authorization: `Bearer ${cloudToken}` } },
      testEnv,
    );
    expect(listRes.status).toBe(200);
    const listed = (await listRes.json()) as {
      items: Array<{ suggestion_type: string; status: string }>;
    };
    expect(listed.items).toHaveLength(1);
    expect(listed.items[0]?.suggestion_type).toBe('app_block_interval');
    expect(listed.items[0]?.status).toBe('proposed');

    // Re-running within 24h respects cooldown and skips Gemini
    await runRollupAndRhythmJob(testEnv, new Date(now.getTime() + 60 * 60 * 1000), {
      aiFetch: cronAiFetch,
    });
    expect(cronGeminiCalls).toBe(1);
  });
});
