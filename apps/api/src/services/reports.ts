import type { z } from '@hono/zod-openapi';
import {
  type DbBreakSessionRow,
  type DbDailyFocusRollupRow,
  type DbFocusWindowRow,
  type DbInterruptionLogRow,
  type DbOpenLoopRow,
  mapBreakSessionRow,
  mapDailyRollupRow,
  mapFocusWindowRow,
  mapInterruptionLogRow,
  mapOpenLoopRow,
} from '../lib/mappers.js';
import type {
  ReportExportJsonResponseSchema,
  ReportSummaryResponseSchema,
} from '../schemas/reports.js';

type ReportSummary = z.infer<typeof ReportSummaryResponseSchema>;
type ReportExportJson = z.infer<typeof ReportExportJsonResponseSchema>;

const WEEKDAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'] as const;

export function dateDaysAgoUtc(days: number, now = new Date()): string {
  const copy = new Date(now.getTime());
  copy.setUTCDate(copy.getUTCDate() - days);
  return copy.toISOString().slice(0, 10);
}

function roundTwo(val: number): number {
  return Math.round(val * 100) / 100;
}

function roundFour(val: number): number {
  return Math.round(val * 10000) / 10000;
}

export async function buildReportSummary(
  db: D1Database,
  userId: string,
  range: '7d' | '30d' | '90d',
  now = new Date(),
): Promise<ReportSummary> {
  const days = range === '7d' ? 6 : range === '30d' ? 29 : 89;
  const fromDate = dateDaysAgoUtc(days, now);
  const toDate = now.toISOString().slice(0, 10);
  const startBound = `${fromDate}T00:00:00.000Z`;
  const endBound = `${toDate}T23:59:59.999Z`;

  const [rollupsRes, windowsRes, interruptionsRes] = await Promise.all([
    db
      .prepare(
        `SELECT * FROM daily_focus_rollups
         WHERE user_id = ? AND date_utc >= ? AND date_utc <= ?
         ORDER BY date_utc ASC`,
      )
      .bind(userId, fromDate, toDate)
      .all<DbDailyFocusRollupRow>(),
    db
      .prepare(
        `SELECT * FROM focus_windows
         WHERE user_id = ? AND deleted_at IS NULL
           AND started_at >= ? AND started_at <= ?
         ORDER BY started_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbFocusWindowRow>(),
    db
      .prepare(
        `SELECT * FROM interruption_logs
         WHERE user_id = ? AND deleted_at IS NULL
           AND created_at >= ? AND created_at <= ?
         ORDER BY created_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbInterruptionLogRow>(),
  ]);

  const rollups = rollupsRes.results.map(mapDailyRollupRow);
  const windows = windowsRes.results;
  const interruptions = interruptionsRes.results;

  let plannedSec = 0;
  let actualSec = 0;
  let netSec = 0;
  let windowsStarted = 0;
  let windowsCompleted = 0;
  let windowsEndedEarly = 0;
  let interruptionsCount = 0;
  let interruptionsTotalSec = 0;
  let interruptionsResumed = 0;
  let breaksSuggested = 0;
  let breaksCompleted = 0;
  let shieldAttemptsCount = 0;

  const categoryCounts: Record<string, number> = {};
  const hourlyHeatmap: Record<string, number> = {};

  for (const r of rollups) {
    plannedSec += r.planned_focus_sec;
    actualSec += r.actual_focus_sec;
    netSec += r.net_focus_sec;
    windowsStarted += r.windows_started;
    windowsCompleted += r.windows_completed;
    windowsEndedEarly += r.windows_ended_early;
    interruptionsCount += r.interruptions_count;
    interruptionsTotalSec += r.interruptions_total_sec;
    interruptionsResumed += r.interruptions_resumed;
    breaksSuggested += r.breaks_suggested;
    breaksCompleted += r.breaks_completed;
    shieldAttemptsCount += r.shield_attempts_count;

    for (const [cat, count] of Object.entries(r.category_counts)) {
      categoryCounts[cat] = (categoryCounts[cat] ?? 0) + count;
    }
    for (const [hour, count] of Object.entries(r.hourly_interruptions)) {
      hourlyHeatmap[hour] = (hourlyHeatmap[hour] ?? 0) + count;
    }
  }

  const weekdayHeatmap: Record<string, number> = {};
  for (const intr of interruptions) {
    const dt = new Date(intr.created_at);
    if (!Number.isNaN(dt.getTime())) {
      const label = WEEKDAYS[dt.getUTCDay()] ?? 'Mon';
      weekdayHeatmap[label] = (weekdayHeatmap[label] ?? 0) + 1;
    }
  }

  const bucketMap = new Map<
    string,
    {
      cognitive_load: string;
      energy_level: string;
      windows_count: number;
      completed_count: number;
      total_focus_sec: number;
      drain_counts: Record<string, number>;
    }
  >();

  let shieldedWindows = 0;
  let shieldedCompleted = 0;
  let unshieldedWindows = 0;
  let unshieldedCompleted = 0;

  for (const w of windows) {
    const key = `${w.cognitive_load}:${w.energy_level}`;
    const existing = bucketMap.get(key) ?? {
      cognitive_load: w.cognitive_load,
      energy_level: w.energy_level,
      windows_count: 0,
      completed_count: 0,
      total_focus_sec: 0,
      drain_counts: {},
    };
    existing.windows_count += 1;
    if (w.status === 'completed') {
      existing.completed_count += 1;
    }
    existing.total_focus_sec += w.actual_focus_sec;
    if (w.drain_rating) {
      existing.drain_counts[w.drain_rating] = (existing.drain_counts[w.drain_rating] ?? 0) + 1;
    }
    bucketMap.set(key, existing);

    if (w.blocklist_enabled === 1) {
      shieldedWindows += 1;
      if (w.status === 'completed') {
        shieldedCompleted += 1;
      }
    } else {
      unshieldedWindows += 1;
      if (w.status === 'completed') {
        unshieldedCompleted += 1;
      }
    }
  }

  const loadEnergyBreakdown = Array.from(bucketMap.values()).map((b) => ({
    cognitive_load: b.cognitive_load,
    energy_level: b.energy_level,
    windows_count: b.windows_count,
    completed_count: b.completed_count,
    completion_rate: b.windows_count > 0 ? roundFour(b.completed_count / b.windows_count) : 0,
    avg_focus_sec: b.windows_count > 0 ? Math.round(b.total_focus_sec / b.windows_count) : 0,
    drain_counts: b.drain_counts,
  }));

  return {
    range,
    from_date: fromDate,
    to_date: toDate,
    planned_focus_minutes: roundTwo(plannedSec / 60),
    actual_focus_minutes: roundTwo(actualSec / 60),
    net_focus_minutes: roundTwo(netSec / 60),
    windows_started: windowsStarted,
    windows_completed: windowsCompleted,
    windows_ended_early: windowsEndedEarly,
    completion_rate: windowsStarted > 0 ? roundFour(windowsCompleted / windowsStarted) : 0,
    early_exit_rate: windowsStarted > 0 ? roundFour(windowsEndedEarly / windowsStarted) : 0,
    interruptions_count: interruptionsCount,
    avg_interruption_sec:
      interruptionsCount > 0 ? roundTwo(interruptionsTotalSec / interruptionsCount) : 0,
    session_resume_rate:
      interruptionsCount > 0 ? roundFour(interruptionsResumed / interruptionsCount) : 0,
    breaks_suggested: breaksSuggested,
    breaks_completed: breaksCompleted,
    break_completion_rate: breaksSuggested > 0 ? roundFour(breaksCompleted / breaksSuggested) : 0,
    shield_attempts_count: shieldAttemptsCount,
    category_counts: categoryCounts,
    hourly_heatmap: hourlyHeatmap,
    weekday_heatmap: weekdayHeatmap,
    load_energy_breakdown: loadEnergyBreakdown,
    shield_comparison: {
      shielded_windows: shieldedWindows,
      shielded_completion_rate:
        shieldedWindows > 0 ? roundFour(shieldedCompleted / shieldedWindows) : 0,
      unshielded_windows: unshieldedWindows,
      unshielded_completion_rate:
        unshieldedWindows > 0 ? roundFour(unshieldedCompleted / unshieldedWindows) : 0,
    },
    daily_rollups: rollups,
  };
}

export async function buildExportPayload(
  db: D1Database,
  userId: string,
  fromDate: string,
  toDate: string,
  nowIso: string,
): Promise<ReportExportJson> {
  const startBound = `${fromDate}T00:00:00.000Z`;
  const endBound = `${toDate}T23:59:59.999Z`;

  const [windowsRes, intrRes, loopsRes, breaksRes, rollupsRes] = await Promise.all([
    db
      .prepare(
        `SELECT * FROM focus_windows
         WHERE user_id = ? AND deleted_at IS NULL AND started_at >= ? AND started_at <= ?
         ORDER BY started_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbFocusWindowRow>(),
    db
      .prepare(
        `SELECT * FROM interruption_logs
         WHERE user_id = ? AND deleted_at IS NULL AND created_at >= ? AND created_at <= ?
         ORDER BY created_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbInterruptionLogRow>(),
    db
      .prepare(
        `SELECT * FROM open_loops
         WHERE user_id = ? AND deleted_at IS NULL AND created_at >= ? AND created_at <= ?
         ORDER BY created_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbOpenLoopRow>(),
    db
      .prepare(
        `SELECT * FROM break_sessions
         WHERE user_id = ? AND deleted_at IS NULL AND started_at >= ? AND started_at <= ?
         ORDER BY started_at ASC`,
      )
      .bind(userId, startBound, endBound)
      .all<DbBreakSessionRow>(),
    db
      .prepare(
        `SELECT * FROM daily_focus_rollups
         WHERE user_id = ? AND date_utc >= ? AND date_utc <= ?
         ORDER BY date_utc ASC`,
      )
      .bind(userId, fromDate, toDate)
      .all<DbDailyFocusRollupRow>(),
  ]);

  return {
    from_date: fromDate,
    to_date: toDate,
    exported_at: nowIso,
    focus_windows: windowsRes.results.map(mapFocusWindowRow),
    interruption_logs: intrRes.results.map(mapInterruptionLogRow),
    open_loops: loopsRes.results.map(mapOpenLoopRow),
    break_sessions: breaksRes.results.map(mapBreakSessionRow),
    daily_rollups: rollupsRes.results.map(mapDailyRollupRow),
  };
}

function escapeCsvCell(value: string | number | boolean | null | undefined): string {
  if (value === null || value === undefined) {
    return '';
  }
  const str = String(value);
  if (/[",\r\n]/.test(str)) {
    return `"${str.replaceAll('"', '""')}"`;
  }
  return str;
}

export function exportPayloadToCsv(data: ReportExportJson): string {
  const headers = [
    'record_type',
    'id',
    'date_or_started_at',
    'ended_at',
    'title_or_summary',
    'cognitive_load_or_category',
    'energy_or_status',
    'planned_sec',
    'actual_sec',
    'drain_rating_or_due_hint',
  ];

  const rows: string[][] = [headers];

  for (const w of data.focus_windows) {
    rows.push([
      'focus_window',
      w.id,
      w.started_at,
      w.ended_at ?? '',
      w.task_title,
      w.cognitive_load,
      `${w.energy_level}:${w.status}`,
      String(w.suggested_focus_sec),
      String(w.actual_focus_sec),
      w.drain_rating ?? '',
    ]);
  }

  for (const intr of data.interruption_logs) {
    rows.push([
      'interruption_log',
      intr.id,
      intr.created_at,
      '',
      intr.ai_summary ?? intr.transcript ?? '',
      intr.ai_category ?? intr.category ?? '',
      intr.resumed_session ? 'resumed' : 'not_resumed',
      '',
      String(intr.duration_sec),
      '',
    ]);
  }

  for (const loop of data.open_loops) {
    rows.push([
      'open_loop',
      loop.id,
      loop.created_at,
      '',
      loop.title,
      '',
      loop.status,
      '',
      '',
      loop.due_hint ?? '',
    ]);
  }

  for (const brk of data.break_sessions) {
    rows.push([
      'break_session',
      brk.id,
      brk.started_at,
      brk.ended_at ?? '',
      brk.prompt_selected ?? '',
      '',
      brk.completed ? 'completed' : 'incomplete',
      String(brk.suggested_sec),
      String(brk.actual_sec),
      '',
    ]);
  }

  return rows.map((row) => row.map(escapeCsvCell).join(',')).join('\r\n') + '\r\n';
}
