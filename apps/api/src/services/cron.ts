import type { CoachingRollupInput } from '../ai/grounding.js';
import { generateGroundedCoaching } from '../ai/pipelines.js';
import { generateId } from '../auth/crypto.js';
import { logError, logInfo } from '../lib/logger.js';
import type {
  DbFocusWindowRow,
  DbInterruptionLogRow,
  DbUserRhythmProfileRow,
} from '../lib/mappers.js';
import type { AppDeps } from '../types.js';
import { buildReportSummary, dateDaysAgoUtc } from './reports.js';
import { recomputeDailyRollupsForDates } from './rollups.js';

const COACHING_COOLDOWN_MS = 24 * 60 * 60 * 1000;
const MIN_COACHING_WINDOWS = 3;

export async function runRollupAndRhythmJob(
  env: Env,
  now = new Date(),
  deps: AppDeps = {},
): Promise<void> {
  const nowIso = now.toISOString();
  const fromDate = dateDaysAgoUtc(14, now);
  const startBound = `${fromDate}T00:00:00.000Z`;
  const cooldownCutoffIso = new Date(now.getTime() - COACHING_COOLDOWN_MS).toISOString();

  const usersRes = await env.DB.prepare('SELECT id FROM users WHERE deleted_at IS NULL').all<{
    id: string;
  }>();

  for (const { id: userId } of usersRes.results) {
    try {
      const [windowsRes, intrRes, profileRow] = await Promise.all([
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
        env.DB.prepare('SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?')
          .bind(userId)
          .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>(),
      ]);

      const privacyMode = profileRow?.privacy_mode;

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

      if (privacyMode === 'on_device_only') {
        logInfo('coaching_generation_skipped', {
          userId,
          privacyMode,
          reason: 'privacy_mode_blocked',
        });
        continue;
      }

      const recentProposed = await env.DB.prepare(
        `SELECT id FROM coaching_suggestions
         WHERE user_id = ? AND status = 'proposed' AND created_at >= ?
         LIMIT 1`,
      )
        .bind(userId, cooldownCutoffIso)
        .first<{ id: string }>();

      if (recentProposed) {
        logInfo('coaching_generation_skipped', {
          userId,
          privacyMode,
          reason: 'recent_proposed_exists',
        });
        continue;
      }

      const [summary7d, openLoopsCountRow] = await Promise.all([
        buildReportSummary(env.DB, userId, '7d', now),
        env.DB.prepare(
          `SELECT COUNT(*) AS cnt FROM open_loops
           WHERE user_id = ? AND status = 'open' AND deleted_at IS NULL`,
        )
          .bind(userId)
          .first<{ cnt: number }>(),
      ]);

      if (summary7d.windows_started < MIN_COACHING_WINDOWS) {
        logInfo('coaching_generation_skipped', {
          userId,
          privacyMode,
          reason: 'insufficient_windows',
          totalWindows: summary7d.windows_started,
        });
        continue;
      }

      const rollupInput: CoachingRollupInput = {
        period_start: summary7d.from_date,
        period_end: summary7d.to_date,
        total_windows: summary7d.windows_started,
        completed_windows: summary7d.windows_completed,
        ended_early_windows: summary7d.windows_ended_early,
        planned_focus_min: summary7d.planned_focus_minutes,
        actual_focus_min: summary7d.actual_focus_minutes,
        net_focus_min: summary7d.net_focus_minutes,
        completion_rate: summary7d.completion_rate,
        early_exit_rate: summary7d.early_exit_rate,
        interruptions_count: summary7d.interruptions_count,
        interruption_count_by_category: summary7d.category_counts,
        interruption_count_by_hour: summary7d.hourly_heatmap,
        session_resume_rate: summary7d.session_resume_rate,
        shielded_vs_unshielded_completion: summary7d.shield_comparison,
        break_completion_rate: summary7d.break_completion_rate,
        breaks_suggested: summary7d.breaks_suggested,
        breaks_completed: summary7d.breaks_completed,
        open_todos_count: openLoopsCountRow?.cnt ?? 0,
        peak_hours_utc: peakWindows.map((w) => w.start_hour_utc),
        high_interruption_hours_utc: highIntrHours,
      };

      const coachingRes = await generateGroundedCoaching(
        env,
        rollupInput,
        { userId, privacyMode },
        deps,
      );

      if (!coachingRes.ok) {
        logInfo('coaching_generation_skipped', {
          userId,
          privacyMode,
          reason: coachingRes.reason,
        });
        continue;
      }

      for (const suggestion of coachingRes.validSuggestions) {
        await env.DB.prepare(
          `INSERT INTO coaching_suggestions (
             id, user_id, period_start, period_end, suggestion_type, title, description,
             rationale_metrics_json, recommended_action_json, status, created_at, updated_at
           ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'proposed', ?, ?)`,
        )
          .bind(
            generateId('sug'),
            userId,
            rollupInput.period_start,
            rollupInput.period_end,
            suggestion.suggestion_type,
            suggestion.title,
            suggestion.description,
            JSON.stringify(suggestion.rationale_metrics),
            JSON.stringify(suggestion.recommended_action),
            nowIso,
            nowIso,
          )
          .run();
      }

      logInfo('coaching_suggestions_generated', {
        userId,
        privacyMode,
        persistedCount: coachingRes.validSuggestions.length,
        rejectedCount: coachingRes.rejectedCount,
      });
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
