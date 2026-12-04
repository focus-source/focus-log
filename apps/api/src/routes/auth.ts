import { OpenAPIHono, createRoute } from '@hono/zod-openapi';
import { generateId, generateRefreshToken, sha256Hex, signAccessJwt } from '../auth/crypto.js';
import { requireAuth } from '../auth/middleware.js';
import { verifyOidcIdToken } from '../auth/oidc.js';
import { AppError, errorJson } from '../lib/errors.js';
import { logInfo } from '../lib/logger.js';
import {
  type DbAuthIdentityRow,
  type DbUserRhythmProfileRow,
  type DbUserRow,
  mapAuthIdentityRow,
  mapRhythmProfileRow,
  mapUserRow,
} from '../lib/mappers.js';
import {
  AuthExchangeRequestSchema,
  AuthLinkRequestSchema,
  AuthLinkResponseSchema,
  AuthLogoutRequestSchema,
  AuthLogoutResponseSchema,
  AuthRefreshRequestSchema,
  AuthRefreshResponseSchema,
  AuthSessionResponseSchema,
} from '../schemas/auth.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import type { AppDeps, AppEnv } from '../types.js';

const REFRESH_TTL_DAYS = 30;
const ACCESS_TTL_SEC = 900;

interface DbRefreshTokenRow {
  id: string;
  user_id: string;
  token_hash: string;
  device_id: string | null;
  expires_at: string;
  revoked_at: string | null;
  created_at: string;
}

async function issueRefreshToken(
  db: D1Database,
  userId: string,
  deviceId: string | undefined,
  now: Date,
): Promise<string> {
  const rawToken = generateRefreshToken();
  const tokenHash = await sha256Hex(rawToken);
  const expiresAt = new Date(now.getTime() + REFRESH_TTL_DAYS * 86400 * 1000).toISOString();

  await db
    .prepare(
      `INSERT INTO refresh_tokens (id, user_id, token_hash, device_id, expires_at, revoked_at, created_at)
       VALUES (?, ?, ?, ?, ?, NULL, ?)`,
    )
    .bind(generateId('rt'), userId, tokenHash, deviceId ?? null, expiresAt, now.toISOString())
    .run();

  return rawToken;
}

const exchangeRoute = createRoute({
  method: 'post',
  path: '/v1/auth/exchange',
  tags: ['Auth'],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: AuthExchangeRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Authenticated session',
      content: { 'application/json': { schema: AuthSessionResponseSchema } },
    },
    401: {
      description: 'Invalid OIDC token',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const linkRoute = createRoute({
  method: 'post',
  path: '/v1/auth/link',
  tags: ['Auth'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: AuthLinkRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Provider linked to authenticated user',
      content: { 'application/json': { schema: AuthLinkResponseSchema } },
    },
    401: {
      description: 'Unauthorized or invalid OIDC token',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    409: {
      description: 'Provider identity already linked to a different account',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const refreshRoute = createRoute({
  method: 'post',
  path: '/v1/auth/refresh',
  tags: ['Auth'],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: AuthRefreshRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Rotated access and refresh tokens',
      content: { 'application/json': { schema: AuthRefreshResponseSchema } },
    },
    401: {
      description: 'Invalid, expired, or reused refresh token',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const logoutRoute = createRoute({
  method: 'post',
  path: '/v1/auth/logout',
  tags: ['Auth'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: AuthLogoutRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Refresh token revoked',
      content: { 'application/json': { schema: AuthLogoutResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerAuthRoutes(app: OpenAPIHono<AppEnv>, deps: AppDeps = {}): void {
  app.openapi(exchangeRoute, async (c) => {
    const body = c.req.valid('json');
    const allowedAudiencesRaw =
      body.provider === 'apple' ? c.env.APPLE_CLIENT_IDS : c.env.GOOGLE_CLIENT_IDS;

    const claims = await verifyOidcIdToken({
      provider: body.provider,
      idToken: body.id_token,
      allowedAudiencesRaw,
      expectedNonce: body.nonce,
      jwksFetcher: deps.jwksFetcher,
    });

    const now = new Date();
    const nowIso = now.toISOString();

    const existingIdentity = await c.env.DB.prepare(
      `SELECT ai.* FROM auth_identities ai
       INNER JOIN users u ON u.id = ai.user_id
       WHERE ai.provider = ? AND ai.provider_subject = ? AND u.deleted_at IS NULL`,
    )
      .bind(claims.provider, claims.subject)
      .first<DbAuthIdentityRow>();

    let userId: string;
    if (existingIdentity) {
      userId = existingIdentity.user_id;
    } else {
      userId = generateId('usr');
      const displayName = body.display_name ?? claims.name ?? null;
      await c.env.DB.batch([
        c.env.DB.prepare(
          `INSERT INTO users (id, email, display_name, created_at, updated_at, deleted_at)
           VALUES (?, ?, ?, ?, ?, NULL)`,
        ).bind(userId, claims.email, displayName, nowIso, nowIso),
        c.env.DB.prepare(
          `INSERT INTO auth_identities (id, user_id, provider, provider_subject, provider_email, created_at)
           VALUES (?, ?, ?, ?, ?, ?)`,
        ).bind(generateId('idn'), userId, claims.provider, claims.subject, claims.email, nowIso),
        c.env.DB.prepare(
          `INSERT INTO user_rhythm_profiles (
             user_id, peak_focus_windows_json, high_interruption_hours_json,
             preferred_block_by_load_json, default_blocklist_id, privacy_mode,
             audio_retention_days, updated_at
           ) VALUES (?, '[]', '[]', '{}', NULL, 'on_device_preferred', 7, ?)`,
        ).bind(userId, nowIso),
      ]);
    }

    const [userRow, profileRow, identitiesRes] = await Promise.all([
      c.env.DB.prepare('SELECT * FROM users WHERE id = ? AND deleted_at IS NULL')
        .bind(userId)
        .first<DbUserRow>(),
      c.env.DB.prepare('SELECT * FROM user_rhythm_profiles WHERE user_id = ?')
        .bind(userId)
        .first<DbUserRhythmProfileRow>(),
      c.env.DB.prepare('SELECT * FROM auth_identities WHERE user_id = ? ORDER BY created_at ASC')
        .bind(userId)
        .all<DbAuthIdentityRow>(),
    ]);

    if (!userRow || !profileRow) {
      throw new AppError(500, 'ACCOUNT_STATE_INVALID', 'Failed to load user account after auth');
    }

    const [access, refreshToken] = await Promise.all([
      signAccessJwt(userId, c.env.JWT_SIGNING_SECRET, ACCESS_TTL_SEC),
      issueRefreshToken(c.env.DB, userId, body.device_id, now),
    ]);

    logInfo('auth_exchange_succeeded', {
      userId,
      provider: claims.provider,
      newAccount: !existingIdentity,
    });

    return c.json(
      {
        access_token: access.token,
        token_type: 'Bearer' as const,
        expires_in: access.expiresIn,
        refresh_token: refreshToken,
        user: mapUserRow(userRow),
        rhythm_profile: mapRhythmProfileRow(profileRow),
        identities: identitiesRes.results.map(mapAuthIdentityRow),
      },
      200,
    );
  });

  app.use('/v1/auth/link', requireAuth);
  app.openapi(linkRoute, async (c) => {
    const userId = c.get('userId');
    const body = c.req.valid('json');
    const allowedAudiencesRaw =
      body.provider === 'apple' ? c.env.APPLE_CLIENT_IDS : c.env.GOOGLE_CLIENT_IDS;

    const claims = await verifyOidcIdToken({
      provider: body.provider,
      idToken: body.id_token,
      allowedAudiencesRaw,
      expectedNonce: body.nonce,
      jwksFetcher: deps.jwksFetcher,
    });

    const existing = await c.env.DB.prepare(
      'SELECT * FROM auth_identities WHERE provider = ? AND provider_subject = ?',
    )
      .bind(claims.provider, claims.subject)
      .first<DbAuthIdentityRow>();

    if (existing && existing.user_id !== userId) {
      return errorJson(
        c,
        409,
        'IDENTITY_ALREADY_LINKED',
        'This provider account is already linked to another user',
      );
    }

    if (!existing) {
      await c.env.DB.prepare(
        `INSERT INTO auth_identities (id, user_id, provider, provider_subject, provider_email, created_at)
         VALUES (?, ?, ?, ?, ?, ?)`,
      )
        .bind(
          generateId('idn'),
          userId,
          claims.provider,
          claims.subject,
          claims.email,
          new Date().toISOString(),
        )
        .run();
    }

    const identitiesRes = await c.env.DB.prepare(
      'SELECT * FROM auth_identities WHERE user_id = ? ORDER BY created_at ASC',
    )
      .bind(userId)
      .all<DbAuthIdentityRow>();

    logInfo('auth_identity_linked', { userId, provider: claims.provider });

    return c.json(
      {
        linked: true,
        identities: identitiesRes.results.map(mapAuthIdentityRow),
      },
      200,
    );
  });

  app.openapi(refreshRoute, async (c) => {
    const body = c.req.valid('json');
    const tokenHash = await sha256Hex(body.refresh_token);
    const now = new Date();
    const nowIso = now.toISOString();

    const row = await c.env.DB.prepare('SELECT * FROM refresh_tokens WHERE token_hash = ?')
      .bind(tokenHash)
      .first<DbRefreshTokenRow>();

    if (!row) {
      return errorJson(c, 401, 'INVALID_REFRESH_TOKEN', 'Refresh token not recognized');
    }

    if (row.revoked_at !== null) {
      // Refresh token reuse detected — revoke active token family for this user
      await c.env.DB.prepare(
        'UPDATE refresh_tokens SET revoked_at = ? WHERE user_id = ? AND revoked_at IS NULL',
      )
        .bind(nowIso, row.user_id)
        .run();
      return errorJson(
        c,
        401,
        'REFRESH_TOKEN_REUSED',
        'Refresh token has already been rotated or revoked',
      );
    }

    if (row.expires_at <= nowIso) {
      return errorJson(c, 401, 'REFRESH_TOKEN_EXPIRED', 'Refresh token has expired');
    }

    const userRow = await c.env.DB.prepare(
      'SELECT id FROM users WHERE id = ? AND deleted_at IS NULL',
    )
      .bind(row.user_id)
      .first<{ id: string }>();

    if (!userRow) {
      return errorJson(c, 401, 'ACCOUNT_NOT_FOUND', 'Account no longer exists');
    }

    await c.env.DB.prepare(
      'UPDATE refresh_tokens SET revoked_at = ? WHERE id = ? AND revoked_at IS NULL',
    )
      .bind(nowIso, row.id)
      .run();

    const [access, nextRefresh] = await Promise.all([
      signAccessJwt(row.user_id, c.env.JWT_SIGNING_SECRET, ACCESS_TTL_SEC),
      issueRefreshToken(c.env.DB, row.user_id, body.device_id ?? row.device_id ?? undefined, now),
    ]);

    return c.json(
      {
        access_token: access.token,
        token_type: 'Bearer' as const,
        expires_in: access.expiresIn,
        refresh_token: nextRefresh,
      },
      200,
    );
  });

  app.use('/v1/auth/logout', requireAuth);
  app.openapi(logoutRoute, async (c) => {
    const userId = c.get('userId');
    const body = c.req.valid('json');
    const tokenHash = await sha256Hex(body.refresh_token);
    const nowIso = new Date().toISOString();

    const result = await c.env.DB.prepare(
      'UPDATE refresh_tokens SET revoked_at = ? WHERE token_hash = ? AND user_id = ? AND revoked_at IS NULL',
    )
      .bind(nowIso, tokenHash, userId)
      .run();

    return c.json({ revoked: (result.meta.changes ?? 0) > 0 }, 200);
  });
}
