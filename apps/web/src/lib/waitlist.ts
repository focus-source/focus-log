import { z } from 'zod';
import { logError, logInfo } from './logger.js';

export const WaitlistPlatformSchema = z.enum(['ios', 'android', 'both']);
export type WaitlistPlatform = z.infer<typeof WaitlistPlatformSchema>;

export const WaitlistSubmitSchema = z.object({
  email: z
    .string()
    .trim()
    .pipe(z.email('Please enter a valid email address.'))
    .pipe(z.string().max(254, 'Email address is too long.')),
  platform: WaitlistPlatformSchema.default('both'),
  role: z
    .string()
    .trim()
    .max(80, 'Role must be 80 characters or fewer.')
    .optional()
    .or(z.literal('')),
  referredBy: z
    .string()
    .trim()
    .regex(/^FL-[A-Z0-9]{6}$/i, 'Invalid referral code format.')
    .optional()
    .or(z.literal('')),
  companyWebsite: z.string().max(200).optional(),
  formStartedAt: z.number().int().positive().optional(),
  utm: z.record(z.string().max(40), z.string().max(120)).optional(),
});

export type WaitlistSubmitInput = z.infer<typeof WaitlistSubmitSchema>;

export type WaitlistSubmissionOutcome =
  | {
      kind: 'joined';
      referralCode: string;
      platform: WaitlistPlatform;
      waitlistPosition: number;
    }
  | {
      kind: 'already_joined';
      referralCode: string;
      platform: WaitlistPlatform;
    }
  | {
      kind: 'honeypot_ignored';
      referralCode: string;
      platform: WaitlistPlatform;
    }
  | {
      kind: 'too_fast';
      message: string;
    }
  | {
      kind: 'rate_limited';
      retryAfterSec: number;
    };

export const WAITLIST_DISPLAY_OFFSET = 512;

export function toDisplayedWaitlistCount(actualCount: number): number {
  return actualCount + WAITLIST_DISPLAY_OFFSET;
}

const REFERRAL_ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
const RATE_LIMIT_WINDOW_MS = 15 * 60 * 1000;
const RATE_LIMIT_MAX_ATTEMPTS = 15;
const MIN_FORM_DWELL_MS = 600;

export function generateReferralCode(): string {
  const bytes = new Uint8Array(6);
  crypto.getRandomValues(bytes);
  let suffix = '';
  for (let i = 0; i < bytes.length; i += 1) {
    const byte = bytes[i] ?? 0;
    suffix += REFERRAL_ALPHABET[byte % REFERRAL_ALPHABET.length];
  }
  return `FL-${suffix}`;
}

export async function hashClientIp(ip: string, salt: string): Promise<string> {
  const data = new TextEncoder().encode(`${salt}:${ip}`);
  const digest = await crypto.subtle.digest('SHA-256', data);
  return Array.from(new Uint8Array(digest))
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

export async function ensureWaitlistSchema(db: D1Database): Promise<void> {
  await db.batch([
    db.prepare(
      `CREATE TABLE IF NOT EXISTS waitlist_signups (
         id TEXT PRIMARY KEY,
         email TEXT NOT NULL,
         email_normalized TEXT NOT NULL UNIQUE,
         platform TEXT NOT NULL CHECK (platform IN ('ios', 'android', 'both')),
         role TEXT,
         referral_code TEXT NOT NULL UNIQUE,
         referred_by_code TEXT,
         source_utm_json TEXT NOT NULL DEFAULT '{}',
         ip_hash TEXT,
         created_at TEXT NOT NULL
       )`,
    ),
    db.prepare(
      'CREATE INDEX IF NOT EXISTS idx_waitlist_email_norm ON waitlist_signups(email_normalized)',
    ),
    db.prepare(
      'CREATE INDEX IF NOT EXISTS idx_waitlist_referral_code ON waitlist_signups(referral_code)',
    ),
    db.prepare(
      `CREATE TABLE IF NOT EXISTS waitlist_rate_limits (
         ip_hash TEXT NOT NULL,
         created_at TEXT NOT NULL
       )`,
    ),
    db.prepare(
      'CREATE INDEX IF NOT EXISTS idx_waitlist_rate_ip_time ON waitlist_rate_limits(ip_hash, created_at)',
    ),
  ]);
}

export async function getWaitlistCount(db: D1Database): Promise<number> {
  try {
    await ensureWaitlistSchema(db);
    const row = await db
      .prepare('SELECT COUNT(*) AS count FROM waitlist_signups')
      .first<{ count: number | string }>();
    return Number(row?.count ?? 0);
  } catch (err) {
    logError('waitlist_count_failed', err);
    return 0;
  }
}

export async function submitWaitlistSignup(params: {
  db: D1Database;
  input: WaitlistSubmitInput;
  clientIp: string;
  rateLimitSalt: string;
  maxRateLimitAttempts?: number;
  nowMs?: number;
  minFormDwellMs?: number;
  webhookUrl?: string;
  waitUntil?: (promise: Promise<unknown>) => void;
}): Promise<WaitlistSubmissionOutcome> {
  await ensureWaitlistSchema(params.db);
  const nowMs = params.nowMs ?? Date.now();
  const minDwellMs = params.minFormDwellMs ?? MIN_FORM_DWELL_MS;
  const maxAttempts = params.maxRateLimitAttempts ?? RATE_LIMIT_MAX_ATTEMPTS;

  if (params.input.companyWebsite && params.input.companyWebsite.trim().length > 0) {
    logInfo('waitlist_honeypot_triggered', { platform: params.input.platform });
    return {
      kind: 'honeypot_ignored',
      referralCode: 'FL-000000',
      platform: params.input.platform,
    };
  }

  if (
    params.input.formStartedAt !== undefined &&
    nowMs - params.input.formStartedAt >= 0 &&
    nowMs - params.input.formStartedAt < minDwellMs
  ) {
    return {
      kind: 'too_fast',
      message: 'Please take a moment before submitting the form.',
    };
  }

  const ipHash = await hashClientIp(params.clientIp, params.rateLimitSalt);
  const windowStartIso = new Date(nowMs - RATE_LIMIT_WINDOW_MS).toISOString();

  await params.db
    .prepare('DELETE FROM waitlist_rate_limits WHERE created_at < ?')
    .bind(windowStartIso)
    .run();

  const recentRow = await params.db
    .prepare(
      'SELECT COUNT(*) AS attempts FROM waitlist_rate_limits WHERE ip_hash = ? AND created_at >= ?',
    )
    .bind(ipHash, windowStartIso)
    .first<{ attempts: number | string }>();

  const attempts = Number(recentRow?.attempts ?? 0);
  if (maxAttempts > 0 && attempts >= maxAttempts) {
    return {
      kind: 'rate_limited',
      retryAfterSec: 900,
    };
  }

  const nowIso = new Date(nowMs).toISOString();
  await params.db
    .prepare('INSERT INTO waitlist_rate_limits (ip_hash, created_at) VALUES (?, ?)')
    .bind(ipHash, nowIso)
    .run();

  const normalizedEmail = params.input.email.trim().toLowerCase();
  const existing = await params.db
    .prepare(
      'SELECT referral_code, platform FROM waitlist_signups WHERE email_normalized = ? LIMIT 1',
    )
    .bind(normalizedEmail)
    .first<{ referral_code: string; platform: WaitlistPlatform }>();

  if (existing) {
    logInfo('waitlist_duplicate_lookup', { platform: existing.platform });
    return {
      kind: 'already_joined',
      referralCode: existing.referral_code,
      platform: existing.platform,
    };
  }

  const signupId = `wl_${crypto.randomUUID().replaceAll('-', '')}`;
  const referralCode = generateReferralCode();
  const roleValue = params.input.role && params.input.role.length > 0 ? params.input.role : null;
  const referredByCode =
    params.input.referredBy && params.input.referredBy.length > 0
      ? params.input.referredBy.toUpperCase()
      : null;
  const utmJson = JSON.stringify(params.input.utm ?? {});

  await params.db
    .prepare(
      `INSERT INTO waitlist_signups (
         id, email, email_normalized, platform, role,
         referral_code, referred_by_code, source_utm_json, ip_hash, created_at
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    )
    .bind(
      signupId,
      params.input.email.trim(),
      normalizedEmail,
      params.input.platform,
      roleValue,
      referralCode,
      referredByCode,
      utmJson,
      ipHash,
      nowIso,
    )
    .run();

  const totalCount = await getWaitlistCount(params.db);
  logInfo('waitlist_signup_created', {
    platform: params.input.platform,
    hasRole: roleValue !== null,
    hasReferral: referredByCode !== null,
  });

  const webhookUrl = params.webhookUrl?.trim();
  if (webhookUrl && params.waitUntil) {
    params.waitUntil(
      fetch(webhookUrl, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          event: 'waitlist.joined',
          id: signupId,
          platform: params.input.platform,
          referralCode,
          referredByCode,
          createdAt: nowIso,
        }),
      }).catch((err: unknown) => {
        logError('waitlist_webhook_failed', err);
      }),
    );
  }

  return {
    kind: 'joined',
    referralCode,
    platform: params.input.platform,
    waitlistPosition: toDisplayedWaitlistCount(totalCount),
  };
}
