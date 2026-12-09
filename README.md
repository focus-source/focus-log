# Focus Log

An AI-assisted mobile focus companion and SSR marketing/waitlist web application backed by Cloudflare Workers. Focus Log helps users scope structured focus windows, adapt block/break durations to cognitive load and energy, shield distracting apps, log interruptions in `<300 ms` via voice notes with open-loop extraction and re-entry briefs, and review multi-session effectiveness insights.

## Tech Stack

- **API (`apps/api`):** Cloudflare Workers (`cf` + `cloudflare.config.ts` + `@cloudflare/vite-plugin`), Hono (`@hono/zod-openapi`), Zod v4, Cloudflare D1 (SQLite), Cloudflare R2 (short-lived audio), direct Apple/Google RS256 JWKS auth + rotating refresh tokens, Cloudflare AI Gateway + Gemini + Workers AI Whisper fallback, and Workers Logs & Traces.
- **API Contract (`contracts/openapi.json`):** OpenAPI `3.0.3` exported from `apps/api` for Dart codegen.
- **Mobile (`apps/mobile`):** Flutter (Dart), Drift (offline SQLite + LWW sync outbox + lifecycle auto-sync), Pigeon (compiled Android Kotlin & scaffolded iOS Swift bridges for `<300 ms` pre-warmed audio, lock-screen live timers, installed-app package shielding, and OS calendar conflict reading), `just_audio` (bundled seamless OGG ambient soundscapes), OpenAPI-generated Dart client/models (`packages/focus_log_api`), and `--dart-define` environment/auth configuration.
- **Web (`apps/web`):** React 19 + Hono Edge SSR + Tailwind CSS v4 on Cloudflare Workers (`cf` + `@cloudflare/vite-plugin`), **Cloudflare Flagship** (`waitlist_enabled` feature flag), Cloudflare D1 waitlist storage (`waitlist_signups` + SHA-256 IP rate limits), semantic HTML5, OpenGraph/Twitter tags, and `SoftwareApplication` / `WebPage` JSON-LD SEO.
- **Workspace Tooling:** `pnpm` (`12.x`) + Vite+ (`vp` CLI).

## Prerequisites

- **Node.js `22+`** & **`pnpm 12.x`** (workspace uses Vite+ `vp` CLI — do not use `npm` or `yarn`).
- **Flutter SDK (stable)** & **Dart SDK** for `apps/mobile`.
- **Java 17** & **Android SDK** (`platform-tools`/`adb`, `emulator`) for local Android builds and virtual/real device E2E tests.
- **Optional — `patrol_cli`** (`dart pub global activate patrol_cli`) for Tier B OS-level E2E tests (permission dialogs, notification shade, and cross-app shield checks).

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
│   ├── mobile/                        # Flutter client, Drift DB, Pigeon bridges & device E2E suites
│   └── web/                           # SSR marketing & Flagship-gated waitlist web application
├── .github/workflows/
│   ├── ci.yml                         # PR/push CI for API, Web, and Mobile unit/widget tests
│   └── mobile-e2e.yml                 # Nightly (02:00 UTC) & manual Android AVD E2E workflow
├── package.json
├── pnpm-workspace.yaml
└── vite.config.ts
```

## Developer Quickstart

### 1. Install Dependencies

```bash
# Root + API + Web workspaces
pnpm install

# Mobile OpenAPI client + Flutter app
(cd apps/mobile/packages/focus_log_api && dart pub get)
(cd apps/mobile && flutter pub get)
```

### 2. Local Development Servers

```bash
# Terminal 1: Start Cloudflare Worker API locally (http://localhost:8787)
pnpm run api:dev

# Terminal 2: Start SSR Marketing & Waitlist Web App locally (http://localhost:5173)
pnpm run web:dev

# Terminal 3: Run Flutter app on Android emulator pointing at local Worker API
cd apps/mobile
flutter run \
  --dart-define=FOCUS_LOG_API_URL=http://10.0.2.2:8787 \
  --dart-define=FOCUS_LOG_AUTH_MODE=dev
```

> **Note:** On Android emulators, `10.0.2.2` maps to the host machine's `localhost`. For a physical Android device over USB, run `adb reverse tcp:8787 tcp:8787` and pass `--dart-define=FOCUS_LOG_API_URL=http://127.0.0.1:8787`.

### 3. API & Web Workspace Scripts (from repo root)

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

### 4. Mobile Code Generation & Checks (`apps/mobile`)

```bash
cd apps/mobile

# Regenerate Pigeon native bridges (Dart, Android Kotlin, iOS Swift) after editing pigeons/native_bridges.dart
dart run pigeon --input pigeons/native_bridges.dart

# Regenerate Drift SQLite database code after editing lib/data/db/tables.dart
dart run build_runner build --delete-conflicting-outputs

# Static analysis & unit/widget tests
flutter analyze
flutter test

# Build Android debug APK pointing at the staging Worker API
flutter build apk --debug --dart-define=FOCUS_LOG_API_URL=https://focus-log-api-staging.<your-subdomain>.workers.dev
```

> **Proxy tip:** If your local shell exports `HTTP_PROXY` / `HTTPS_PROXY`, set `NO_PROXY=127.0.0.1,localhost` when running `flutter test` or `integration_test` so the Flutter VM service loopback WebSocket connects directly.

### 5. Automated Device E2E Testing (Virtual & Real Android Devices)

Focus Log uses a two-tier device E2E harness driven by [apps/mobile/scripts/run_android_e2e.sh](apps/mobile/scripts/run_android_e2e.sh):

- **Tier A (`integration_test/focus_log_e2e_test.dart`):** Runs inside Flutter on an Android AVD or physical USB device with real `AppDependencies.production()`, Drift SQLite, Android `PackageManager` app enumeration, `AppShieldManager`, `CalendarBridge`, `just_audio` seamless OGG soundscapes (`apps/mobile/assets/audio/`), and `<300 ms` `PrewarmedAudioRecorder`.
- **Tier B (`patrol_test/os_flows_test.dart` + `adb-os`):** Exercises OS-level surfaces outside the Flutter view (runtime permission dialogs, lock-screen/notification shade `"Interrupted"` action, and `FocusShieldAccessibilityService`).

```bash
# List available AVDs and connected ADB devices
emulator -list-avds
adb devices

# Start an AVD (example)
emulator -avd Pixel_7_Pro -no-boot-anim -gpu auto &

# Run Tier A Flutter integration_test on the connected AVD or USB device
./apps/mobile/scripts/run_android_e2e.sh --mode integration

# Run Tier B ADB OS-surface checks (grants permissions & enables FocusShieldAccessibilityService)
./apps/mobile/scripts/run_android_e2e.sh --mode adb-os

# Run Tier B Patrol OS-level E2E suite (requires: dart pub global activate patrol_cli)
./apps/mobile/scripts/run_android_e2e.sh --mode patrol

# Run all E2E suites targeting a specific device serial and API URL
./apps/mobile/scripts/run_android_e2e.sh \
  --device <adb-serial> \
  --mode all \
  --api-url http://10.0.2.2:8787
```

Automated emulator E2E also runs in GitHub Actions via [.github/workflows/mobile-e2e.yml](.github/workflows/mobile-e2e.yml) nightly at `02:00 UTC` and on manual `workflow_dispatch`.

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
