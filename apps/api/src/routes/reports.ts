import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { requireAuth } from '../auth/middleware.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import {
  ReportExportJsonResponseSchema,
  ReportExportQuerySchema,
  ReportRangeQuerySchema,
  ReportSummaryResponseSchema,
} from '../schemas/reports.js';
import {
  buildExportPayload,
  buildReportSummary,
  dateDaysAgoUtc,
  exportPayloadToCsv,
} from '../services/reports.js';
import type { AppEnv } from '../types.js';

const summaryRoute = createRoute({
  method: 'get',
  path: '/v1/reports/summary',
  tags: ['Reports'],
  security: [{ BearerAuth: [] }],
  request: {
    query: ReportRangeQuerySchema,
  },
  responses: {
    200: {
      description: 'Aggregated focus, interruption, shield, and break diagnostics',
      content: { 'application/json': { schema: ReportSummaryResponseSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const exportRoute = createRoute({
  method: 'get',
  path: '/v1/reports/export',
  tags: ['Reports'],
  security: [{ BearerAuth: [] }],
  request: {
    query: ReportExportQuerySchema,
  },
  responses: {
    200: {
      description: 'Structured JSON or CSV report export',
      content: {
        'application/json': { schema: ReportExportJsonResponseSchema },
        'text/csv': { schema: z.string() },
      },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerReportRoutes(app: OpenAPIHono<AppEnv>): void {
  app.use('/v1/reports/*', requireAuth);

  app.openapi(summaryRoute, async (c) => {
    const userId = c.get('userId');
    const { range } = c.req.valid('query');
    const summary = await buildReportSummary(c.env.DB, userId, range);
    return c.json(summary, 200);
  });

  app.openapi(exportRoute, async (c) => {
    const userId = c.get('userId');
    const { format, from, to } = c.req.valid('query');
    const now = new Date();
    const toDate = to ?? now.toISOString().slice(0, 10);
    const fromDate = from ?? dateDaysAgoUtc(29, now);

    const payload = await buildExportPayload(c.env.DB, userId, fromDate, toDate, now.toISOString());

    if (format === 'csv') {
      const csv = exportPayloadToCsv(payload);
      return c.text(csv, 200, {
        'Content-Type': 'text/csv; charset=utf-8',
        'Content-Disposition': `attachment; filename="focus-log-${fromDate}-to-${toDate}.csv"`,
      });
    }

    return c.json(payload, 200);
  });
}
