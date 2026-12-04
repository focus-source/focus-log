# Focus Log

An AI-assisted mobile focus companion and SSR marketing/waitlist web application backed by Cloudflare Workers. Focus Log helps users scope structured focus windows, adapt block/break durations to cognitive load and energy, shield distracting apps, log interruptions in `<300 ms` via voice notes with open-loop extraction and re-entry briefs, and review multi-session effectiveness insights.

## Tech Stack

- **API (`apps/api`):** Cloudflare Workers (`cf` + `cloudflare.config.ts` + `@cloudflare/vite-plugin`), Hono (`@hono/zod-openapi`), Zod v4, Cloudflare D1 (SQLite), Cloudflare R2 (short-lived audio), direct Apple/Google RS256 JWKS auth + rotating refresh tokens, Cloudflare AI Gateway + Gemini + Workers AI Whisper fallback, and Workers Logs & Traces.
- **API Contract (`contracts/openapi.json`):** OpenAPI `3.0.3` exported from `apps/api` for Dart codegen.
- **Mobile (`apps/mobile`):** Flutter (Dart), Drift (offline SQLite + LWW sync outbox), Pigeon (compiled Android Kotlin & scaffolded iOS Swift bridges for `<300 ms` pre-warmed audio, lock-screen live timers, and OS app shielding), OpenAPI-generated Dart client/models (`packages/focus_log_api`), and `--dart-define=FOCUS_LOG_API_URL` environment configuration.
- **Web (`apps/web`):** React 19 + Hono Edge SSR + Tailwind CSS v4 on Cloudflare Workers (`cf` + `@cloudflare/vite-plugin`), **Cloudflare Flagship** (`waitlist_enabled` feature flag), Cloudflare D1 waitlist storage (`waitlist_signups` + SHA-256 IP rate limits), semantic HTML5, OpenGraph/Twitter tags, and `SoftwareApplication` / `WebPage` JSON-LD SEO.
- **Workspace Tooling:** `pnpm` (`12.x`) + Vite+ (`vp` CLI).

## Repository Structure

```text
focus-log/
├── docs/
│   ├── plan.md                        # Finalized 6-phase engineering plan
│   ├── qa-staging-report.md           # QA-01–QA-18 matrix & Cloudflare staging runbook
│   └── specs/                         # Product, DB/API, AI schema, onboarding, UI & QA specs
├── contracts/
│   └── openapi.json                   # Exported OpenAPI 3.0.3 contract
├── apps/
│   ├── api/                           # Cloudflare Worker API, D1 migrations, OpenAPI export & tests
│   ├── mobile/                        # Flutter client, Drift DB & Pigeon Kotlin/Swift bridges
│   └── web/                           # SSR marketing & Flagship-gated waitlist web application
├── package.json
├── pnpm-workspace.yaml
└── vite.config.ts
```

## Development Commands

Install dependencies with Vite+ (`vp`) or `pnpm`:

```bash
pnpm install
```

### API & Web Workspace Scripts (from repo root)

| Command                               | Description                                                        |
| ------------------------------------- | ------------------------------------------------------------------ |
| `pnpm run api:types`                  | Regenerate API Worker runtime & binding types (`cf workers types`) |
| `pnpm run api:check`                  | Run Oxfmt, Oxlint, and type-aware checks via `vp check`            |
| `pnpm run api:typecheck`              | Run strict TypeScript check (`tsc --noEmit`) in `apps/api`         |
| `pnpm run openapi:export`             | Export `contracts/openapi.json` (OpenAPI `3.0.3`) from Hono routes |
| `pnpm run api:test`                   | Run the API Workers/Miniflare Vitest suite (`vp test run`)         |
| `pnpm run api:dev`                    | Start local API Worker development server (`cf dev`)               |
| `pnpm run api:build:staging`          | Build `apps/api` in `staging` mode (`cf build --mode staging`)     |
| `pnpm run api:deploy:staging:dry-run` | Validate `apps/api` staging bundle & bindings without uploading    |
| `pnpm run web:types`                  | Regenerate Web Worker runtime & Flagship/D1 binding types          |
| `pnpm run web:typecheck`              | Run strict TypeScript check (`tsc --noEmit`) in `apps/web`         |
| `pnpm run web:test`                   | Run the Web SSR/SEO & Waitlist D1 Vitest suite (`vp test run`)     |
| `pnpm run web:dev`                    | Start local Web SSR dev server (`cf dev`, default port `5173`)     |
| `pnpm run web:build:staging`          | Build `apps/web` in `staging` mode (`cf build --mode staging`)     |
| `pnpm run web:deploy:staging:dry-run` | Validate `apps/web` staging bundle & bindings without uploading    |

### Mobile (`apps/mobile`)

```bash
cd apps/mobile
flutter pub get
flutter analyze
flutter test
# Build Android debug APK pointing at the staging Worker API:
flutter build apk --debug --dart-define=FOCUS_LOG_API_URL=https://focus-log-api-staging.<your-subdomain>.workers.dev
```

## Feature Flags (`apps/web`)

The waitlist experience is controlled at the edge via the Cloudflare Flagship binding (`env.FLAGS`) evaluating `waitlist_enabled` in [apps/web/src/lib/flags.ts](apps/web/src/lib/flags.ts):

- **Enabled (`true`):** Renders Hero & Footer waitlist forms + referral invite confirmation and enables `POST /api/waitlist`.
- **Disabled (`false` kill-switch):** Replaces waitlist forms with a calm paused-cohort card during SSR and returns `503 WAITLIST_DISABLED` from `POST /api/waitlist`.
- **Local / Remote Control:** When unset locally, `WAITLIST_FLAG_DEFAULT` defaults to `'true'`. Sync or toggle the flag against a Flagship app ID (`CLOUDFLARE_FLAGSHIP_APP_ID`):

```bash
# Pull remote Flagship configuration into local cf dev state
npx wrangler flagship flags pull <APP_ID> --persist-to apps/web/.cloudflare/state

# Disable or enable waitlist_enabled in local cf dev state
npx wrangler flagship flags disable waitlist_enabled --app-id <APP_ID> --local --persist-to apps/web/.cloudflare/state
npx wrangler flagship flags enable waitlist_enabled --app-id <APP_ID> --local --persist-to apps/web/.cloudflare/state
```

## Secrets & Privacy

- Store local API secrets (`JWT_SIGNING_SECRET`, `GEMINI_API_KEY`) in `apps/api/.dev.vars` (gitignored) and remote secrets via `cf deploy --secrets-file` — never hardcode or commit credentials.
- Audio uploads and cloud AI enrichment respect user `privacy_mode` (`on_device_only`, `on_device_preferred`, `cloud_assisted`), and expired R2 audio is purged daily by Cron according to `audio_retention_days` (default `7`).
- Waitlist rate limiting in `apps/web` hashes client IPs with SHA-256 (`RATE_LIMIT_SALT`) and never logs raw emails or IP addresses.

## Documentation

- [Engineering Plan](docs/plan.md)
- [Phase 6 QA Matrix & Staging Runbook](docs/qa-staging-report.md)
- [Product Specification](docs/specs/product-spec.md)
- [Cloudflare Worker API & D1 Schema](docs/specs/cloudflare_worker_api_d1_schema.md)
- [AI Prompts & JSON Schemas](docs/specs/ai-prompts-and-json-schemas.md)
- [Onboarding & Permissions Flow](docs/specs/onboarding-and-permissions-flow.md)
- [Wireframes & UI Copy](docs/specs/wireframes.md)
- [QA Test Scenarios](docs/specs/qa-test-scenarios.md)
- [Positioning & Competitive Wedge](docs/specs/positioning_competitive_wedge.md)
