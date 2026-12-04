# AGENTS.md — Focus Log Engineering & Token-Budget Guide

Keep context lean and changes surgical. Do not load full specs or generated artifacts unless directly required.

## 1. Token-Budget & Context Hygiene

1. **Never read generated/lock files in full:** Never `read_file` whole copies of `apps/api/.cloudflare/types/index.d.ts`, `contracts/openapi.json`, `pnpm-lock.yaml`, or generated Dart API/Drift/Pigeon files. Use targeted `grep`/`rg` or narrow line ranges (`<= 120` lines) only.
2. **Load specs on demand:** Do not read all `docs/specs/*.md` upfront. Open only the single file/section needed from the routing table below.
3. **Targeted test runs while iterating:** Run one file without coverage (`./node_modules/.bin/vp -C apps/api test run test/<file>.test.ts --coverage.enabled=false`) during edits; run full `vp check` and the full test suite (with coverage) once before finishing.
4. **Batch & bound tool calls:** Batch independent reads/searches in parallel, make surgical `edit_file` changes rather than full rewrites, and avoid verbose CLI dumps.
5. **Terse subagents:** Use subagents only for broad surveys or isolated parallel tracks; instruct them to return concise bullet summaries (file paths, line ranges, decisions) instead of raw code.

## 2. Task-to-Doc Routing

| Task Area                                           | Read Only This File                                                         |
| --------------------------------------------------- | --------------------------------------------------------------------------- |
| Roadmap, stack & phase boundaries                   | `docs/plan.md`                                                              |
| D1 tables, endpoints, sync, cron jobs               | `docs/specs/cloudflare_worker_api_d1_schema.md`                             |
| AI prompts, Zod bounds & JSON schemas (F1/F3/F4/F5) | `docs/specs/ai-prompts-and-json-schemas.md`                                 |
| Mobile UI copy, onboarding & OS permissions         | `docs/specs/wireframes.md`, `docs/specs/onboarding-and-permissions-flow.md` |
| Acceptance criteria (`QA-01`–`QA-18`)               | `docs/specs/qa-test-scenarios.md`                                           |

## 3. Git & Feature-Branch Workflow

- **Always develop on a feature branch:** Never commit directly to `main`. Create/switch to a feature branch from `main` before starting work using `<type>/<short-slug>` (e.g., `feat/ai-gemini`, `fix/sync-lww`, `chore/coverage`).
- **Commits & pushes:** Use atomic Conventional Commits; never push or force-push unless explicitly requested.

## 4. Stack & Toolchain Rules

- **Package manager & runner:** Use **`pnpm`** and **Vite+ (`vp`)** (`vp install`, `vp check`, `vp test`). Never run `npm` or `yarn`.
- **Cloudflare config:** Use **`cf` CLI + `apps/api/cloudflare.config.ts`**. Never add Wrangler (`wrangler.jsonc`/`wrangler.toml`) or hand-write `Env`. Run `pnpm run api:types` (`cf workers types`) after changing bindings.
- **OpenAPI & Zod:** Keep `zod >= 4.5.0` with `@hono/zod-openapi`. Name every shared schema via `.openapi('ComponentName')` (avoid `z.any()`) so Flutter `swagger_parser` generates clean Dart models. Re-run `pnpm run openapi:export` after any route/schema edit and keep `test/openapi.test.ts` green.
- **Mobile (Phase 3+):** Flutter (Dart) + Drift (SQLite) + Pigeon (Kotlin/Swift native bridges) + generated OpenAPI Dart client in `apps/mobile/packages/focus_log_api`.

## 5. Cloudflare Workers, Auth & Privacy Invariants

- **Observability:** Keep `observability.logs` and `observability.traces` enabled in `apps/api/cloudflare.config.ts`; log structured JSON via `apps/api/src/lib/logger.ts`.
- **Privacy boundaries (`QA-04`):** Enforce `privacy_mode` (`on_device_only` returns `403` on cloud audio/AI endpoints; `on_device_preferred` redacts `transcript`, `raw_task_input`, and task titles from telemetry).
- **Workers safety:** Stream/bound request bodies (`PUT /v1/interruptions/:id/audio` capped at `2 MiB`); use Web Crypto (`crypto.randomUUID`, `crypto.getRandomValues`, `crypto.subtle`) instead of `Math.random()`; keep zero module-level mutable request state; never destructure `ctx` (`ctx.waitUntil(...)`); never use `ctx.passThroughOnException()`.
- **Auth & deletion:** Preserve cross-provider linking (`POST /v1/auth/link`, `QA-01`), refresh-token rotation with reuse revocation, and cascading `DELETE /v1/me` (D1 + R2 purge, `QA-18`).

## 6. Pre-Completion Verification

Run only the checks applicable to files changed (all 4 for `apps/api` changes):

1. `./node_modules/.bin/vp check` (Oxfmt + Oxlint + type-aware check)
2. `./apps/api/node_modules/.bin/tsc -p apps/api/tsconfig.json --noEmit`
3. `./apps/api/node_modules/.bin/tsx apps/api/scripts/export-openapi.ts` (when API routes/schemas changed)
4. `./node_modules/.bin/vp -C apps/api test run` (pass `-C apps/api`; runs offline via `remoteBindings: false` and displays code coverage)
