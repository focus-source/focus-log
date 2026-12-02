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

-- 2. User Rhythm Profile & Privacy Settings
CREATE TABLE IF NOT EXISTS user_rhythm_profiles (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  peak_focus_windows_json TEXT NOT NULL DEFAULT '[]',
  high_interruption_hours_json TEXT NOT NULL DEFAULT '[]',
  preferred_block_by_load_json TEXT NOT NULL DEFAULT '{}',
  default_blocklist_id TEXT,
  privacy_mode TEXT NOT NULL DEFAULT 'balanced' CHECK (privacy_mode IN ('on_device_only', 'balanced', 'cloud_ai')),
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
  extracted_todo TEXT,
  duration_sec INTEGER NOT NULL DEFAULT 0,
  resumed_session INTEGER NOT NULL DEFAULT 0 CHECK (resumed_session IN (0, 1)),
  created_at TEXT NOT NULL,
  ai_category TEXT CHECK (ai_category IN ('call_meeting', 'message_email', 'person_walkup', 'internal_urge', 'other')),
  ai_summary TEXT,
  ai_extracted_todos_json TEXT NOT NULL DEFAULT '[]',
  ai_reentry_brief TEXT,
  todo_resolved INTEGER NOT NULL DEFAULT 0 CHECK (todo_resolved IN (0, 1)),
  synced_at TEXT,
  updated_at TEXT NOT NULL,
  deleted_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_interruptions_user_created ON interruption_logs(user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_interruptions_window ON interruption_logs(focus_window_id);
CREATE INDEX IF NOT EXISTS idx_interruptions_todos_open ON interruption_logs(user_id, todo_resolved);

-- 6. Restorative Break Sessions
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

-- 7. Server-Side AI Coaching Suggestions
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

-- 8. Pre-Aggregated Daily Rollups (for fast reporting & exports)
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

All endpoints require a verified bearer token (`Authorization: Bearer <token>`) except `POST /v1/auth/exchange` and health checks. Every response wraps payloads consistently and scopes data strictly to the authenticated `user_id`.

### Authentication & Profile
* **`POST /v1/auth/exchange`**
  * Verifies an Apple identity token or Google ID token, links or creates the `users` + `auth_identities` record, and returns a session token + user profile.
* **`GET /v1/me`** & **`PATCH /v1/me/rhythm-profile`**
  * Fetches or updates `user_rhythm_profiles` (`privacy_mode`, `audio_retention_days`, `default_blocklist_id`, and rhythm preferences).

### Offline-First Batch Sync & Voice Enrichment
* **`POST /v1/sync/batch`**
  * Accepts offline-queued client mutations (`focus_windows`, `interruption_logs`, `break_sessions`, `app_block_rules`) with client timestamps and `updated_at` last-write-wins/idempotent upserts.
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
          "extracted_todo": "Send Sam the p99 latency chart",
          "duration_sec": 420,
          "resumed_session": true,
          "created_at": "2026-12-03T04:21:00.000Z",
          "updated_at": "2026-12-03T04:22:00.000Z"
        }
      ],
      "break_sessions": [],
      "app_block_rules": []
    }
    ```
* **`POST /v1/interruptions/:id/audio-upload-url`**
  * Returns a short-lived signed upload target/key in Cloudflare R2 when `privacy_mode != 'on_device_only'` and the client wants server-side transcription/AI enrichment.
* **`POST /v1/interruptions/:id/enrich`**
  * Runs AI categorization, summary, open-loop `ai_extracted_todos`, and `ai_reentry_brief` generation on a transcript or uploaded audio file, returning the parsed fields to the client.

### App Block Rules & Open Loops
* **`GET /v1/block-rules`**, **`POST /v1/block-rules`**, **`PATCH /v1/block-rules/:id`**, **`DELETE /v1/block-rules/:id`**
  * Manages reusable blocklists and timed intervals (`focus_window` vs. `scheduled_interval`).
* **`GET /v1/open-loops`** & **`PATCH /v1/open-loops/:id`**
  * Lists AI-extracted follow-up tasks from `interruption_logs` and allows marking items resolved (`todo_resolved = true`) or scheduling them into a future focus window.

### Detailed Reporting & AI Effectiveness Coaching
* **`GET /v1/reports/summary?range=7d|30d|90d`**
  * Returns detailed metrics from `daily_focus_rollups` and raw logs:
    * Planned vs. actual vs. net focus minutes and completion/early-exit rates.
    * Breakdown by `cognitive_load` and `energy_level` (including `drain_rating` distribution).
    * Interruption counts by category, hourly/day-of-week vulnerability heatmap, average interruption duration, and session resume rate.
    * Shielded vs. unshielded window comparison and restorative break completion rate.
* **`GET /v1/reports/export?format=csv|json&from=YYYY-MM-DD&to=YYYY-MM-DD`**
  * Exports user focus windows, interruptions, breaks, and daily rollups for personal review or coaching.
* **`GET /v1/coaching/suggestions`** & **`POST /v1/coaching/suggestions/:id/decision`**
  * Lists active or recent `coaching_suggestions` (`status = 'proposed'`), and records user decisions (`{"decision": "applied" | "dismissed"}`). Applying a suggestion can automatically create/update an `app_block_rule` or update `user_rhythm_profiles` defaults.

---

## 3. Scheduled Worker Jobs (Cron Triggers)

1. **Hourly / Nightly Rollup & Rhythm Job (`0 * * * *` / `0 2 * * *`):**
   * Recomputes `daily_focus_rollups` and updates `user_rhythm_profiles` (`peak_focus_windows`, `high_interruption_hours`, `preferred_block_by_load`).
   * Evaluates eligibility rules to generate new `coaching_suggestions` grounded in observed sample counts and rates.
2. **Audio Retention Cleanup Job (`0 3 * * *`):**
   * Deletes expired raw audio objects in R2 past `user_rhythm_profiles.audio_retention_days` (default 7 days) and clears `audio_r2_key` while keeping `transcript` and `ai_reentry_brief` intact.