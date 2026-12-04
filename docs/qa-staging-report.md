# Focus Log — Phase 6 QA Traceability Matrix & Cloudflare Staging Runbook

This document maps the 18 MVP acceptance scenarios ([docs/specs/qa-test-scenarios.md](./specs/qa-test-scenarios.md)) to automated backend and mobile verification suites, lists remaining physical-device/macOS manual checks, and documents Cloudflare staging deployment via `cf` CLI.

---

## 1. Automated QA Coverage Matrix (`QA-01`–`QA-18`)

| ID | Scenario | Backend Coverage (`apps/api/test/`) | Mobile & Native Coverage (`apps/mobile/test/`) | Status & Notes |
| --- | --- | --- | --- | --- |
| **QA-01** | Account linking (Apple & Google) | `auth.test.ts` | `onboarding_and_settings_test.dart` | Automated + OIDC Private Relay dedup |
| **QA-02** | Optional permissions skipped | — | `onboarding_and_settings_test.dart` | Automated; Reaches Home immediately |
| **QA-03** | Mic permission denied fallback | — | `focus_and_interruption_flow_test.dart`, `native_bridges_test.dart` | Automated; text/chip fallback + Settings CTA |
| **QA-04** | Privacy mode & telemetry boundary | `audio-privacy.test.ts`, `ai-pipelines.test.ts` | `privacy_guard_test.dart`, `drift_and_sync_test.dart`, `onboarding_and_settings_test.dart` | Automated; `on_device_only` blocks cloud audio/AI |
| **QA-05** | AI window proposal & overrides | `sync.test.ts`, `ai-pipelines.test.ts` | `focus_and_interruption_flow_test.dart`, `local_heuristics_test.dart` | Automated; AI vs user override columns preserved |
| **QA-06** | Calendar conflict warning | `reports-coaching.test.ts`, `ai-pipelines.test.ts` | `focus_and_interruption_flow_test.dart`, `local_heuristics_test.dart` | Automated; non-blocking warning banner |
| **QA-07** | Lock-screen / persistent timer sync | — | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated via `InMemoryLiveTimerBridge` + `lockScreenInterruptions`; Android `FocusTimerForegroundService` Kotlin compiled |
| **QA-08** | Restorative break & anti-scroll guidance | `reports-coaching.test.ts`, `ai-pipelines.test.ts` | `focus_and_interruption_flow_test.dart`, `local_heuristics_test.dart` | Automated; non-screen prompts + anti-scroll card |
| **QA-09** | Sub-300 ms voice capture start | — | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated contract check (`startLatencyMs < 300`); Android `PrewarmedAudioRecorder` Kotlin compiled |
| **QA-10** | Auto-stop on silence & 15s cap | — | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated all 3 paths (manual tap, silence auto-stop, 15s cap without duplicates) |
| **QA-11** | Category tagging, open loops & Re-Entry Brief | `sync.test.ts`, `ai-pipelines.test.ts` | `focus_and_interruption_flow_test.dart`, `open_loops_and_insights_test.dart` | Automated; `call_meeting`, open-loop resolution, Re-Entry Brief |
| **QA-12** | End session early non-punitive path | `qa-e2e.test.ts` | `focus_and_interruption_flow_test.dart`, `qa_e2e_scenarios_test.dart` | Automated; `status = 'ended_early'`, lifts shields, recovery flow |
| **QA-13** | Short `<15m` focus block & early shield lift | `qa-e2e.test.ts` | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated contract; iOS `DeviceActivity` schedule workaround scaffolded in `AppShieldBridge.swift` |
| **QA-14** | Break shielding default vs `keep_active_on_break` | `qa-e2e.test.ts` | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated; token preservation + break lift on `finishBreak` |
| **QA-15** | Standalone timed block interval & attempts | `qa-e2e.test.ts`, `sync.test.ts` | `native_bridges_test.dart`, `qa_e2e_scenarios_test.dart` | Automated; survives focus lift, increments `shield_attempts_count` |
| **QA-16** | Offline capture & idempotent batch sync | `sync.test.ts` | `drift_and_sync_test.dart` | Automated; LWW outbox + audio upload queue + replay dedup |
| **QA-17** | Server reports, exports & coaching decisions | `reports-coaching.test.ts`, `qa-e2e.test.ts` | `open_loops_and_insights_test.dart` | Automated; summary, CSV/JSON export, apply/dismiss side effects |
| **QA-18** | Account & data deletion (`DELETE /v1/me`) | `auth.test.ts` | `onboarding_and_settings_test.dart` | Automated; D1 cascade + R2 audio object purge |

---

## 2. Manual / Device-Only Verification Checklist

Items requiring physical hardware or external vendor credentials outside this Linux build host:

1. **Android Physical Device / Emulator (`apps/mobile/android`):**
   - Grant Microphone, Notifications, Usage Access, Accessibility Service (`FocusShieldAccessibilityService`), and Battery Optimization exemptions in Android Settings.
   - Verify cold-to-prewarmed `PrewarmedAudioRecorder` `startLatencyMs < 300 ms` with `adb logcat`.
   - Verify `FocusTimerForegroundService` lock-screen countdown + `"Interrupted"` action button, and `AppShieldManager` blocking overlay on a real blocked package.
2. **iOS / macOS Build (`apps/mobile/ios`):**
   - Requires macOS + Xcode + Apple **Family Controls** distribution entitlement to compile `AppShieldBridge.swift` (`FamilyControls`, `ManagedSettings`, `DeviceActivity`) and `LiveTimerBridge.swift` (`ActivityKit`).
3. **Production OIDC Providers (`QA-01`):**
   - Configure `APPLE_CLIENT_IDS` and `GOOGLE_CLIENT_IDS` for the staging bundle ID and verify live RS256 JWKS token exchange against real Sign in with Apple / Google Sign-In tokens.

---

## 3. Cloudflare Staging Deployment Runbook (`cf` CLI)

`apps/api/cloudflare.config.ts` uses function-form `defineConfig(({ mode }) => ...)` so `cf build --mode staging` and `cf deploy --mode staging` target an isolated staging Worker (`focus-log-api-staging`) with `ENVIRONMENT = "staging"`, `focus-log-db-staging` (D1), `focus-log-audio-staging` (R2), and 100% Workers Trace sampling (`headSamplingRate: 1`).

### Prerequisites & Resource Provisioning

```bash
# 1. Authenticate cf CLI interactively (or set CLOUDFLARE_API_TOKEN + CLOUDFLARE_ACCOUNT_ID)
./apps/api/node_modules/.bin/cf auth login

# 2. Provision staging D1 database and R2 bucket (first time only)
./apps/api/node_modules/.bin/cf d1 create focus-log-db-staging
./apps/api/node_modules/.bin/cf r2 bucket create focus-log-audio-staging

# 3. Apply D1 SQL migrations to the staging database ID printed above
./apps/api/node_modules/.bin/cf d1 migrations apply <STAGING_D1_DATABASE_ID> --dir apps/api/migrations
```

### Secrets & Staging Deploy

Create an untracked `.env.staging.secrets` file (never commit it) containing:

```env
JWT_SIGNING_SECRET=<random-at-least-32-char-secret>
GEMINI_API_KEY=<google-ai-studio-gemini-key>
```

Deploy the staging Worker with secrets and inspect live logs:

```bash
# Validate build and config locally without uploading
pnpm run api:deploy:staging:dry-run

# Deploy staging Worker + upload secrets + bind focus-log-db-staging & focus-log-audio-staging
./apps/api/node_modules/.bin/cf deploy --mode staging --secrets-file apps/api/.env.staging.secrets

# Verify health endpoint and stream live JSON logs
curl https://focus-log-api-staging.<your-subdomain>.workers.dev/v1/health
npx wrangler tail focus-log-api-staging
```

### Mobile Staging Build (`FOCUS_LOG_API_URL`)

`AppDependencies.production()` reads `FOCUS_LOG_API_URL` at compile time (`--dart-define`). Build an Android staging APK pointing directly at the deployed staging Worker:

```bash
cd apps/mobile
flutter build apk --debug --dart-define=FOCUS_LOG_API_URL=https://focus-log-api-staging.<your-subdomain>.workers.dev
```
