import { OpenAPIHono, createRoute } from '@hono/zod-openapi';
import { requireAuth } from '../auth/middleware.js';
import { logInfo } from '../lib/logger.js';
import type { DbUserRhythmProfileRow } from '../lib/mappers.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import { SyncBatchRequestSchema, SyncBatchResponseSchema } from '../schemas/sync.js';
import { processSyncBatch } from '../services/sync.js';
import type { AppEnv } from '../types.js';

const syncBatchRoute = createRoute({
  method: 'post',
  path: '/v1/sync/batch',
  tags: ['Sync'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: SyncBatchRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Idempotent batch sync summary and server deltas',
      content: { 'application/json': { schema: SyncBatchResponseSchema } },
    },
    400: {
      description: 'Invalid reference or payload',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    403: {
      description: 'Cross-user ownership violation',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerSyncRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/sync/*', requireAuth);

  app.openapi(syncBatchRoute, async (c) => {
    const userId = c.get('userId');
    const body = c.req.valid('json');
    const nowIso = new Date().toISOString();

    const [profileRow, result] = await Promise.all([
      c.env.DB.prepare('SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?')
        .bind(userId)
        .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>(),
      processSyncBatch(c.env.DB, userId, body, nowIso),
    ]);

    logInfo('sync_batch_processed', {
      userId,
      privacyMode: profileRow?.privacy_mode,
      windowsCount: result.accepted_ids.focus_windows.length,
      interruptionsCount: result.accepted_ids.interruption_logs.length,
      openLoopsCount: result.accepted_ids.open_loops.length,
    });

    return c.json(result, 200);
  });
}
