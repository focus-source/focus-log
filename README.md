# Focus Log

An AI-assisted mobile focus companion backed by a Cloudflare Workers analytics and coaching engine. Focus Log helps users scope structured focus windows, adapt block/break durations to cognitive load and energy, shield distracting apps, log interruptions in `<300 ms` via voice notes with open-loop extraction and re-entry briefs, and review multi-session effectiveness insights.

## Tech Stack

- **API (`apps/api`):** Cloudflare Workers (`cf` + `cloudflare.config.ts`), Hono (`@hono/zod-openapi`), Zod v4, Cloudflare D1 (SQLite), Cloudflare R2 (short-lived audio), direct Apple/Google RS256 JWKS auth + rotating refresh tokens, Cloudflare AI Gateway + Gemini + Workers AI Whisper fallback, and Workers Logs & Traces.
- **API Contract (`contracts/openapi.json`):** OpenAPI `3.0.3` exported from `apps/api` for Dart codegen.
- **Mobile (`apps/mobile`, Phase 3+):** Flutter (Dart), Drift (offline SQLite), Pigeon (Kotlin/Swift native bridges for `<300 ms` audio, lock-screen live timers, and OS app shielding), and OpenAPI-generated Dart client/models.
- **Workspace Tooling:** `pnpm` (`12.x`) + Vite+ (`vp` CLI).

## Repository Structure

```text
focus-log/
├── docs/
│   ├── plan.md                        # Finalized 6-phase engineering plan
│   └── specs/                         # Product, DB/API, AI schema, onboarding, UI & QA specs
├── contracts/
│   └── openapi.json                   # Exported OpenAPI 3.0.3 contract
├── apps/
│   ├── api/                           # Cloudflare Worker API, D1 migrations, OpenAPI export & tests
│   └── mobile/                        # Flutter client (Phase 3+)
├── package.json
├── pnpm-workspace.yaml
└── vite.config.ts
```

## Development Commands

Install dependencies with Vite+ (`vp`):

```bash
vp install
```

Common workspace scripts (from repo root):

| Command                   | Description                                                        |
| ------------------------- | ------------------------------------------------------------------ |
| `pnpm run api:types`      | Regenerate Worker runtime & binding types via `cf workers types`   |
| `pnpm run api:check`      | Run Oxfmt, Oxlint, and type-aware checks via `vp check`            |
| `pnpm run api:typecheck`  | Run strict TypeScript check (`tsc --noEmit`) in `apps/api`         |
| `pnpm run openapi:export` | Export `contracts/openapi.json` (OpenAPI `3.0.3`) from Hono routes |
| `pnpm run api:test`       | Run the Workers/Miniflare Vitest suite (`vp test run`)             |
| `pnpm run api:dev`        | Start local Worker development server (`cf dev`)                   |

## Secrets & Privacy

- Store local development secrets (`JWT_SIGNING_SECRET`, `GEMINI_API_KEY`) in `apps/api/.dev.vars` (gitignored) and production secrets via `cf` secrets — never hardcode or commit credentials.
- Audio uploads and cloud AI enrichment respect user `privacy_mode` (`on_device_only`, `on_device_preferred`, `cloud_assisted`), and expired R2 audio is purged daily by Cron according to `audio_retention_days` (default `7`).

## Documentation

- [Engineering Plan](docs/plan.md)
- [Product Specification](docs/specs/product-spec.md)
- [Cloudflare Worker API & D1 Schema](docs/specs/cloudflare_worker_api_d1_schema.md)
- [AI Prompts & JSON Schemas](docs/specs/ai-prompts-and-json-schemas.md)
- [Onboarding & Permissions Flow](docs/specs/onboarding-and-permissions-flow.md)
- [Wireframes & UI Copy](docs/specs/wireframes.md)
- [QA Test Scenarios](docs/specs/qa-test-scenarios.md)
- [Positioning & Competitive Wedge](docs/specs/positioning_competitive_wedge.md)
