import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { requireAuth } from '../auth/middleware.js';
import { errorJson } from '../lib/errors.js';
import { type DbOpenLoopRow, mapOpenLoopRow } from '../lib/mappers.js';
import { ApiErrorSchema, OpenLoopSchema } from '../schemas/entities.js';
import {
  OpenLoopPatchRequestSchema,
  OpenLoopsListResponseSchema,
  OpenLoopsQuerySchema,
} from '../schemas/reports.js';
import type { AppEnv } from '../types.js';

const IdParamSchema = z.object({
  id: z.string().min(1),
});

const listOpenLoopsRoute = createRoute({
  method: 'get',
  path: '/v1/open-loops',
  tags: ['OpenLoops'],
  security: [{ BearerAuth: [] }],
  request: {
    query: OpenLoopsQuerySchema,
  },
  responses: {
    200: {
      description: 'List of user open loops extracted from interruption logs',
      content: { 'application/json': { schema: OpenLoopsListResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const patchOpenLoopRoute = createRoute({
  method: 'patch',
  path: '/v1/open-loops/{id}',
  tags: ['OpenLoops'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
    body: {
      required: true,
      content: { 'application/json': { schema: OpenLoopPatchRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Updated open loop',
      content: { 'application/json': { schema: OpenLoopSchema } },
    },
    400: {
      description: 'Invalid scheduled_window_id reference',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Open loop not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerOpenLoopRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/open-loops', requireAuth);
  app.use('/v1/open-loops/*', requireAuth);

  app.openapi(listOpenLoopsRoute, async (c) => {
    const userId = c.get('userId');
    const { status } = c.req.valid('query');

    const res = status
      ? await c.env.DB.prepare(
          `SELECT * FROM open_loops
           WHERE user_id = ? AND status = ? AND deleted_at IS NULL
           ORDER BY created_at DESC`,
        )
          .bind(userId, status)
          .all<DbOpenLoopRow>()
      : await c.env.DB.prepare(
          `SELECT * FROM open_loops
           WHERE user_id = ? AND deleted_at IS NULL
           ORDER BY created_at DESC`,
        )
          .bind(userId)
          .all<DbOpenLoopRow>();

    return c.json({ items: res.results.map(mapOpenLoopRow) }, 200);
  });

  app.openapi(patchOpenLoopRoute, async (c) => {
    const userId = c.get('userId');
    const { id } = c.req.valid('param');
    const body = c.req.valid('json');

    const existing = await c.env.DB.prepare(
      'SELECT * FROM open_loops WHERE id = ? AND user_id = ? AND deleted_at IS NULL',
    )
      .bind(id, userId)
      .first<DbOpenLoopRow>();

    if (!existing) {
      return errorJson(c, 404, 'OPEN_LOOP_NOT_FOUND', 'Open loop not found');
    }

    if (body.scheduled_window_id) {
      const targetWindow = await c.env.DB.prepare(
        'SELECT id FROM focus_windows WHERE id = ? AND user_id = ? AND deleted_at IS NULL',
      )
        .bind(body.scheduled_window_id, userId)
        .first<{ id: string }>();
      if (!targetWindow) {
        return errorJson(c, 400, 'INVALID_WINDOW_REFERENCE', 'Scheduled focus window not found');
      }
    }

    const nowIso = new Date().toISOString();
    await c.env.DB.prepare(
      `UPDATE open_loops
       SET status = ?,
           title = ?,
           due_hint = ?,
           scheduled_window_id = ?,
           updated_at = ?
       WHERE id = ? AND user_id = ?`,
    )
      .bind(
        body.status ?? existing.status,
        body.title ?? existing.title,
        body.due_hint !== undefined ? body.due_hint : existing.due_hint,
        body.scheduled_window_id !== undefined
          ? body.scheduled_window_id
          : existing.scheduled_window_id,
        nowIso,
        id,
        userId,
      )
      .run();

    const updated = await c.env.DB.prepare('SELECT * FROM open_loops WHERE id = ?')
      .bind(id)
      .first<DbOpenLoopRow>();

    return c.json(mapOpenLoopRow(updated!), 200);
  });
}
