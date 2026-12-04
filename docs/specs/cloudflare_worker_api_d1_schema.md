# Focus Log — Cloudflare Worker API & D1 SQLite Schema

This specification defines the REST API contracts for Cloudflare Workers and the SQLite schema for Cloudflare D1, supporting offline-first batch sync, Google/Apple account linking, app block rules, voice interruption logs, detailed reporting, and server-side AI effectiveness coaching.

---

## 1. D1 SQLite Schema (`schema.sql`)

```sql
PRAGMA foreign_keys = ON;

-- 1. Core Users & Auth Provider Linking (supports Google + Apple Sign-In & account linking)
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT,
  display_name TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE TABLE IF NOT EXISTS auth_identities (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  provider TEXT NOT NULL CHECK (provider IN ('apple', 'google', 'email')),
  provider_subject TEXT NOT NULL,
  provider_email TEXT,
  created_at TEXT NOT NULL,
  UNIQUE (provider, provider_subject)
);

CREATE INDEX IF NOT EXISTS idx_auth_identities_user_id ON auth_identities(user_id);

CREATE TABLE IF NOT EXISTS refresh_tokens (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL UNIQUE,
  device_id TEXT,
  expires_at TEXT NOT NULL,
  revoked_at TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);

-- 2. User Rhythm Profile & Privacy Settings
CREATE TABLE IF NOT EXISTS user_rhythm_profiles (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  peak_focus_windows_json TEXT NOT NULL DEFAULT '[]',
  high_interruption_hours_json TEXT NOT NULL DEFAULT '[]',
  preferred_block_by_load_json TEXT NOT NULL DEFAULT '{}',
  default_blocklist_id TEXT,
  privacy_mode TEXT NOT NULL DEFAULT 'on_device_preferred' CHECK (privacy_mode IN ('on_device_only', 'on_device_preferred', 'cloud_assisted')),
  audio_retention_days INTEGER NOT NULL DEFAULT 7,
  updated_at TEXT NOT NULL
);

-- 3. App Block Rules (Focus Window linked or Scheduled Time Interval)
CREATE TABLE IF NOT EXISTS app_block_rules (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  label TEXT NOT NULL,
  platform TEXT NOT NULL CHECK (platform IN ('ios', 'android', 'all')),
  platform_app_tokens_json TEXT NOT NULL DEFAULT '[]',
  mode TEXT NOT NULL CHECK (mode IN ('focus_window', 'scheduled_interval')),
  starts_at TEXT,
  ends_at TEXT,
  keep_active_on_break INTEGER NOT NULL DEFAULT 0 CHECK (keep_active_on_break IN (0, 1)),
  shield_attempts_count INTEGER NOT NULL DEFAULT 0,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_app_block_rules_user_active ON app_block_rules(user_id, active);

-- 4. Focus Windows
CREATE TABLE IF NOT EXISTS focus_windows (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  task_title TEXT NOT NULL,
  reentry_anchor TEXT,
  cognitive_load TEXT NOT NULL CHECK (cognitive_load IN ('deep_creative', 'analytical', 'routine_admin')),
  energy_level TEXT NOT NULL CHECK (energy_level IN ('low', 'medium', 'high')),
  suggested_focus_sec INTEGER NOT NULL,
  suggested_break_sec INTEGER NOT NULL DEFAULT 300,
  actual_focus_sec INTEGER NOT NULL DEFAULT 0,
  blocklist_enabled INTEGER NOT NULL DEFAULT 0 CHECK (blocklist_enabled IN (0, 1)),
  selected_app_rule_ids_json TEXT NOT NULL DEFAULT '[]',
  status TEXT NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress', 'completed', 'ended_early')),
  drain_rating TEXT CHECK (drain_rating IN ('low', 'medium', 'high')),
  started_at TEXT NOT NULL,
  ended_at TEXT,
  ai_suggested_objective TEXT,
  ai_suggested_focus_sec INTEGER,
  ai_suggested_break_sec INTEGER,
  conflict_warning_shown INTEGER NOT NULL DEFAULT 0 CHECK (conflict_warning_shown IN (0, 1)),
  synced_at TEXT,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_focus_windows_user_started ON focus_windows(user_id, started_at);
CREATE INDEX IF NOT EXISTS idx_focus_windows_user_updated ON focus_windows(user_id, updated_at);

-- 5. Voice Interruption Logs & AI Parsing / Re-Entry Context
CREATE TABLE IF NOT EXISTS interruption_logs (
  id TEXT PRIMARY KEY,
  focus_window_id TEXT NOT NULL REFERENCES focus_windows(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  audio_r2_key TEXT,
  transcript TEXT,
  category TEXT CHECK (category IN ('call_meeting', 'message_email', 'person_walkup', 'internal_urge', 'other')),
  duration_sec INTEGER NOT NULL DEFAULT 0,
  resumed_session INTEGER NOT NULL DEFAULT 0 CHECK (resumed_session IN (0, 1)),
  created_at TEXT NOT NULL,
  ai_category TEXT CHECK (ai_category IN ('call_meeting', 'message_email', 'person_walkup', 'internal_urge', 'other')),
  ai_summary TEXT,
  ai_extracted_todos_json TEXT NOT NULL DEFAULT '[]',
  ai_reentry_brief TEXT,
  synced_at TEXT,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_interruptions_user_created ON interruption_logs(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_interruptions_window ON interruption_logs(focus_window_id);

-- 6. Open Loops (Extracted Follow-Ups)
CREATE TABLE IF NOT EXISTS open_loops (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  interruption_log_id TEXT NOT NULL REFERENCES interruption_logs(id) ON DELETE CASCADE,
  focus_window_id TEXT NOT NULL REFERENCES focus_windows(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  due_hint TEXT,
  status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'resolved', 'scheduled', 'dismissed')),
  scheduled_window_id TEXT REFERENCES focus_windows(id) ON DELETE SET NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_open_loops_user_status ON open_loops(user_id, status, created_at);
CREATE INDEX IF NOT EXISTS idx_open_loops_interruption ON open_loops(interruption_log_id);

-- 7. Restorative Break Sessions
CREATE TABLE IF NOT EXISTS break_sessions (
  id TEXT PRIMARY KEY,
  focus_window_id TEXT NOT NULL REFERENCES focus_windows(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  suggested_sec INTEGER NOT NULL,
  actual_sec INTEGER NOT NULL DEFAULT 0,
  prompt_selected TEXT,
  completed INTEGER NOT NULL DEFAULT 0 CHECK (completed IN (0, 1)),
  started_at TEXT NOT NULL,
  ended_at TEXT,
  synced_at TEXT,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_breaks_user_started ON break_sessions(user_id, started_at);

-- 8. Server-Side AI Coaching Suggestions
CREATE TABLE IF NOT EXISTS coaching_suggestions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  period_start TEXT NOT NULL,
  period_end TEXT NOT NULL,
  suggestion_type TEXT NOT NULL CHECK (suggestion_type IN (
    'window_sizing',
    'peak_scheduling',
    'app_block_interval',
    'break_restoration',
    'open_loop_batching'
  )),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  rationale_metrics_json TEXT NOT NULL DEFAULT '{}',
  recommended_action_json TEXT NOT NULL DEFAULT '{}',
  status TEXT NOT NULL DEFAULT 'proposed' CHECK (status IN ('proposed', 'applied', 'dismissed')),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_coaching_user_status ON coaching_suggestions(user_id, status, created_at);

-- 9. Pre-Aggregated Daily Rollups (for fast reporting & exports)
CREATE TABLE IF NOT EXISTS daily_focus_rollups (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  date_utc TEXT NOT NULL, -- YYYY-MM-DD
  planned_focus_sec INTEGER NOT NULL DEFAULT 0,
  actual_focus_sec INTEGER NOT NULL DEFAULT 0,
  net_focus_sec INTEGER NOT NULL DEFAULT 0,
  windows_started INTEGER NOT NULL DEFAULT 0,
  windows_completed INTEGER NOT NULL DEFAULT 0,
  windows_ended_early INTEGER NOT NULL DEFAULT 0,
  interruptions_count INTEGER NOT NULL DEFAULT 0,
  interruptions_total_sec INTEGER NOT NULL DEFAULT 0,
  interruptions_resumed INTEGER NOT NULL DEFAULT 0,
  breaks_suggested INTEGER NOT NULL DEFAULT 0,
  breaks_completed INTEGER NOT NULL DEFAULT 0,
  shield_attempts_count INTEGER NOT NULL DEFAULT 0,
  hourly_interruptions_json TEXT NOT NULL DEFAULT '{}',
  category_counts_json TEXT NOT NULL DEFAULT '{}',
  updated_at TEXT NOT NULL,
  PRIMARY KEY (user_id, date_utc)
);
```

---

## 2. Cloudflare Worker REST API Endpoints

All endpoints require a verified bearer token (`Authorization: Bearer <token>`) except `POST /v1/auth/exchange`, `POST /v1/auth/refresh`, and health checks. Every response wraps payloads consistently and scopes data strictly to the authenticated `user_id`.

### Authentication & Profile
* **`POST /v1/auth/exchange`**
  * Verifies an Apple identity token or Google ID token, resolves or creates the `users` + `auth_identities` record, and returns an access token, refresh token, and user profile.
* **`POST /v1/auth/link`**
  * Verifies a secondary Apple or Google token and links that `auth_identities` provider subject to the currently authenticated `user_id` without splitting data (even when an Apple Private Relay email differs from a Google email).
* **`POST /v1/auth/refresh`** & **`POST /v1/auth/logout`**
  * Rotates refresh tokens or revokes the active refresh session.
* **`GET /v1/me`**, **`PATCH /v1/me/rhythm-profile`**, & **`DELETE /v1/me`**
  * Fetches or updates `user_rhythm_profiles` (`privacy_mode`, `audio_retention_days`, `default_blocklist_id`, and rhythm preferences), or triggers cascading account/D1 deletion and R2 audio purge for App Store compliance.

### Interactive AI Endpoints (Cloudflare AI Gateway + Gemini)
* **`POST /v1/ai/propose-window`**
  * Accepts rough task input, `energy_level`, optional calendar conflicts, and `rhythm_context`, returning a Zod-validated `FocusWindowProposal` via Cloudflare AI Gateway + Gemini (clients use deterministic local sizing heuristics when offline or when `privacy_mode = 'on_device_only'`).
* **`POST /v1/ai/break-plan`**
  * Accepts the completed `FocusWindow` context (`cognitive_load`, `actual_focus_sec`, `drain_rating`, interruption count, `keep_blocklist_active_on_break`), returning a Zod-validated `RestorativeBreakPlan` via Cloudflare AI Gateway + Gemini (with deterministic non-screen reset fallbacks when offline or in `on_device_only` mode).

### Offline-First Batch Sync & Voice Enrichment
* **`POST /v1/sync/batch`**
  * Accepts offline-queued client mutations (`focus_windows`, `interruption_logs`, `open_loops`, `break_sessions`, `app_block_rules`) with client timestamps and `updated_at` last-write-wins/idempotent upserts.
  * Returns server-accepted IDs, server `synced_at` cursor, updated `coaching_suggestions`, and any server-computed fields.
  * **Request Body Example:**
    ```json
    {
      "last_synced_at": "2026-12-02T18:00:00.000Z",
      "focus_windows": [
        {
          "id": "fw_01J8X9...",
          "task_title": "Write API retry section",
          "reentry_anchor": "Finish error-code table",
          "cognitive_load": "deep_creative",
          "energy_level": "high",
          "suggested_focus_sec": 3000,
          "suggested_break_sec": 600,
          "actual_focus_sec": 2400,
          "blocklist_enabled": true,
          "selected_app_rule_ids": ["rule_social_1"],
          "status": "completed",
          "drain_rating": "medium",
          "started_at": "2026-12-03T04:00:00.000Z",
          "ended_at": "2026-12-03T04:45:00.000Z",
          "updated_at": "2026-12-03T04:45:00.000Z"
        }
      ],
      "interruption_logs": [
        {
          "id": "int_01J8X9...",
          "focus_window_id": "fw_01J8X9...",
          "audio_r2_key": "audio/usr_1/int_01J8X9.m4a",
          "transcript": "Sam called about Q3 latency, need to send him the p99 chart later",
          "category": "call_meeting",
          "duration_sec": 420,
          "resumed_session": true,
          "created_at": "2026-12-03T04:21:00.000Z",
          "updated_at": "2026-12-03T04:22:00.000Z"
        }
      ],
      "open_loops": [
        {
          "id": "loop_01J8X9...",
          "interruption_log_id": "int_01J8X9...",
          "focus_window_id": "fw_01J8X9...",
          "title": "Send Sam the p99 latency chart",
          "due_hint": "later today",
          "status": "open",
          "scheduled_window_id": null,
          "created_at": "2026-12-03T04:22:00.000Z",
          "updated_at": "2026-12-03T04:22:00.000Z"
        }
      ],
      "break_sessions": [],
      "app_block_rules": []
    }
    ```
* **`PUT /v1/interruptions/:id/audio`**
  * Authenticated Worker-streamed audio upload directly into the R2 bucket binding with size and MIME validation when `privacy_mode != 'on_device_only'` (optional presigned URL issuance can be added later if direct-to-R2 uploads are preferred).
* **`POST /v1/interruptions/:id/enrich`**
  * When permitted by `privacy_mode`, runs cloud STT fallback (Cloudflare Workers AI Whisper or Gemini audio) if an R2 recording is provided without a client transcript, followed by **Cloudflare AI Gateway + Gemini** extraction (`ai_category`, `ai_summary`, `ai_extracted_todos`, `ai_reentry_brief`), and creates/updates normalized `open_loops` rows before returning parsed fields to the client.

### App Block Rules & Open Loops
* **`GET /v1/block-rules`**, **`POST /v1/block-rules`**, **`PATCH /v1/block-rules/:id`**, **`DELETE /v1/block-rules/:id`**
  * Manages reusable blocklists and timed intervals (`focus_window` vs. `scheduled_interval`).
* **`GET /v1/open-loops`** & **`PATCH /v1/open-loops/:id`**
  * Lists AI-extracted follow-up items from the `open_loops` table and allows updating individual items (`status`: `open | resolved | scheduled | dismissed`, `scheduled_window_id`).

### Detailed Reporting & AI Effectiveness Coaching
* **`GET /v1/reports/summary?range=7d|30d|90d`**
  * Returns detailed metrics from `daily_focus_rollups` and raw logs:
    * Planned vs. actual vs. net focus minutes and completion/early-exit rates.
    * Breakdown by `cognitive_load` and `energy_level` (including `drain_rating` distribution).
    * Interruption counts by category, hourly/day-of-week vulnerability heatmap, average interruption duration, and session resume rate.
    * Shielded vs. unshielded window comparison and restorative break completion rate.
* **`GET /v1/reports/export?format=csv|json&from=YYYY-MM-DD&to=YYYY-MM-DD`**
  * Exports user focus windows, interruptions, open loops, breaks, and daily rollups for personal review or coaching.
* **`GET /v1/coaching/suggestions`** & **`POST /v1/coaching/suggestions/:id/decision`**
  * Lists active or recent `coaching_suggestions` (`status = 'proposed'`), and records user decisions (`{"decision": "applied" | "dismissed"}`). Applying a suggestion can automatically create/update an `app_block_rule` or update `user_rhythm_profiles` defaults.

---

## 3. Scheduled Worker Jobs (Cron Triggers)

1. **Hourly / Nightly Rollup & Rhythm Job (`0 * * * *` / `0 2 * * *`):**
   * Recomputes `daily_focus_rollups` and updates `user_rhythm_profiles` (`peak_focus_windows`, `high_interruption_hours`, `preferred_block_by_load`).
   * Generates new `coaching_suggestions` via **Cloudflare AI Gateway + Gemini** when eligibility thresholds are met, running a server-side grounding validator against D1 rollups before persisting.
   * Emits **Workers Logs & Traces** telemetry with `privacy_mode`-aware redaction (omitting raw transcripts and sensitive task text when stricter privacy modes are enabled).
2. **Audio Retention Cleanup Job (`0 3 * * *`):**
   * Deletes expired raw audio objects in R2 past `user_rhythm_profiles.audio_retention_days` (default 7 days) and clears `audio_r2_key` while keeping `transcript` and `ai_reentry_brief` intact.
