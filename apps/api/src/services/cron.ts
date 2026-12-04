import { logError, logInfo } from '../lib/logger.js';
import type { DbFocusWindowRow, DbInterruptionLogRow } from '../lib/mappers.js';
import { dateDaysAgoUtc } from './reports.js';
import { recomputeDailyRollupsForDates } from './rollups.js';

export async function runRollupAndRhythmJob(env: Env, now = new Date()): Promise<void> {
  const nowIso = now.toISOString();
  const fromDate = dateDaysAgoUtc(14, now);
  const startBound = `${fromDate}T00:00:00.000Z`;

  const usersRes = await env.DB.prepare('SELECT id FROM users WHERE deleted_at IS NULL').all<{
    id: string;
  }>();

  for (const { id: userId } of usersRes.results) {
    try {
      const [windowsRes, intrRes] = await Promise.all([
        env.DB.prepare(
          `SELECT * FROM focus_windows
           WHERE user_id = ? AND deleted_at IS NULL AND started_at >= ?`,
        )
          .bind(userId, startBound)
          .all<DbFocusWindowRow>(),
        env.DB.prepare(
          `SELECT * FROM interruption_logs
           WHERE user_id = ? AND deleted_at IS NULL AND created_at >= ?`,
        )
          .bind(userId, startBound)
          .all<DbInterruptionLogRow>(),
      ]);

      const dates = new Set<string>();
      for (const w of windowsRes.results) {
        dates.add(w.started_at.slice(0, 10));
      }
      for (const intr of intrRes.results) {
        dates.add(intr.created_at.slice(0, 10));
      }
      await recomputeDailyRollupsForDates(env.DB, userId, dates, nowIso);

      // Compute peak focus windows by UTC hour (>= 2 samples, >= 60% completion)
      const hourStats = new Map<number, { total: number; completed: number }>();
      const loadStats = new Map<string, { focusSum: number; breakSum: number; count: number }>();

      for (const w of windowsRes.results) {
        const dt = new Date(w.started_at);
        if (!Number.isNaN(dt.getTime())) {
          const hr = dt.getUTCHours();
          const stat = hourStats.get(hr) ?? { total: 0, completed: 0 };
          stat.total += 1;
          if (w.status === 'completed') {
            stat.completed += 1;
          }
          hourStats.set(hr, stat);
        }

        if (w.status === 'completed' && w.actual_focus_sec >= 300) {
          const loadStat = loadStats.get(w.cognitive_load) ?? {
            focusSum: 0,
            breakSum: 0,
            count: 0,
          };
          loadStat.focusSum += w.actual_focus_sec;
          loadStat.breakSum += w.suggested_break_sec;
          loadStat.count += 1;
          loadStats.set(w.cognitive_load, loadStat);
        }
      }

      const peakWindows = Array.from(hourStats.entries())
        .filter(([, s]) => s.total >= 2 && s.completed / s.total >= 0.6)
        .sort((a, b) => b[1].completed / b[1].total - a[1].completed / a[1].total)
        .slice(0, 4)
        .map(([hr, s]) => ({
          start_hour_utc: hr,
          end_hour_utc: (hr + 1) % 24,
          completion_rate: Math.round((s.completed / s.total) * 100) / 100,
          sample_count: s.total,
        }));

      const intrHourCounts = new Map<number, number>();
      for (const intr of intrRes.results) {
        const dt = new Date(intr.created_at);
        if (!Number.isNaN(dt.getTime())) {
          const hr = dt.getUTCHours();
          intrHourCounts.set(hr, (intrHourCounts.get(hr) ?? 0) + 1);
        }
      }
      const highIntrHours = Array.from(intrHourCounts.entries())
        .filter(([, c]) => c >= 2)
        .sort((a, b) => b[1] - a[1])
        .slice(0, 4)
        .map(([hr]) => hr);

      const preferredByLoad: Record<string, { focus_sec: number; break_sec: number }> = {};
      for (const [load, s] of loadStats.entries()) {
        preferredByLoad[load] = {
          focus_sec: Math.max(300, Math.min(7200, Math.round(s.focusSum / s.count))),
          break_sec: Math.max(180, Math.min(1800, Math.round(s.breakSum / s.count))),
        };
      }

      if (
        peakWindows.length > 0 ||
        highIntrHours.length > 0 ||
        Object.keys(preferredByLoad).length > 0
      ) {
        await env.DB.prepare(
          `UPDATE user_rhythm_profiles
           SET peak_focus_windows_json = CASE WHEN ? != '[]' THEN ? ELSE peak_focus_windows_json END,
               high_interruption_hours_json = CASE WHEN ? != '[]' THEN ? ELSE high_interruption_hours_json END,
               preferred_block_by_load_json = CASE WHEN ? != '{}' THEN ? ELSE preferred_block_by_load_json END,
               updated_at = ?
           WHERE user_id = ?`,
        )
          .bind(
            JSON.stringify(peakWindows),
            JSON.stringify(peakWindows),
            JSON.stringify(highIntrHours),
            JSON.stringify(highIntrHours),
            JSON.stringify(preferredByLoad),
            JSON.stringify(preferredByLoad),
            nowIso,
            userId,
          )
          .run();
      }
    } catch (error) {
      logError('rollup_rhythm_job_user_failed', error, { userId });
    }
  }

  logInfo('rollup_rhythm_job_completed', { usersProcessed: usersRes.results.length });
}

interface ExpiredAudioRow {
  id: string;
  user_id: string;
  audio_r2_key: string;
}

export async function runAudioRetentionCleanupJob(
  env: Env,
  now = new Date(),
): Promise<{ purgedCount: number }> {
  const nowIso = now.toISOString();
  const rows = await env.DB.prepare(
    `SELECT il.id, il.user_id, il.audio_r2_key
     FROM interruption_logs il
     INNER JOIN user_rhythm_profiles urp ON urp.user_id = il.user_id
     WHERE il.audio_r2_key IS NOT NULL
       AND datetime(il.created_at) <= datetime(?, '-' || urp.audio_retention_days || ' days')`,
  )
    .bind(nowIso)
    .all<ExpiredAudioRow>();

  let purgedCount = 0;
  for (const row of rows.results) {
    try {
      await env.AUDIO_BUCKET.delete(row.audio_r2_key);
      await env.DB.prepare(
        `UPDATE interruption_logs
         SET audio_r2_key = NULL, updated_at = ?
         WHERE id = ? AND user_id = ?`,
      )
        .bind(nowIso, row.id, row.user_id)
        .run();
      purgedCount += 1;
    } catch (error) {
      logError('audio_retention_cleanup_failed', error, {
        userId: row.user_id,
        interruptionId: row.id,
      });
    }
  }

  logInfo('audio_retention_cleanup_completed', { purgedCount });
  return { purgedCount };
}
