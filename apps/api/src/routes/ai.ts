import { OpenAPIHono, createRoute } from '@hono/zod-openapi';
import { generateBreakPlan, proposeFocusWindow } from '../ai/pipelines.js';
import { requireAuth } from '../auth/middleware.js';
import { errorJson } from '../lib/errors.js';
import { logInfo } from '../lib/logger.js';
import type { DbUserRhythmProfileRow } from '../lib/mappers.js';
import {
  BreakPlanRequestSchema,
  FocusWindowProposalSchema,
  ProposeWindowRequestSchema,
  RestorativeBreakPlanSchema,
} from '../schemas/ai.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import type { AppDeps, AppEnv } from '../types.js';

const proposeWindowRoute = createRoute({
  method: 'post',
  path: '/v1/ai/propose-window',
  tags: ['AI'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: ProposeWindowRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Proposed focus window objective, cognitive load, and duration split',
      content: { 'application/json': { schema: FocusWindowProposalSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    403: {
      description: 'Blocked by privacy_mode = on_device_only',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const breakPlanRoute = createRoute({
  method: 'post',
  path: '/v1/ai/break-plan',
  tags: ['AI'],
  security: [{ BearerAuth: [] }],
  request: {
    body: {
      required: true,
      content: { 'application/json': { schema: BreakPlanRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Restorative non-screen break prompts and anti-scroll guidance',
      content: { 'application/json': { schema: RestorativeBreakPlanSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    403: {
      description: 'Blocked by privacy_mode = on_device_only',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerAiRoutes(app: OpenAPIHono<AppEnv>, deps: AppDeps = {}): void {
  app.use('/v1/ai/*', requireAuth);

  app.openapi(proposeWindowRoute, async (c) => {
    const userId = c.get('userId');
    const requestId = c.get('requestId');
    const body = c.req.valid('json');

    const profileRow = await c.env.DB.prepare(
      'SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?',
    )
      .bind(userId)
      .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>();

    if (profileRow?.privacy_mode === 'on_device_only') {
      return errorJson(
        c,
        403,
        'PRIVACY_MODE_BLOCKED',
        'Cloud AI window proposal is disabled when privacy_mode is on_device_only',
      );
    }

    const { proposal, source } = await proposeFocusWindow(
      c.env,
      {
        raw_task_input: body.raw_task_input,
        energy_level: body.energy_level,
        available_window_sec: body.available_window_sec,
        upcoming_calendar_conflicts: body.upcoming_calendar_conflicts,
        rhythm_context: body.rhythm_context,
      },
      {
        userId,
        requestId,
        privacyMode: profileRow?.privacy_mode,
      },
      deps,
    );

    logInfo('ai_propose_window_completed', {
      userId,
      requestId,
      privacyMode: profileRow?.privacy_mode,
      source,
      raw_task_input: body.raw_task_input,
      session_objective: proposal.session_objective,
      cognitive_load: proposal.cognitive_load,
      suggested_focus_sec: proposal.suggested_focus_sec,
    });

    return c.json(proposal, 200);
  });

  app.openapi(breakPlanRoute, async (c) => {
    const userId = c.get('userId');
    const requestId = c.get('requestId');
    const body = c.req.valid('json');

    const profileRow = await c.env.DB.prepare(
      'SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?',
    )
      .bind(userId)
      .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>();

    if (profileRow?.privacy_mode === 'on_device_only') {
      return errorJson(
        c,
        403,
        'PRIVACY_MODE_BLOCKED',
        'Cloud AI break plan is disabled when privacy_mode is on_device_only',
      );
    }

    const { plan, source } = await generateBreakPlan(
      c.env,
      {
        cognitive_load: body.cognitive_load,
        actual_focus_sec: body.actual_focus_sec,
        drain_rating: body.drain_rating ?? null,
        interruption_count: body.interruption_count,
        time_of_day_local: body.time_of_day_local,
        proposed_break_sec: body.proposed_break_sec,
        keep_blocklist_active_on_break: body.keep_blocklist_active_on_break,
      },
      {
        userId,
        requestId,
        privacyMode: profileRow?.privacy_mode,
      },
      deps,
    );

    logInfo('ai_break_plan_completed', {
      userId,
      requestId,
      privacyMode: profileRow?.privacy_mode,
      source,
      break_sec: plan.break_sec,
      recommend_longer_recovery: plan.recommend_longer_recovery,
    });

    return c.json(plan, 200);
  });
}
