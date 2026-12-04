import { env, exports } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import contractDoc from '../../../contracts/openapi.json';

describe('Migrations, Health & OpenAPI 3.0.3 Contract', () => {
  it('applies all 11 D1 tables and serves /v1/health', async () => {
    const tables = await env.DB.prepare(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    ).all<{ name: string }>();

    const names = tables.results.map((r) => r.name);
    for (const expected of [
      'app_block_rules',
      'auth_identities',
      'break_sessions',
      'coaching_suggestions',
      'daily_focus_rollups',
      'focus_windows',
      'interruption_logs',
      'open_loops',
      'refresh_tokens',
      'user_rhythm_profiles',
      'users',
    ]) {
      expect(names).toContain(expected);
    }

    expect(exports.default).toBeDefined();
    const healthRes = await exports.default!.fetch('https://example.com/v1/health');
    expect(healthRes.status).toBe(200);
    const body = (await healthRes.json()) as { status: string; timestamp: string };
    expect(body.status).toBe('ok');
    expect(body.timestamp).toBeTruthy();
  });

  it('serves live OpenAPI 3.0.3 document matching contracts/openapi.json', async () => {
    const res = await exports.default!.fetch('https://example.com/openapi.json');
    expect(res.status).toBe(200);
    const liveDoc = (await res.json()) as {
      openapi: string;
      paths: Record<string, unknown>;
      components: { securitySchemes: Record<string, unknown>; schemas: Record<string, unknown> };
    };

    expect(liveDoc.openapi).toBe('3.0.3');
    expect(liveDoc.components.securitySchemes.BearerAuth).toBeDefined();
    expect(Object.keys(liveDoc.paths).length).toBe(20);
    expect(liveDoc).toEqual(contractDoc);
  });
});
