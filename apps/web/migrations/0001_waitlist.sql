CREATE TABLE IF NOT EXISTS waitlist_signups (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  email_normalized TEXT NOT NULL UNIQUE,
  platform TEXT NOT NULL CHECK (platform IN ('ios', 'android', 'both')),
  role TEXT,
  referral_code TEXT NOT NULL UNIQUE,
  referred_by_code TEXT,
  source_utm_json TEXT NOT NULL DEFAULT '{}',
  ip_hash TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_waitlist_email_norm ON waitlist_signups(email_normalized);
CREATE INDEX IF NOT EXISTS idx_waitlist_referral_code ON waitlist_signups(referral_code);

CREATE TABLE IF NOT EXISTS waitlist_rate_limits (
  ip_hash TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_waitlist_rate_ip_time ON waitlist_rate_limits(ip_hash, created_at);
