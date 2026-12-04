import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { generateId } from '../auth/crypto.js';
import { requireAuth } from '../auth/middleware.js';
import { errorJson, toSqliteBool } from '../lib/errors.js';
import { type DbAppBlockRuleRow, mapBlockRuleRow } from '../lib/mappers.js';
import { ApiErrorSchema, AppBlockRuleSchema } from '../schemas/entities.js';
import {
  BlockRuleCreateRequestSchema,
  BlockRulePatchRequestSchema,
  BlockRulesListResponseSchema,
} from '../schemas/reports.js';
import type { AppEnv } from '../types.js';

const IdParamSchema = z.object({
  id: z.string().min(1),
});

const listRulesRoute = createRoute({
  method: 'get',
  path: '/v1/block-rules',
  tags: ['BlockRules'],
  security: [{ BearerAuth: [] }],
  responses: {
    200: {
      description: 'Active and historical non-deleted app block rules',
      content: { 'application/json': { schema: BlockRulesListResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const createRuleRoute = createRoute({
  method: 'post',
  path: '/v1/block-rules',
  tags: ['BlockRules'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: BlockRuleCreateRequestSchema } },
    },
  },
  responses: {
    201: {
      description: 'Created app block rule',
      content: { 'application/json': { schema: AppBlockRuleSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const patchRuleRoute = createRoute({
  method: 'patch',
  path: '/v1/block-rules/{id}',
  tags: ['BlockRules'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
    body: {
      required: true,
      content: { 'application/json': { schema: BlockRulePatchRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Updated app block rule',
      content: { 'application/json': { schema: AppBlockRuleSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Rule not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const deleteRuleRoute = createRoute({
  method: 'delete',
  path: '/v1/block-rules/{id}',
  tags: ['BlockRules'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
  },
  responses: {
    200: {
      description: 'Soft-deleted app block rule',
      content: {
        'application/json': {
          schema: z.object({ deleted: z.literal(true), id: z.string() }),
        },
      },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Rule not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerBlockRuleRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/block-rules', requireAuth);
  app.use('/v1/block-rules/*', requireAuth);

  app.openapi(listRulesRoute, async (c) => {
    const userId = c.get('userId');
    const res = await c.env.DB.prepare(
      `SELECT * FROM app_block_rules
       WHERE user_id = ? AND deleted_at IS NULL
       ORDER BY created_at DESC`,
    )
      .bind(userId)
      .all<DbAppBlockRuleRow>();

    return c.json({ items: res.results.map(mapBlockRuleRow) }, 200);
  });

  app.openapi(createRuleRoute, async (c) => {
    const userId = c.get('userId');
    const body = c.req.valid('json');
    const nowIso = new Date().toISOString();
    const id = body.id ?? generateId('rule');

    await c.env.DB.prepare(
      `INSERT INTO app_block_rules (
         id, user_id, label, platform, platform_app_tokens_json, mode,
         starts_at, ends_at, keep_active_on_break, shield_attempts_count, active,
         created_at, updated_at, deleted_at
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, NULL)`,
    )
      .bind(
        id,
        userId,
        body.label,
        body.platform,
        JSON.stringify(body.platform_app_tokens),
        body.mode,
        body.starts_at ?? null,
        body.ends_at ?? null,
        toSqliteBool(body.keep_active_on_break),
        toSqliteBool(body.active),
        nowIso,
        nowIso,
      )
      .run();

    const created = await c.env.DB.prepare('SELECT * FROM app_block_rules WHERE id = ?')
      .bind(id)
      .first<DbAppBlockRuleRow>();

    return c.json(mapBlockRuleRow(created!), 201);
  });

  app.openapi(patchRuleRoute, async (c) => {
    const userId = c.get('userId');
    const { id } = c.req.valid('param');
    const body = c.req.valid('json');

    const existing = await c.env.DB.prepare(
      'SELECT * FROM app_block_rules WHERE id = ? AND user_id = ? AND deleted_at IS NULL',
    )
      .bind(id, userId)
      .first<DbAppBlockRuleRow>();

    if (!existing) {
      return errorJson(c, 404, 'BLOCK_RULE_NOT_FOUND', 'App block rule not found');
    }

    const nowIso = new Date().toISOString();
    await c.env.DB.prepare(
      `UPDATE app_block_rules
       SET label = ?,
           platform = ?,
           platform_app_tokens_json = ?,
           mode = ?,
           starts_at = ?,
           ends_at = ?,
           keep_active_on_break = ?,
           shield_attempts_count = ?,
           active = ?,
           updated_at = ?
       WHERE id = ? AND user_id = ?`,
    )
      .bind(
        body.label ?? existing.label,
        body.platform ?? existing.platform,
        body.platform_app_tokens !== undefined
          ? JSON.stringify(body.platform_app_tokens)
          : existing.platform_app_tokens_json,
        body.mode ?? existing.mode,
        body.starts_at !== undefined ? body.starts_at : existing.starts_at,
        body.ends_at !== undefined ? body.ends_at : existing.ends_at,
        body.keep_active_on_break !== undefined
          ? toSqliteBool(body.keep_active_on_break)
          : existing.keep_active_on_break,
        body.shield_attempts_count ?? existing.shield_attempts_count,
        body.active !== undefined ? toSqliteBool(body.active) : existing.active,
        nowIso,
        id,
        userId,
      )
      .run();

    const updated = await c.env.DB.prepare('SELECT * FROM app_block_rules WHERE id = ?')
      .bind(id)
      .first<DbAppBlockRuleRow>();

    return c.json(mapBlockRuleRow(updated!), 200);
  });

  app.openapi(deleteRuleRoute, async (c) => {
    const userId = c.get('userId');
    const { id } = c.req.valid('param');
    const nowIso = new Date().toISOString();

    const res = await c.env.DB.prepare(
      `UPDATE app_block_rules
       SET deleted_at = ?, active = 0, updated_at = ?
       WHERE id = ? AND user_id = ? AND deleted_at IS NULL`,
    )
      .bind(nowIso, nowIso, id, userId)
      .run();

    if ((res.meta.changes ?? 0) === 0) {
      return errorJson(c, 404, 'BLOCK_RULE_NOT_FOUND', 'App block rule not found');
    }

    return c.json({ deleted: true as const, id }, 200);
  });
}
