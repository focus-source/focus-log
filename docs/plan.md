# Focus Log — Finalized Engineering Plan

## Locked Stack Decisions

1. **Mobile Client:** **Flutter (Dart)** + **Drift** (offline SQLite) + **Pigeon** (Kotlin/Swift native bridges) + **OpenAPI-generated Dart client & models** (`contracts/openapi.json`).
2. **Backend, Storage & Auth:** **Cloudflare Workers** (`cf` CLI + `cloudflare.config.ts`, **Hono** + **`@hono/zod-openapi`**) + **Cloudflare D1** + **Cloudflare R2** + **Direct Apple/Google JWKS Auth** (`users`, `auth_identities`, `refresh_tokens`), managed with **pnpm** workspaces + **Vite+ (`vp`)** (`vp install`, `vp check`, `vp test`, `vite.config.ts`).
3. **AI & Speech-to-Text:** **Cloudflare AI Gateway + Gemini** (structured JSON validated with Zod) + **Cloudflare Workers AI Whisper / Gemini audio** STT fallback when permitted by `privacy_mode`.
4. **Build Order & MVP Scope:** Execute Backend + OpenAPI + AI (Phases 0–2) first, followed by Flutter Core + Android Kotlin native modules (Phase 3–5A, testable locally on Linux + Android SDK) alongside scaffolded iOS Swift bridges (Phase 5B, ready for macOS/CI once Apple Family Controls entitlement is approved). **Calendar conflict warnings (`QA-06`)** and **ambient focus soundscapes (`F2`)** are included in MVP Phase 4.

---

## Repository Layout

```text
focus-log/
├── docs/specs/                        # Reconciled v1.4 specs
├── docs/plan.md                       # Finalized engineering plan
├── contracts/
│   └── openapi.json                   # Single-source OpenAPI 3.0.3 exported from apps/api
├── apps/
│   ├── api/                           # Cloudflare Worker (TypeScript, Hono + @hono/zod-openapi)
│   │   ├── cloudflare.config.ts       # Typed cf config (D1, R2, AI, Cron, Logs & Traces)
│   │   ├── migrations/                # 0001_initial.sql (11 tables)
│   │   ├── src/
│   │   │   ├── index.ts               # Hono OpenAPI app + scheduled() Cron handler
│   │   │   ├── schemas/               # Canonical Zod OpenAPI schemas (API + AI F1/F3/F4/F5)
│   │   │   ├── auth/                  # Apple/Google JWKS verifier, JWT signing, rotating refresh tokens
│   │   │   ├── routes/                # auth, me, ai, sync, interruptions, block-rules, open-loops, reports, coaching
│   │   │   ├── services/              # idempotent batch sync, rollups, rhythm profile, CSV/JSON export, R2 cleanup
│   │   │   └── ai/                    # Cloudflare AI Gateway + Gemini, Workers AI Whisper STT, grounding validator
│   │   └── test/                      # Vitest + @cloudflare/vitest-plugin (Miniflare)
│   └── mobile/                        # Flutter app (Dart)
│       ├── packages/focus_log_api/    # Generated Dart models + Dio/Retrofit client
│       ├── pigeons/                   # Pigeon definitions (AudioCaptureApi, LiveTimerApi, AppShieldApi)
│       ├── lib/
│       │   ├── core/                  # Secure token store, Dio refresh interceptor, privacy guards, local heuristics
│       │   ├── data/                  # Drift SQLite DB, sync outbox, offline audio queue, repositories
│       │   └── features/              # onboarding, focus_setup, active_session, interruption, break_coach, open_loops, insights, settings
│       ├── android/                   # Kotlin native bridges (AudioRecord <300ms, ForegroundService, UsageStats + AccessibilityService)
│       ├── ios/                       # Swift native bridges (AVAudioEngine, ActivityKit, FamilyControls/DeviceActivity/ManagedSettings)
│       └── test/                      # Unit, Drift DB, sync replay, and widget tests
```

---

## Phased Execution Plan & QA Mapping

- **Phase 0 — Spec Finalization & Repo Bootstrap:** Lock schema (`refresh_tokens`), specs, `.gitignore`, `pnpm-workspace.yaml`, Vite+ (`vite.config.ts`), root scripts, and `apps/api` (`cf`, Hono, Zod v4, `@cloudflare/vitest-plugin`).
- **Phase 1 — Backend Core, D1 Schema, Direct Auth & OpenAPI (`apps/api`):**
  - 11-table D1 migration + `cf workers types`.
  - Direct Apple/Google RS256 JWKS auth (`exchange`, `link` [`QA-01`], `refresh`, `logout`, `DELETE /v1/me` [`QA-18`]).
  - Offline-first idempotent `POST /v1/sync/batch` + `daily_focus_rollups` [`QA-05`, `QA-16`].
  - Block rules CRUD, Open Loops CRUD [`QA-11`], R2 audio upload [`QA-04`], reports summary/export, coaching decisions [`QA-17`], and Cron jobs (rollup/rhythm + R2 retention cleanup).
  - Export `contracts/openapi.json` (OpenAPI `3.0.3`) and verify via `@cloudflare/vitest-plugin`.
- **Phase 2 — AI Pipelines & Observability (`apps/api/src/ai`):**
  - Wire Cloudflare AI Gateway + Gemini + Workers AI Whisper fallback for F1 (`propose-window`), F3 (`enrich`), F4 (`break-plan`), and F5 (Cron coaching with grounding validator), plus `privacy_mode`-aware telemetry [`QA-04`].
- **Phase 3 — Flutter Setup, OpenAPI Codegen & Offline Data (`apps/mobile`):**
  - Verify/install Flutter SDK, generate `apps/mobile/packages/focus_log_api` from `contracts/openapi.json` (`swagger_parser` + `build_runner`), build Drift SQLite mirror + sync outbox + local heuristics [`QA-16`].
- **Phase 4 — Flutter UI & MVP Core Flows:**
  - Onboarding & Settings [`QA-01`–`QA-04`, `QA-18`], Home & Window Setup + Calendar conflicts [`QA-05`, `QA-06`], Active Focus Session + ambient soundscapes, Voice Interruption Capture & Re-Entry Brief [`QA-03`, `QA-10`–`QA-12`], Restorative Break Coach [`QA-08`], Open Loops & Insights [`QA-17`].
- **Phase 5 — Native OS Bridges via Pigeon:**
  - Track 5A (Android Kotlin): pre-warmed `AudioRecord` `<300 ms` [`QA-09`, `QA-10`], ForegroundService lock-screen timer [`QA-07`], `UsageStatsManager` + `AccessibilityService` blocking [`QA-14`, `QA-15`].
  - Track 5B (iOS Swift): `AVAudioEngine`, `ActivityKit` Live Activity [`QA-07`], `FamilyControls`/`ManagedSettings`/`DeviceActivity` [`QA-13`–`QA-15`].
- **Phase 6 — End-to-End QA (`QA-01`–`QA-18`) & Staging Deploy:**
  - Full automated + Android device verification and Cloudflare staging deployment (`cf deploy`) with Workers Logs & Traces.
