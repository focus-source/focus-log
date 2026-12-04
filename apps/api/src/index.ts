import { OpenAPIHono, createRoute } from '@hono/zod-openapi';
import { AppError, errorJson } from './lib/errors.js';
import { logError, logInfo } from './lib/logger.js';
import { registerAiRoutes } from './routes/ai.js';
import { registerAuthRoutes } from './routes/auth.js';
import { registerBlockRuleRoutes } from './routes/block-rules.js';
import { registerCoachingRoutes } from './routes/coaching.js';
import { registerInterruptionRoutes } from './routes/interruptions.js';
import { registerMeRoutes } from './routes/me.js';
import { registerOpenLoopRoutes } from './routes/open-loops.js';
import { registerReportRoutes } from './routes/reports.js';
import { registerSyncRoutes } from './routes/sync.js';
import { HealthResponseSchema } from './schemas/entities.js';
import { runAudioRetentionCleanupJob, runRollupAndRhythmJob } from './services/cron.js';
import type { AppDeps, AppEnv } from './types.js';

export const OPENAPI_CONFIG = {
  openapi: '3.0.3' as const,
  info: {
    title: 'Focus Log API',
    version: '1.4.0',
    description:
      'Offline-first focus window, voice interruption logging, app blocking, reporting, and AI effectiveness coaching API.',
  },
};

const healthRoute = createRoute({
  method: 'get',
  path: '/v1/health',
  tags: ['System'],
  responses: {
    200: {
      description: 'Service health check',
      content: { 'application/json': { schema: HealthResponseSchema } },
    },
  },
});

export function createApp(deps: AppDeps = {}): OpenAPIHono<AppEnv> {
  const app = new OpenAPIHono<AppEnv>({
    defaultHook: (result, c) => {
      if (!result.success) {
        return errorJson(c, 400, 'VALIDATION_ERROR', 'Request validation failed', {
          issues: result.error.issues.map((issue) => ({
            path: issue.path.join('.'),
            message: issue.message,
          })),
        });
      }
      return undefined;
    },
  });

  app.openAPIRegistry.registerComponent('securitySchemes', 'BearerAuth', {
    type: 'http',
    scheme: 'bearer',
    bearerFormat: 'JWT',
  });

  app.use('*', async (c, next) => {
    const requestId = crypto.randomUUID();
    c.set('requestId', requestId);
    await next();
    c.header('X-Request-Id', requestId);
  });

  app.onError((err, c) => {
    if (err instanceof AppError) {
      return errorJson(c, err.status, err.code, err.message, err.details);
    }
    logError('unhandled_worker_error', err, {
      requestId: c.get('requestId'),
      path: c.req.path,
      method: c.req.method,
    });
    return errorJson(c, 500, 'INTERNAL_SERVER_ERROR', 'An unexpected error occurred');
  });

  app.notFound((c) => errorJson(c, 404, 'NOT_FOUND', `Route not found: ${c.req.path}`));

  app.openapi(healthRoute, (c) =>
    c.json({ status: 'ok' as const, timestamp: new Date().toISOString() }, 200),
  );

  registerAuthRoutes(app, deps);
  registerMeRoutes(app);
  registerSyncRoutes(app);
  registerBlockRuleRoutes(app);
  registerOpenLoopRoutes(app);
  registerInterruptionRoutes(app, deps);
  registerAiRoutes(app, deps);
  registerReportRoutes(app);
  registerCoachingRoutes(app);

  app.doc('/openapi.json', OPENAPI_CONFIG);

  return app;
}

const defaultApp = createApp();

export default {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    return defaultApp.fetch(request, env, ctx);
  },

  async scheduled(controller: ScheduledController, env: Env, ctx: ExecutionContext): Promise<void> {
    logInfo('scheduled_cron_triggered', { cron: controller.cron });
    if (controller.cron === '0 3 * * *') {
      ctx.waitUntil(runAudioRetentionCleanupJob(env, new Date(controller.scheduledTime)));
    } else {
      ctx.waitUntil(runRollupAndRhythmJob(env, new Date(controller.scheduledTime)));
    }
  },
} satisfies ExportedHandler<Env>;
