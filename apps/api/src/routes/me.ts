import { OpenAPIHono, createRoute } from '@hono/zod-openapi';
import { requireAuth } from '../auth/middleware.js';
import { errorJson } from '../lib/errors.js';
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
  DeleteMeResponseSchema,
  MeResponseSchema,
  PatchRhythmProfileRequestSchema,
} from '../schemas/auth.js';
import { ApiErrorSchema, UserRhythmProfileSchema } from '../schemas/entities.js';
import type { AppEnv } from '../types.js';

const getMeRoute = createRoute({
  method: 'get',
  path: '/v1/me',
  tags: ['Profile'],
  security: [{ BearerAuth: [] }],
  responses: {
    200: {
      description: 'Authenticated user profile, rhythm preferences, and linked identities',
      content: { 'application/json': { schema: MeResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'User not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const patchRhythmRoute = createRoute({
  method: 'patch',
  path: '/v1/me/rhythm-profile',
  tags: ['Profile'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: PatchRhythmProfileRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Updated user rhythm & privacy profile',
      content: { 'application/json': { schema: UserRhythmProfileSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Profile not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const deleteMeRoute = createRoute({
  method: 'delete',
  path: '/v1/me',
  tags: ['Profile'],
  security: [{ BearerAuth: [] }],
  responses: {
    200: {
      description: 'Cascading account deletion and R2 audio purge completed',
      content: { 'application/json': { schema: DeleteMeResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'User not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerMeRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/me', requireAuth);
  app.use('/v1/me/*', requireAuth);

  app.openapi(getMeRoute, async (c) => {
    const userId = c.get('userId');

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
      return errorJson(c, 404, 'USER_NOT_FOUND', 'Authenticated user profile does not exist');
    }

    return c.json(
      {
        user: mapUserRow(userRow),
        rhythm_profile: mapRhythmProfileRow(profileRow),
        identities: identitiesRes.results.map(mapAuthIdentityRow),
      },
      200,
    );
  });

  app.openapi(patchRhythmRoute, async (c) => {
    const userId = c.get('userId');
    const body = c.req.valid('json');

    const existing = await c.env.DB.prepare('SELECT * FROM user_rhythm_profiles WHERE user_id = ?')
      .bind(userId)
      .first<DbUserRhythmProfileRow>();

    if (!existing) {
      return errorJson(c, 404, 'PROFILE_NOT_FOUND', 'User rhythm profile not found');
    }

    const nowIso = new Date().toISOString();
    const peakWindowsJson =
      body.peak_focus_windows !== undefined
        ? JSON.stringify(body.peak_focus_windows)
        : existing.peak_focus_windows_json;
    const highIntrHoursJson =
      body.high_interruption_hours !== undefined
        ? JSON.stringify(body.high_interruption_hours)
        : existing.high_interruption_hours_json;
    const preferredByLoadJson =
      body.preferred_block_by_load !== undefined
        ? JSON.stringify(body.preferred_block_by_load)
        : existing.preferred_block_by_load_json;
    const defaultBlocklistId =
      body.default_blocklist_id !== undefined
        ? body.default_blocklist_id
        : existing.default_blocklist_id;
    const privacyMode = body.privacy_mode ?? existing.privacy_mode;
    const audioRetentionDays = body.audio_retention_days ?? existing.audio_retention_days;

    await c.env.DB.prepare(
      `UPDATE user_rhythm_profiles
       SET peak_focus_windows_json = ?,
           high_interruption_hours_json = ?,
           preferred_block_by_load_json = ?,
           default_blocklist_id = ?,
           privacy_mode = ?,
           audio_retention_days = ?,
           updated_at = ?
       WHERE user_id = ?`,
    )
      .bind(
        peakWindowsJson,
        highIntrHoursJson,
        preferredByLoadJson,
        defaultBlocklistId,
        privacyMode,
        audioRetentionDays,
        nowIso,
        userId,
      )
      .run();

    const updated = await c.env.DB.prepare('SELECT * FROM user_rhythm_profiles WHERE user_id = ?')
      .bind(userId)
      .first<DbUserRhythmProfileRow>();

    if (!updated) {
      return errorJson(c, 404, 'PROFILE_NOT_FOUND', 'User rhythm profile not found');
    }

    return c.json(mapRhythmProfileRow(updated), 200);
  });

  app.openapi(deleteMeRoute, async (c) => {
    const userId = c.get('userId');

    const userRow = await c.env.DB.prepare('SELECT id FROM users WHERE id = ?')
      .bind(userId)
      .first<{ id: string }>();
    if (!userRow) {
      return errorJson(c, 404, 'USER_NOT_FOUND', 'User account not found');
    }

    const audioRows = await c.env.DB.prepare(
      'SELECT audio_r2_key FROM interruption_logs WHERE user_id = ? AND audio_r2_key IS NOT NULL',
    )
      .bind(userId)
      .all<{ audio_r2_key: string }>();

    const keys = audioRows.results.map((r) => r.audio_r2_key);
    if (keys.length > 0) {
      await c.env.AUDIO_BUCKET.delete(keys);
    }

    await c.env.DB.prepare('DELETE FROM users WHERE id = ?').bind(userId).run();

    logInfo('account_deleted', { userId, purgedAudioObjects: keys.length });

    return c.json(
      {
        deleted: true as const,
        purged_audio_objects: keys.length,
      },
      200,
    );
  });
}
