import type {
  DbAppBlockRuleRow,
  DbBreakSessionRow,
  DbFocusWindowRow,
  DbInterruptionLogRow,
} from '../lib/mappers.js';

export function toUtcDate(isoTimestamp: string): string {
  return isoTimestamp.slice(0, 10);
}

export function extractUtcHour(isoTimestamp: string): string {
  const date = new Date(isoTimestamp);
  if (Number.isNaN(date.getTime())) {
    return '00';
  }
  return String(date.getUTCHours()).padStart(2, '0');
}

export async function recomputeDailyRollupsForDates(
  db: D1Database,
  userId: string,
  dates: ReadonlySet<string>,
  nowIso: string,
): Promise<void> {
  if (dates.size === 0) {
    return;
  }

  for (const dateUtc of dates) {
    const startBound = `${dateUtc}T00:00:00.000Z`;
    const endBound = `${dateUtc}T23:59:59.999Z`;

    const [windowsRes, interruptionsRes, breaksRes, rulesRes] = await Promise.all([
      db
        .prepare(
          `SELECT * FROM focus_windows
           WHERE user_id = ? AND deleted_at IS NULL
             AND started_at >= ? AND started_at <= ?`,
        )
        .bind(userId, startBound, endBound)
        .all<DbFocusWindowRow>(),
      db
        .prepare(
          `SELECT * FROM interruption_logs
           WHERE user_id = ? AND deleted_at IS NULL
             AND created_at >= ? AND created_at <= ?`,
        )
        .bind(userId, startBound, endBound)
        .all<DbInterruptionLogRow>(),
      db
        .prepare(
          `SELECT * FROM break_sessions
           WHERE user_id = ? AND deleted_at IS NULL
             AND started_at >= ? AND started_at <= ?`,
        )
        .bind(userId, startBound, endBound)
        .all<DbBreakSessionRow>(),
      db
        .prepare(
          `SELECT * FROM app_block_rules
           WHERE user_id = ? AND deleted_at IS NULL
             AND substr(COALESCE(starts_at, updated_at), 1, 10) = ?`,
        )
        .bind(userId, dateUtc)
        .all<DbAppBlockRuleRow>(),
    ]);

    const windows = windowsRes.results;
    const interruptions = interruptionsRes.results;
    const breaks = breaksRes.results;
    const rules = rulesRes.results;

    let plannedFocusSec = 0;
    let actualFocusSec = 0;
    let windowsCompleted = 0;
    let windowsEndedEarly = 0;

    for (const w of windows) {
      plannedFocusSec += w.suggested_focus_sec;
      actualFocusSec += w.actual_focus_sec;
      if (w.status === 'completed') {
        windowsCompleted += 1;
      } else if (w.status === 'ended_early') {
        windowsEndedEarly += 1;
      }
    }

    let interruptionsTotalSec = 0;
    let interruptionsResumed = 0;
    const hourlyInterruptions: Record<string, number> = {};
    const categoryCounts: Record<string, number> = {};

    for (const intr of interruptions) {
      interruptionsTotalSec += intr.duration_sec;
      if (intr.resumed_session === 1) {
        interruptionsResumed += 1;
      }
      const hour = extractUtcHour(intr.created_at);
      hourlyInterruptions[hour] = (hourlyInterruptions[hour] ?? 0) + 1;
      const effectiveCategory = intr.ai_category ?? intr.category ?? 'other';
      categoryCounts[effectiveCategory] = (categoryCounts[effectiveCategory] ?? 0) + 1;
    }

    let breaksCompleted = 0;
    for (const b of breaks) {
      if (b.completed === 1) {
        breaksCompleted += 1;
      }
    }

    let shieldAttemptsCount = 0;
    for (const r of rules) {
      shieldAttemptsCount += r.shield_attempts_count;
    }

    const netFocusSec = Math.max(0, actualFocusSec - interruptionsTotalSec);

    await db
      .prepare(
        `INSERT INTO daily_focus_rollups (
           user_id, date_utc, planned_focus_sec, actual_focus_sec, net_focus_sec,
           windows_started, windows_completed, windows_ended_early,
           interruptions_count, interruptions_total_sec, interruptions_resumed,
           breaks_suggested, breaks_completed, shield_attempts_count,
           hourly_interruptions_json, category_counts_json, updated_at
         ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
         ON CONFLICT(user_id, date_utc) DO UPDATE SET
           planned_focus_sec = excluded.planned_focus_sec,
           actual_focus_sec = excluded.actual_focus_sec,
           net_focus_sec = excluded.net_focus_sec,
           windows_started = excluded.windows_started,
           windows_completed = excluded.windows_completed,
           windows_ended_early = excluded.windows_ended_early,
           interruptions_count = excluded.interruptions_count,
           interruptions_total_sec = excluded.interruptions_total_sec,
           interruptions_resumed = excluded.interruptions_resumed,
           breaks_suggested = excluded.breaks_suggested,
           breaks_completed = excluded.breaks_completed,
           shield_attempts_count = excluded.shield_attempts_count,
           hourly_interruptions_json = excluded.hourly_interruptions_json,
           category_counts_json = excluded.category_counts_json,
           updated_at = excluded.updated_at`,
      )
      .bind(
        userId,
        dateUtc,
        plannedFocusSec,
        actualFocusSec,
        netFocusSec,
        windows.length,
        windowsCompleted,
        windowsEndedEarly,
        interruptions.length,
        interruptionsTotalSec,
        interruptionsResumed,
        breaks.length,
        breaksCompleted,
        shieldAttemptsCount,
        JSON.stringify(hourlyInterruptions),
        JSON.stringify(categoryCounts),
        nowIso,
      )
      .run();
  }
}
