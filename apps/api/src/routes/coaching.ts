import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { generateId } from '../auth/crypto.js';
import { requireAuth } from '../auth/middleware.js';
import { errorJson, parseJsonColumn, toSqliteBool } from '../lib/errors.js';
import {
  type DbAppBlockRuleRow,
  type DbCoachingSuggestionRow,
  type DbUserRhythmProfileRow,
  mapBlockRuleRow,
  mapCoachingSuggestionRow,
} from '../lib/mappers.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import {
  CoachingDecisionRequestSchema,
  CoachingDecisionResponseSchema,
  CoachingSuggestionsListResponseSchema,
} from '../schemas/reports.js';
import type { AppEnv } from '../types.js';

const IdParamSchema = z.object({
  id: z.string().min(1),
});

const listSuggestionsRoute = createRoute({
  method: 'get',
  path: '/v1/coaching/suggestions',
  tags: ['Coaching'],
  security: [{ BearerAuth: [] }],
  responses: {
    200: {
      description: 'Active and recent server-side coaching suggestions',
      content: { 'application/json': { schema: CoachingSuggestionsListResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const decisionRoute = createRoute({
  method: 'post',
  path: '/v1/coaching/suggestions/{id}/decision',
  tags: ['Coaching'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
    body: {
      required: true,
      content: { 'application/json': { schema: CoachingDecisionRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Decision recorded and reversible suggestion action applied if selected',
      content: { 'application/json': { schema: CoachingDecisionResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Suggestion not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerCoachingRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/coaching/*', requireAuth);

  app.openapi(listSuggestionsRoute, async (c) => {
    const userId = c.get('userId');
    const res = await c.env.DB.prepare(
      `SELECT * FROM coaching_suggestions
       WHERE user_id = ?
       ORDER BY created_at DESC LIMIT 20`,
    )
      .bind(userId)
      .all<DbCoachingSuggestionRow>();

    return c.json({ items: res.results.map(mapCoachingSuggestionRow) }, 200);
  });

  app.openapi(decisionRoute, async (c) => {
    const userId = c.get('userId');
    const { id } = c.req.valid('param');
    const { decision } = c.req.valid('json');

    const existing = await c.env.DB.prepare(
      'SELECT * FROM coaching_suggestions WHERE id = ? AND user_id = ?',
    )
      .bind(id, userId)
      .first<DbCoachingSuggestionRow>();

    if (!existing) {
      return errorJson(c, 404, 'SUGGESTION_NOT_FOUND', 'Coaching suggestion not found');
    }

    const nowIso = new Date().toISOString();
    await c.env.DB.prepare(
      `UPDATE coaching_suggestions
       SET status = ?, updated_at = ?
       WHERE id = ? AND user_id = ?`,
    )
      .bind(decision, nowIso, id, userId)
      .run();

    let appliedRule: ReturnType<typeof mapBlockRuleRow> | null = null;

    if (decision === 'applied') {
      const action = parseJsonColumn<Record<string, unknown>>(existing.recommended_action_json, {});

      if (existing.suggestion_type === 'app_block_interval') {
        const ruleId = generateId('rule');
        const label =
          typeof action.label === 'string' && action.label.length > 0
            ? action.label
            : existing.title;
        const platform =
          action.platform === 'ios' || action.platform === 'android' || action.platform === 'all'
            ? action.platform
            : 'all';
        const tokens = Array.isArray(action.platform_app_tokens)
          ? action.platform_app_tokens.filter((t): t is string => typeof t === 'string')
          : [];
        const startsAt = typeof action.starts_at === 'string' ? action.starts_at : null;
        const endsAt = typeof action.ends_at === 'string' ? action.ends_at : null;
        const keepActiveOnBreak = action.keep_active_on_break === true;

        await c.env.DB.prepare(
          `INSERT INTO app_block_rules (
             id, user_id, label, platform, platform_app_tokens_json, mode,
             starts_at, ends_at, keep_active_on_break, shield_attempts_count, active,
             created_at, updated_at, deleted_at
           ) VALUES (?, ?, ?, ?, ?, 'scheduled_interval', ?, ?, ?, 0, 1, ?, ?, NULL)`,
        )
          .bind(
            ruleId,
            userId,
            label,
            platform,
            JSON.stringify(tokens),
            startsAt,
            endsAt,
            toSqliteBool(keepActiveOnBreak),
            nowIso,
            nowIso,
          )
          .run();

        const createdRule = await c.env.DB.prepare('SELECT * FROM app_block_rules WHERE id = ?')
          .bind(ruleId)
          .first<DbAppBlockRuleRow>();
        if (createdRule) {
          appliedRule = mapBlockRuleRow(createdRule);
        }
      } else if (existing.suggestion_type === 'window_sizing') {
        const load = typeof action.cognitive_load === 'string' ? action.cognitive_load : null;
        const focusSec =
          typeof action.focus_sec === 'number'
            ? Math.max(300, Math.min(7200, Math.round(action.focus_sec)))
            : null;
        const breakSec =
          typeof action.break_sec === 'number'
            ? Math.max(180, Math.min(1800, Math.round(action.break_sec)))
            : 300;

        if (load && focusSec) {
          const profile = await c.env.DB.prepare(
            'SELECT preferred_block_by_load_json FROM user_rhythm_profiles WHERE user_id = ?',
          )
            .bind(userId)
            .first<Pick<DbUserRhythmProfileRow, 'preferred_block_by_load_json'>>();

          const current = parseJsonColumn<Record<string, { focus_sec: number; break_sec: number }>>(
            profile?.preferred_block_by_load_json,
            {},
          );
          current[load] = { focus_sec: focusSec, break_sec: breakSec };

          await c.env.DB.prepare(
            `UPDATE user_rhythm_profiles
             SET preferred_block_by_load_json = ?, updated_at = ?
             WHERE user_id = ?`,
          )
            .bind(JSON.stringify(current), nowIso, userId)
            .run();
        }
      }
    }

    const updated = await c.env.DB.prepare('SELECT * FROM coaching_suggestions WHERE id = ?')
      .bind(id)
      .first<DbCoachingSuggestionRow>();

    return c.json(
      {
        suggestion: mapCoachingSuggestionRow(updated!),
        applied_rule: appliedRule,
      },
      200,
    );
  });
}
