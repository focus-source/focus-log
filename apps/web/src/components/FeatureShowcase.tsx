import { useState } from 'react';

type LoadMode = 'deep_creative' | 'analytical' | 'routine_admin';
type EnergyLevel = 'low' | 'medium' | 'high';
type InterruptionCategory = 'call_meeting' | 'message_email' | 'person_walkup' | 'internal_urge';
type DrainLevel = 'low' | 'medium' | 'high';

const LOAD_LABELS: Record<
  LoadMode,
  { label: string; focusMin: number; breakMin: number; shields: string }
> = {
  deep_creative: {
    label: 'Deep / Creative',
    focusMin: 45,
    breakMin: 12,
    shields: 'Strict Shield · Social + Video + News',
  },
  analytical: {
    label: 'Analytical',
    focusMin: 35,
    breakMin: 8,
    shields: 'Balanced Shield · Feeds + Notifications',
  },
  routine_admin: {
    label: 'Routine / Admin',
    focusMin: 25,
    breakMin: 5,
    shields: 'Light Shield · Short Video Only',
  },
};

const INTERRUPTION_SAMPLES: Record<
  InterruptionCategory,
  {
    label: string;
    quote: string;
    todo: string;
    dueHint: string;
    brief: string;
  }
> = {
  call_meeting: {
    label: 'Call / Meeting',
    quote: '"Quick call from Sam — need to send the retry timeout table before 4 PM."',
    todo: 'Send retry timeout table to Sam',
    dueHint: 'Before 4:00 PM',
    brief: 'Open loop captured for Sam. Resume Section 3 (backoff thresholds) now.',
  },
  message_email: {
    label: 'Message / Email',
    quote: '"DM from Priya asking whether the iOS TestFlight build goes out Friday."',
    todo: 'Confirm iOS TestFlight date with Priya',
    dueHint: 'End of block',
    brief: 'Priya question logged cleanly. Return to reviewing the migration PR.',
  },
  person_walkup: {
    label: 'Person / Walk-up',
    quote: '"Maya stopped by about booking the design review room for tomorrow morning."',
    todo: 'Send calendar hold for design review room',
    dueHint: 'Tomorrow 9:30 AM',
    brief: 'Desk visit parked out of working memory. Re-enter spec edits cleanly.',
  },
  internal_urge: {
    label: 'Internal Urge / Thought',
    quote: '"Suddenly remembered we should rotate the staging webhook key this week."',
    todo: 'Rotate staging webhook signing secret',
    dueHint: 'This week',
    brief: 'Spontaneous reminder offloaded—stay in flow on your active focus task.',
  },
};

const HOURLY_BARS = [
  { hour: '8a', focus: 68, interruptions: 1 },
  { hour: '10a', focus: 92, interruptions: 0 },
  { hour: '12p', focus: 54, interruptions: 2 },
  { hour: '2p', focus: 44, interruptions: 4 },
  { hour: '4p', focus: 76, interruptions: 1 },
];

export function FeatureShowcase() {
  const [load, setLoad] = useState<LoadMode>('deep_creative');
  const [energy, setEnergy] = useState<EnergyLevel>('high');
  const [focusDeltaMin, setFocusDeltaMin] = useState(0);
  const [keepOnBreak, setKeepOnBreak] = useState(false);

  const [intrCategory, setIntrCategory] = useState<InterruptionCategory>('call_meeting');
  const [drain, setDrain] = useState<DrainLevel>('high');
  const [completedResets, setCompletedResets] = useState<Record<string, boolean>>({});
  const [coachStatus, setCoachStatus] = useState<'proposed' | 'applied' | 'dismissed'>('proposed');

  const energyAdjustMin = energy === 'low' ? -10 : energy === 'medium' ? -5 : 0;
  const computedFocusMin = Math.max(
    15,
    LOAD_LABELS[load].focusMin + energyAdjustMin + focusDeltaMin,
  );
  const computedBreakMin = Math.max(5, LOAD_LABELS[load].breakMin + (energy === 'low' ? 3 : 0));

  const breakDurationMin = drain === 'high' ? 12 : drain === 'medium' ? 8 : 5;
  const breakPrompts =
    drain === 'high'
      ? [
          'Look 20 ft away out a window (4m)',
          'Step outside for fresh daylight (5m)',
          'Slow nasal exhale breathing reset (3m)',
        ]
      : drain === 'medium'
        ? ['Drink a glass of water away from screen (3m)', 'Shoulder & neck stretch (5m)']
        : ['Stand and unclench jaw (2m)', 'Look away from near screens (3m)'];

  const sample = INTERRUPTION_SAMPLES[intrCategory];

  function toggleReset(prompt: string) {
    setCompletedResets((prev) => ({ ...prev, [prompt]: !prev[prompt] }));
  }

  return (
    <section
      id="how-it-works"
      aria-labelledby="how-it-works-heading"
      className="mx-auto max-w-6xl px-4 py-16 sm:px-6 sm:py-24"
    >
      <div className="max-w-2xl">
        <p className="text-xs font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
          How Focus Log Works
        </p>
        <h2
          id="how-it-works-heading"
          className="font-display mt-3 text-3xl font-medium text-[var(--ink-primary)] sm:text-4xl"
        >
          Wedge features designed around real human interruptions.
        </h2>
        <p className="mt-3 text-base text-[var(--ink-secondary)]">
          Most blockers lock apps and leave you guessing after a walk-up call or stray thought
          breaks your streak. Focus Log adapts blocks to your capacity and captures every
          interruption cleanly.
        </p>
      </div>

      <div className="mt-10 grid gap-6 lg:grid-cols-2">
        {/* Card 1: Adaptive Focus Windows & App Shielding */}
        <article className="paper-card paper-card-hover rounded-3xl p-6 sm:p-7">
          <div className="flex items-center justify-between gap-2">
            <span className="rounded-full bg-[var(--moss-100)] px-3 py-1 text-xs font-semibold text-[var(--moss-container-ink)]">
              1 · Adaptive Windows &amp; App Shielding
            </span>
            <span className="font-mono-num text-xs font-semibold text-[var(--ink-secondary)]">
              {computedFocusMin}m / {computedBreakMin}m
            </span>
          </div>

          <h3 className="font-display mt-4 text-2xl font-medium text-[var(--ink-primary)]">
            Task-to-objective sizing with one-tap overrides
          </h3>
          <p className="mt-1.5 text-sm text-[var(--ink-secondary)]">
            Tune windows to cognitive load and current energy, schedule standalone timed app blocks,
            and keep or lift shields on breaks with one toggle.
          </p>

          <div className="mt-5 rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-4">
            <div
              className="flex flex-wrap gap-1.5"
              role="group"
              aria-label="Cognitive load presets"
            >
              {(Object.keys(LOAD_LABELS) as LoadMode[]).map((key) => (
                <button
                  key={key}
                  type="button"
                  onClick={() => {
                    setLoad(key);
                    setFocusDeltaMin(0);
                  }}
                  className={`min-h-[36px] rounded-xl px-3 py-1.5 text-xs font-semibold transition-all ${
                    load === key
                      ? 'bg-[var(--moss-700)] text-[var(--moss-ink)]'
                      : 'border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]'
                  }`}
                >
                  {LOAD_LABELS[key].label}
                </button>
              ))}
            </div>

            <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
              <div className="flex items-center gap-1.5" role="group" aria-label="Current energy">
                <span className="text-xs font-medium text-[var(--ink-secondary)]">Energy:</span>
                {(['low', 'medium', 'high'] as EnergyLevel[]).map((lvl) => (
                  <button
                    key={lvl}
                    type="button"
                    onClick={() => setEnergy(lvl)}
                    className={`min-h-[32px] rounded-lg px-2.5 py-1 text-xs font-semibold capitalize transition-colors ${
                      energy === lvl
                        ? 'bg-[var(--ink-primary)] text-[var(--bg-surface)]'
                        : 'border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]'
                    }`}
                  >
                    {lvl}
                  </button>
                ))}
              </div>

              <div className="flex items-center gap-1.5">
                <button
                  type="button"
                  onClick={() => setFocusDeltaMin((d) => Math.max(-20, d - 5))}
                  className="font-mono-num min-h-[32px] rounded-lg border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-2.5 py-1 text-xs font-semibold text-[var(--ink-primary)] transition-colors hover:bg-[var(--bg-sand)]"
                >
                  -5m
                </button>
                <button
                  type="button"
                  onClick={() => setFocusDeltaMin((d) => Math.min(20, d + 5))}
                  className="font-mono-num min-h-[32px] rounded-lg border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-2.5 py-1 text-xs font-semibold text-[var(--ink-primary)] transition-colors hover:bg-[var(--bg-sand)]"
                >
                  +5m
                </button>
              </div>
            </div>

            <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-[var(--border-hairline)] pt-3 text-xs">
              <span className="font-medium text-[var(--ink-secondary)]">
                {LOAD_LABELS[load].shields}
              </span>
              <button
                type="button"
                role="switch"
                aria-checked={keepOnBreak}
                onClick={() => setKeepOnBreak((prev) => !prev)}
                className={`min-h-[32px] rounded-full px-3 py-1 font-semibold transition-colors ${
                  keepOnBreak
                    ? 'bg-[var(--moss-700)] text-[var(--moss-ink)]'
                    : 'border border-[var(--border-strong)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]'
                }`}
              >
                Break shields: {keepOnBreak ? 'Keep On' : 'Auto-Lift'}
              </button>
            </div>
          </div>
        </article>

        {/* Card 2: <300ms Voice Interruption & Open-Loop Engine */}
        <article className="paper-card paper-card-hover rounded-3xl p-6 sm:p-7">
          <div className="flex items-center justify-between gap-2">
            <span className="rounded-full bg-[var(--terracotta-100)] px-3 py-1 text-xs font-semibold text-[var(--terracotta-container-ink)]">
              2 · &lt;300 ms Voice &amp; Open-Loop Engine
            </span>
            <span className="font-mono-num text-xs font-semibold text-[var(--terracotta-700)]">
              Zero typing needed
            </span>
          </div>

          <h3 className="font-display mt-4 text-2xl font-medium text-[var(--ink-primary)]">
            Categorize distractions, extract loops &amp; re-enter cleanly
          </h3>
          <p className="mt-1.5 text-sm text-[var(--ink-secondary)]">
            Pre-warmed native voice capture starts in under 300 ms, auto-stops on silence, sorts
            real-world interruptions, and generates a crisp Re-Entry Brief.
          </p>

          <div className="mt-5 rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-4">
            <div
              className="flex flex-wrap gap-1.5"
              role="tablist"
              aria-label="Interruption category examples"
            >
              {(Object.keys(INTERRUPTION_SAMPLES) as InterruptionCategory[]).map((cat) => (
                <button
                  key={cat}
                  type="button"
                  role="tab"
                  aria-selected={intrCategory === cat}
                  onClick={() => setIntrCategory(cat)}
                  className={`min-h-[36px] rounded-xl px-3 py-1.5 text-xs font-semibold transition-all ${
                    intrCategory === cat
                      ? 'bg-[var(--terracotta-700)] text-[var(--terracotta-ink)]'
                      : 'border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]'
                  }`}
                >
                  {INTERRUPTION_SAMPLES[cat].label}
                </button>
              ))}
            </div>

            <div className="mt-3 space-y-2.5 text-xs">
              <p className="rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-3 italic text-[var(--ink-primary)]">
                {sample.quote}
              </p>
              <div className="grid gap-2 sm:grid-cols-2">
                <div className="rounded-xl border border-[var(--border-hairline)] bg-[var(--moss-100)]/60 p-3">
                  <span className="font-semibold text-[var(--moss-container-ink)]">Open Loop</span>
                  <p className="mt-1 font-medium text-[var(--ink-primary)]">{sample.todo}</p>
                  <p className="mt-0.5 text-[var(--ink-secondary)]">{sample.dueHint}</p>
                </div>
                <div className="rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-3">
                  <span className="font-semibold text-[var(--ink-secondary)]">Re-Entry Brief</span>
                  <p className="mt-1 text-[var(--ink-primary)]">{sample.brief}</p>
                </div>
              </div>
            </div>
          </div>
        </article>

        {/* Card 3: Non-Screen Restorative Break Coach */}
        <article className="paper-card paper-card-hover rounded-3xl p-6 sm:p-7">
          <div className="flex items-center justify-between gap-2">
            <span className="rounded-full bg-[var(--olive-100)] px-3 py-1 text-xs font-semibold text-[var(--olive-container-ink)]">
              3 · Restorative Break Coach
            </span>
            <span className="font-mono-num text-xs font-semibold text-[var(--olive-container-ink)]">
              {breakDurationMin}m reset
            </span>
          </div>

          <h3 className="font-display mt-4 text-2xl font-medium text-[var(--ink-primary)]">
            Recover directed attention—not doomscrolling fatigue
          </h3>
          <p className="mt-1.5 text-sm text-[var(--ink-secondary)]">
            Breaks scale with mental drain and pair physical, low-stimulation reset prompts with
            gentle anti-scroll nudges instead of passive social feeds.
          </p>

          <div className="mt-5 rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-4">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="text-xs font-medium text-[var(--ink-secondary)]">
                How draining was this block?
              </span>
              <div className="flex gap-1.5">
                {(['low', 'medium', 'high'] as DrainLevel[]).map((lvl) => (
                  <button
                    key={lvl}
                    type="button"
                    onClick={() => setDrain(lvl)}
                    className={`min-h-[32px] rounded-lg px-2.5 py-1 text-xs font-semibold capitalize transition-colors ${
                      drain === lvl
                        ? 'bg-[var(--olive-700)] text-[var(--olive-ink)]'
                        : 'border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]'
                    }`}
                  >
                    {lvl}
                  </button>
                ))}
              </div>
            </div>

            <ul className="mt-3 space-y-1.5">
              {breakPrompts.map((prompt) => {
                const checked = Boolean(completedResets[prompt]);
                return (
                  <li key={prompt}>
                    <button
                      type="button"
                      onClick={() => toggleReset(prompt)}
                      aria-pressed={checked}
                      className={`flex w-full items-center gap-2.5 rounded-xl border px-3 py-2.5 text-left text-xs font-medium transition-all ${
                        checked
                          ? 'border-[var(--olive-700)] bg-[var(--olive-100)]/60 text-[var(--ink-muted)] line-through'
                          : 'border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-primary)] hover:border-[var(--border-strong)]'
                      }`}
                    >
                      <span
                        className={`inline-flex h-4 w-4 shrink-0 items-center justify-center rounded-full border text-[10px] font-bold ${
                          checked
                            ? 'border-[var(--olive-700)] bg-[var(--olive-700)] text-[var(--olive-ink)]'
                            : 'border-[var(--border-strong)] bg-transparent'
                        }`}
                        aria-hidden="true"
                      >
                        {checked ? '✓' : ''}
                      </span>
                      <span>{prompt}</span>
                    </button>
                  </li>
                );
              })}
            </ul>

            <p className="mt-3 rounded-xl border border-[var(--border-hairline)] bg-[var(--terracotta-100)] px-3 py-2.5 text-xs text-[var(--terracotta-container-ink)]">
              <strong>Anti-scroll nudge:</strong> Skip short-form feeds for {breakDurationMin}{' '}
              minutes so directed attention actually resets before the next window.
            </p>
          </div>
        </article>

        {/* Card 4: Cadence Insights & Effectiveness Coaching */}
        <article className="paper-card paper-card-hover rounded-3xl p-6 sm:p-7">
          <div className="flex items-center justify-between gap-2">
            <span className="rounded-full bg-[var(--bg-sand)] px-3 py-1 text-xs font-semibold text-[var(--ink-primary)]">
              4 · Cadence Insights &amp; Coaching
            </span>
            <span className="text-xs font-medium text-[var(--ink-secondary)]">
              Reversible · Data-grounded
            </span>
          </div>

          <h3 className="font-display mt-4 text-2xl font-medium text-[var(--ink-primary)]">
            Discover when focus holds—and where interruptions cluster
          </h3>
          <p className="mt-1.5 text-sm text-[var(--ink-secondary)]">
            Compare shielded vs. unshielded completion rates across hours and act on grounded,
            one-tap coaching suggestions with full user control.
          </p>

          <div className="mt-5 rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-4">
            <div className="flex items-end justify-between gap-2 border-b border-[var(--border-hairline)] pb-3">
              {HOURLY_BARS.map((bar) => (
                <div
                  key={bar.hour}
                  className="group flex flex-1 flex-col items-center gap-1.5"
                  title={`${bar.hour}: ${bar.focus}% focus, ${bar.interruptions} interruptions`}
                >
                  <div className="flex h-16 w-full items-end justify-center">
                    <div
                      style={{ height: `${bar.focus}%` }}
                      className={`w-7 rounded-t-lg transition-all duration-300 group-hover:opacity-85 ${
                        bar.interruptions >= 3
                          ? 'bg-[var(--terracotta-700)]'
                          : 'bg-[var(--moss-700)]'
                      }`}
                    />
                  </div>
                  <span className="font-mono-num text-[11px] font-medium text-[var(--ink-secondary)]">
                    {bar.hour}
                  </span>
                </div>
              ))}
            </div>

            <div className="mt-3 rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-3.5">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <p className="text-xs font-semibold text-[var(--ink-primary)]">
                    Protect 2:00 PM–3:30 PM with a timed shield interval
                  </p>
                  <p className="mt-0.5 text-xs text-[var(--ink-secondary)]">
                    4 interruptions clustered at 2 PM across 3 unshielded blocks.
                  </p>
                </div>
                <span className="font-mono-num rounded-md bg-[var(--bg-sand)] px-2 py-0.5 text-[11px] font-semibold uppercase text-[var(--ink-secondary)]">
                  {coachStatus}
                </span>
              </div>

              <div className="mt-3 flex flex-wrap gap-2">
                {coachStatus === 'proposed' ? (
                  <>
                    <button
                      type="button"
                      onClick={() => setCoachStatus('applied')}
                      className="btn-moss min-h-[36px] rounded-xl px-3.5 py-1.5 text-xs font-semibold"
                    >
                      Apply Timed Rule
                    </button>
                    <button
                      type="button"
                      onClick={() => setCoachStatus('dismissed')}
                      className="min-h-[36px] rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] px-3.5 py-1.5 text-xs font-semibold text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]"
                    >
                      Dismiss
                    </button>
                  </>
                ) : (
                  <button
                    type="button"
                    onClick={() => setCoachStatus('proposed')}
                    className="min-h-[36px] rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] px-3.5 py-1.5 text-xs font-semibold text-[var(--ink-primary)] hover:bg-[var(--bg-sand)]"
                  >
                    Reset suggestion
                  </button>
                )}
              </div>
            </div>
          </div>
        </article>
      </div>
    </section>
  );
}
