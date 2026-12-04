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
