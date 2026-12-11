import { useState } from 'react';

interface TrustCard {
  badge: string;
  title: string;
  description: string;
}

type PrivacyModeId = 'on_device_only' | 'on_device_preferred' | 'cloud_assisted';

interface PrivacyModeInfo {
  id: PrivacyModeId;
  label: string;
  summary: string;
  localSql: string;
  audioStt: string;
  aiPlanning: string;
  telemetry: string;
}

const PRIVACY_MODE_ORDER: ReadonlyArray<PrivacyModeId> = [
  'on_device_only',
  'on_device_preferred',
  'cloud_assisted',
];

const PRIVACY_MODES: Record<PrivacyModeId, PrivacyModeInfo> = {
  on_device_only: {
    id: 'on_device_only',
    label: 'On-Device Only',
    summary: 'Zero cloud AI or audio uploads. Every heuristic and loop runs locally in SQLite.',
    localSql: '100% Local Drift SQLite',
    audioStt: 'Blocked on Cloud (403 Guard)',
    aiPlanning: 'Local On-Device Heuristics',
    telemetry: 'Zero Transcripts or Titles',
  },
  on_device_preferred: {
    id: 'on_device_preferred',
    label: 'On-Device Preferred',
    summary: 'Balanced default: encrypted cloud AI when needed, with strict telemetry redaction.',
    localSql: 'Local First + Idempotent Sync',
    audioStt: 'Auto-Expiring Encrypted Audio (7d)',
    aiPlanning: 'Gemini via Cloudflare AI Gateway',
    telemetry: 'Transcripts & Titles Redacted',
  },
  cloud_assisted: {
    id: 'cloud_assisted',
    label: 'Cloud Assisted',
    summary: 'Full multi-device sync and richer weekly coaching with user-controlled retention.',
    localSql: 'Synced Across Devices',
    audioStt: 'Encrypted Audio (Configurable TTL)',
    aiPlanning: 'Full Gemini + Grounded Coaching',
    telemetry: 'Minimal Anonymized Diagnostics',
  },
};

const PILLARS: ReadonlyArray<TrustCard> = [
  {
    badge: 'Attention Restoration',
    title: 'Real recovery between blocks—never passive feed scrolling',
    description:
      'Grounded in attention restoration theory: after demanding deep work, Focus Log nudges you away from "hard fascination" feeds toward brief offline resets so directed focus replenishes.',
  },
  {
    badge: 'User Agency & Non-Punitive',
    title: 'Adjustable experiments instead of rigid guilt streaks',
    description:
      'Life shifts mid-morning. Adjust focus/break splits with one tap (-5m / +5m), log interruptions without shame, or end a window early cleanly with zero streak-breaking punishment.',
  },
  {
    badge: 'Privacy-First Architecture',
    title: 'On-device modes, transparent permissions & auto-expiring audio',
    description:
      'Run local-only heuristics that block cloud audio/AI calls completely, choose when shields or mic are active, inspect every open permission, and purge audio captures automatically.',
  },
];

export function PsychologyPrivacyStrip() {
  const [selectedMode, setSelectedMode] = useState<PrivacyModeId>('on_device_preferred');
  const activeMode = PRIVACY_MODES[selectedMode];

  return (
    <section
      id="psychology-privacy"
      aria-labelledby="psychology-heading"
      className="mx-auto max-w-6xl px-4 py-16 sm:px-6 sm:py-24"
    >
      <div className="max-w-2xl">
        <p className="text-xs font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
          Psychology &amp; Privacy Pillars
        </p>
        <h2
          id="psychology-heading"
          className="font-display mt-3 text-3xl font-medium text-[var(--ink-primary)] sm:text-4xl"
        >
          Built to respect human cognition and your boundaries.
        </h2>
      </div>

      <div className="mt-10 grid gap-6 md:grid-cols-3">
        {PILLARS.map((pillar) => (
          <article
            key={pillar.badge}
            className="paper-card paper-card-hover flex flex-col justify-between rounded-3xl p-6"
          >
            <div>
              <span className="inline-block rounded-full border border-[var(--border-hairline)] bg-[var(--bg-paper)] px-3 py-1 text-xs font-semibold text-[var(--moss-container-ink)]">
                {pillar.badge}
              </span>
              <h3 className="font-display mt-4 text-xl font-medium leading-snug text-[var(--ink-primary)]">
                {pillar.title}
              </h3>
              <p className="mt-3 text-sm leading-relaxed text-[var(--ink-secondary)]">
                {pillar.description}
              </p>
            </div>
          </article>
        ))}
      </div>

      {/* Interactive Privacy Mode Explorer */}
      <div className="paper-card mt-8 rounded-3xl p-6 sm:p-8">
        <div className="flex flex-col justify-between gap-4 md:flex-row md:items-center">
          <div>
            <p className="text-xs font-semibold uppercase tracking-widest text-[var(--terracotta-700)]">
              Interactive Privacy Explorer
            </p>
            <h3 className="font-display mt-1 text-2xl font-medium text-[var(--ink-primary)]">
              Inspect how your data moves in each privacy mode
            </h3>
          </div>

          <div
            role="tablist"
            aria-label="Focus Log privacy modes"
            className="inline-flex flex-wrap gap-1.5 rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-1.5"
          >
            {PRIVACY_MODE_ORDER.map((modeId) => {
              const mode = PRIVACY_MODES[modeId];
              const active = mode.id === selectedMode;
              return (
                <button
                  key={mode.id}
                  type="button"
                  role="tab"
                  aria-selected={active}
                  onClick={() => setSelectedMode(mode.id)}
                  className={`min-h-[38px] rounded-xl px-3.5 py-1.5 text-xs font-semibold transition-all ${
                    active
                      ? 'bg-[var(--moss-700)] text-[var(--moss-ink)] shadow-xs'
                      : 'text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)] hover:text-[var(--ink-primary)]'
                  }`}
                >
                  {mode.label}
                </button>
              );
            })}
          </div>
        </div>

        <p className="mt-4 text-sm text-[var(--ink-secondary)]">{activeMode.summary}</p>

        <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          {[
            { label: 'Storage', value: activeMode.localSql },
            { label: 'Voice Audio', value: activeMode.audioStt },
            { label: 'AI Engine', value: activeMode.aiPlanning },
            { label: 'Telemetry', value: activeMode.telemetry },
          ].map((item) => (
            <div
              key={item.label}
              className="rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-4"
            >
              <p className="text-[11px] font-semibold uppercase tracking-wider text-[var(--ink-muted)]">
                {item.label}
              </p>
              <p className="mt-1.5 text-sm font-semibold text-[var(--ink-primary)]">{item.value}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
