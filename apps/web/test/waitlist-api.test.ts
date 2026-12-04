import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import { createWebApp } from '../src/worker.js';

describe('Waitlist API Validation, D1 Persistence, Anti-Abuse & Flagship Gating', () => {
  it('stores valid signups, deduplicates emails with same referral code, and validates payloads', async () => {
    const app = createWebApp();
    const startedAt = Date.now() - 5000;

    // Invalid email -> 400
    const badRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.10',
        },
        body: JSON.stringify({
          email: 'not-an-email',
          platform: 'ios',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'true' },
    );
    expect(badRes.status).toBe(400);
    const badBody = (await badRes.json()) as { error: { code: string } };
    expect(badBody.error.code).toBe('VALIDATION_ERROR');

    // Valid signup -> 201
    const joinRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.11',
        },
        body: JSON.stringify({
          email: 'Alex@FocusLog.app',
          platform: 'ios',
          role: 'Staff Engineer',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'true' },
    );
    expect(joinRes.status).toBe(201);
    const joinBody = (await joinRes.json()) as {
      status: string;
      referralCode: string;
      platform: string;
      waitlistPosition: number;
    };
    expect(joinBody.status).toBe('joined');
    expect(joinBody.referralCode).toMatch(/^FL-[A-Z0-9]{6}$/);
    expect(joinBody.platform).toBe('ios');
    const totalRows = await env.WAITLIST_DB.prepare(
      'SELECT COUNT(*) AS count FROM waitlist_signups',
    ).first<{ count: number | string }>();
    expect(joinBody.waitlistPosition).toBeGreaterThanOrEqual(513);
    expect(joinBody.waitlistPosition).toBe(Number(totalRows?.count ?? 0) + 512);

    // Case-insensitive duplicate -> 200 already_joined with identical referral code
    const dupRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.11',
        },
        body: JSON.stringify({
          email: '  alex@focuslog.app ',
          platform: 'android',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'true' },
    );
    expect(dupRes.status).toBe(200);
    const dupBody = (await dupRes.json()) as {
      status: string;
      referralCode: string;
      platform: string;
    };
    expect(dupBody.status).toBe('already_joined');
    expect(dupBody.referralCode).toBe(joinBody.referralCode);
    expect(dupBody.platform).toBe('ios');

    const rows = await env.WAITLIST_DB.prepare(
      'SELECT COUNT(*) AS count FROM waitlist_signups WHERE email_normalized = ?',
    )
      .bind('alex@focuslog.app')
      .first<{ count: number }>();
    expect(Number(rows?.count)).toBe(1);
  });

  it('ignores honeypot bot submissions, enforces IP rate limit, and blocks signups when Flagship disables waitlist', async () => {
    const app = createWebApp();
    const startedAt = Date.now() - 5000;

    // Honeypot filled -> 200 without DB insert
    const honeypotRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.20',
        },
        body: JSON.stringify({
          email: 'bot@spam.example',
          platform: 'both',
          companyWebsite: 'https://spam.example',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'true' },
    );
    expect(honeypotRes.status).toBe(200);
    const botRow = await env.WAITLIST_DB.prepare(
      'SELECT id FROM waitlist_signups WHERE email_normalized = ?',
    )
      .bind('bot@spam.example')
      .first();
    expect(botRow).toBeNull();

    // Flagship disabled -> 503 WAITLIST_DISABLED
    const disabledRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.21',
        },
        body: JSON.stringify({
          email: 'blocked-by-flag@example.com',
          platform: 'both',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'false' },
    );
    expect(disabledRes.status).toBe(503);
    const disabledBody = (await disabledRes.json()) as { error: { code: string } };
    expect(disabledBody.error.code).toBe('WAITLIST_DISABLED');

    // Rate limit enforcement: 5 requests allowed, 6th returns 429 RATE_LIMITED
    for (let i = 0; i < 5; i += 1) {
      const okRes = await app.request(
        'https://focuslog.app/api/waitlist',
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'CF-Connecting-IP': '198.51.100.30',
          },
          body: JSON.stringify({
            email: `rate-${i}@example.com`,
            platform: 'both',
            formStartedAt: startedAt,
          }),
        },
        { ...env, WAITLIST_FLAG_OVERRIDE: 'true', WAITLIST_RATE_LIMIT_MAX: '5' },
      );
      expect(okRes.status).toBe(201);
    }

    const limitedRes = await app.request(
      'https://focuslog.app/api/waitlist',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'CF-Connecting-IP': '198.51.100.30',
        },
        body: JSON.stringify({
          email: 'rate-5@example.com',
          platform: 'both',
          formStartedAt: startedAt,
        }),
      },
      { ...env, WAITLIST_FLAG_OVERRIDE: 'true', WAITLIST_RATE_LIMIT_MAX: '5' },
    );
    expect(limitedRes.status).toBe(429);
    const limitedBody = (await limitedRes.json()) as { error: { code: string } };
    expect(limitedBody.error.code).toBe('RATE_LIMITED');
  });
});
