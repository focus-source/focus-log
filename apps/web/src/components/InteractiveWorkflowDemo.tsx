import { useEffect, useState } from 'react';

interface DemoStep {
  id: string;
  label: string;
  badge: string;
}

type PresetLoad = 'deep' | 'analytical' | 'routine';

const LOAD_PRESETS: Record<
  PresetLoad,
  { label: string; totalSec: number; breakMin: number; apps: string }
> = {
  deep: { label: 'Deep', totalSec: 45 * 60, breakMin: 10, apps: 'IG, X, YouTube, Slack' },
  analytical: { label: 'Analytical', totalSec: 35 * 60, breakMin: 8, apps: 'IG, X, News' },
  routine: { label: 'Routine', totalSec: 25 * 60, breakMin: 5, apps: 'Short Video' },
};

const DEMO_STEPS: ReadonlyArray<DemoStep> = [
  { id: 'focus', label: '1. Deep Focus', badge: 'Shielded' },
  { id: 'capture', label: '2. <300 ms Voice', badge: '184 ms' },
  { id: 'loops', label: '3. Open Loop', badge: 'Extracted' },
  { id: 'reentry', label: '4. Re-Entry Brief', badge: 'Recover' },
];

const WAVEFORM_HEIGHTS = [34, 72, 92, 54, 86, 62, 98, 48, 80, 58, 90, 44, 74, 52];

export function InteractiveWorkflowDemo() {
  const [activeStep, setActiveStep] = useState(0);
  const [autoAdvance, setAutoAdvance] = useState(false);
  const [preset, setPreset] = useState<PresetLoad>('deep');
  const [remainingSec, setRemainingSec] = useState(42 * 60 + 18);
  const [loopChecked, setLoopChecked] = useState(false);

  useEffect(() => {
    const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (!reduced) {
      setAutoAdvance(true);
    }
  }, []);

  useEffect(() => {
    if (!autoAdvance) {
      return undefined;
    }
    const timer = window.setInterval(() => {
      setActiveStep((prev) => (prev + 1) % DEMO_STEPS.length);
    }, 5000);
    return () => window.clearInterval(timer);
  }, [autoAdvance]);

  useEffect(() => {
    if (activeStep !== 0) {
      return undefined;
    }
    const tick = window.setInterval(() => {
      setRemainingSec((prev) => (prev > 1200 ? prev - 1 : LOAD_PRESETS[preset].totalSec - 162));
    }, 1000);
    return () => window.clearInterval(tick);
  }, [activeStep, preset]);

  const totalSec = LOAD_PRESETS[preset].totalSec;
  const progress = Math.max(0.08, Math.min(1, remainingSec / totalSec));
  const ringRadius = 64;
  const ringCircumference = 2 * Math.PI * ringRadius;
  const ringOffset = ringCircumference * (1 - progress);

  const mins = String(Math.floor(remainingSec / 60)).padStart(2, '0');
  const secs = String(remainingSec % 60).padStart(2, '0');

  function selectStep(index: number) {
    setAutoAdvance(false);
    setActiveStep(index);
  }

  function selectPreset(next: PresetLoad) {
    setAutoAdvance(false);
    setPreset(next);
    setRemainingSec(LOAD_PRESETS[next].totalSec - 162);
  }

  return (
    <div
      className="paper-card relative overflow-hidden rounded-3xl p-5 sm:p-6"
      onMouseEnter={() => setAutoAdvance(false)}
    >
      {/* Top interactive tab bar */}
      <div className="mb-4 flex flex-wrap items-center justify-between gap-2.5 border-b border-[var(--border-hairline)] pb-4">
        <div
          role="tablist"
          aria-label="Focus Log interactive workflow stages"
          className="flex flex-wrap gap-1.5"
        >
          {DEMO_STEPS.map((step, index) => {
            const isSelected = activeStep === index;
            return (
              <button
                key={step.id}
                type="button"
                role="tab"
                aria-selected={isSelected}
                onClick={() => selectStep(index)}
                className={`min-h-[36px] rounded-xl px-3 py-1.5 text-xs font-semibold transition-all ${
                  isSelected
                    ? 'bg-[var(--moss-700)] text-[var(--moss-ink)] shadow-xs'
                    : 'bg-[var(--bg-paper)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)] hover:text-[var(--ink-primary)]'
                }`}
              >
                {step.label}
              </button>
            );
          })}
        </div>

        <button
          type="button"
          onClick={() => setAutoAdvance((prev) => !prev)}
          className="text-xs font-semibold text-[var(--ink-muted)] underline decoration-[var(--border-strong)] underline-offset-4 transition-colors hover:text-[var(--ink-primary)]"
        >
          {autoAdvance ? 'Pause tour' : 'Auto-play'}
        </button>
      </div>

      {/* Interactive Stage Canvas */}
      <div
        aria-live="polite"
        className="min-h-[365px] rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-paper)] p-5 sm:p-6"
      >
        {activeStep === 0 && (
          <div key="focus" className="animate-fade-up flex h-full flex-col justify-between gap-5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="inline-flex items-center gap-1 rounded-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-1">
                {(Object.keys(LOAD_PRESETS) as PresetLoad[]).map((key) => {
                  const active = preset === key;
                  return (
                    <button
                      key={key}
                      type="button"
                      onClick={() => selectPreset(key)}
                      aria-pressed={active}
                      className={`rounded-full px-2.5 py-1 text-[11px] font-semibold transition-colors ${
                        active
                          ? 'bg-[var(--moss-100)] text-[var(--moss-container-ink)]'
                          : 'text-[var(--ink-muted)] hover:text-[var(--ink-primary)]'
                      }`}
                    >
                      {LOAD_PRESETS[key].label}
                    </button>
                  );
                })}
              </div>

              <span className="inline-flex items-center gap-1.5 rounded-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-1 text-xs font-semibold text-[var(--ink-secondary)]">
                <span className="animate-pulse-dot h-2 w-2 rounded-full bg-[var(--moss-700)]" />
                Shield Active
              </span>
            </div>

            <div className="flex flex-col items-center text-center">
              <p className="text-[11px] font-semibold uppercase tracking-widest text-[var(--ink-muted)]">
                Current Objective
              </p>
              <p className="font-display mt-1 text-lg font-medium text-[var(--ink-primary)]">
                Draft Q1 architecture &amp; finalize retry spec
              </p>

              {/* Animated Breathing Focus Ring */}
              <div className="relative mt-4 flex h-40 w-40 items-center justify-center">
                <div
                  aria-hidden="true"
                  className="animate-breathing-halo absolute inset-1 rounded-full"
                  style={{
                    background: 'radial-gradient(circle, var(--moss-100) 35%, transparent 72%)',
                  }}
                />
                <svg className="h-40 w-40 -rotate-90" viewBox="0 0 148 148" aria-hidden="true">
                  <circle
                    cx="74"
                    cy="74"
                    r={ringRadius}
                    fill="none"
                    stroke="var(--border-hairline)"
                    strokeWidth="6"
                  />
                  <circle
                    cx="74"
                    cy="74"
                    r={ringRadius}
                    fill="none"
                    stroke="var(--moss-700)"
                    strokeWidth="6"
                    strokeLinecap="round"
                    strokeDasharray={ringCircumference}
                    strokeDashoffset={ringOffset}
                    style={{ transition: 'stroke-dashoffset 600ms var(--ease-spring)' }}
                  />
                </svg>
                <div className="absolute inset-0 flex flex-col items-center justify-center">
                  <span className="font-mono-num text-3xl font-semibold tracking-tight text-[var(--ink-primary)]">
                    {mins}:{secs}
                  </span>
                  <span className="mt-0.5 text-[11px] font-medium text-[var(--ink-muted)]">
                    +{LOAD_PRESETS[preset].breakMin}m break
                  </span>
                </div>
              </div>

              <p className="mt-2 text-xs text-[var(--ink-muted)]">
                Shielded: {LOAD_PRESETS[preset].apps} · Auto-lifts at break
              </p>
            </div>

            <button
              type="button"
              onClick={() => selectStep(1)}
              className="btn-terracotta flex min-h-[46px] w-full items-center justify-center gap-2.5 rounded-2xl px-4 py-3 text-sm font-semibold shadow-sm"
            >
              <svg
                className="h-4 w-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2.2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z" />
                <path d="M19 10v2a7 7 0 0 1-14 0v-2" />
                <line x1="12" x2="12" y1="19" y2="22" />
              </svg>
              <span>Tap “I Got Interrupted” (Try &lt;300 ms capture)</span>
            </button>
          </div>
        )}

        {activeStep === 1 && (
          <div key="capture" className="animate-fade-up flex h-full flex-col justify-between gap-5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="inline-flex items-center gap-2 rounded-full bg-[var(--terracotta-100)] px-3 py-1 text-xs font-semibold text-[var(--terracotta-container-ink)]">
                <span className="animate-pulse-dot h-2 w-2 rounded-full bg-[var(--terracotta-700)]" />
                Focus Paused · 00:08
              </span>
              <span className="font-mono-num rounded-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3 py-1 text-xs font-semibold text-[var(--moss-container-ink)]">
                Mic start: 184 ms
              </span>
            </div>

            <div className="rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-5 text-center">
              <p className="text-xs font-semibold uppercase tracking-widest text-[var(--terracotta-700)]">
                Pre-Warmed Voice Capture
              </p>
              <div
                className="my-5 flex h-16 items-center justify-center gap-1.5"
                aria-hidden="true"
              >
                {WAVEFORM_HEIGHTS.map((height, idx) => (
                  <span
                    key={idx}
                    className="animate-wave-bar w-1.5 rounded-full bg-[var(--terracotta-700)]"
                    style={{
                      height: `${Math.round(height * 0.56)}px`,
                      animationDelay: `${idx * 75}ms`,
                    }}
                  />
                ))}
              </div>
              <p className="font-display text-base italic text-[var(--ink-primary)]">
                “Quick call from Sam about Q1 API retries—need to send him the timeout table before
                4 PM.”
              </p>
              <p className="mt-2 text-xs text-[var(--ink-muted)]">
                Auto-stops after brief silence (max 15s) · Local or encrypted STT
              </p>
            </div>

            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => selectStep(2)}
                className="btn-moss inline-flex min-h-[44px] items-center gap-2 rounded-xl px-4 py-2 text-xs font-semibold"
              >
                <span>Extract Open Loop →</span>
              </button>
            </div>
          </div>
        )}

        {activeStep === 2 && (
          <div key="loops" className="animate-fade-up flex h-full flex-col justify-between gap-5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="rounded-full bg-[var(--terracotta-100)] px-3 py-1 text-xs font-semibold text-[var(--terracotta-container-ink)]">
                Category: Call / Meeting
              </span>
              <span className="font-mono-num text-xs font-medium text-[var(--ink-muted)]">
                Duration: 01:40
              </span>
            </div>

            <div className="space-y-3">
              <div className="rounded-2xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-4">
                <p className="text-[11px] font-semibold uppercase tracking-wider text-[var(--ink-muted)]">
                  Parsed Summary
                </p>
                <p className="mt-1 text-sm font-medium text-[var(--ink-primary)]">
                  Quick call from Sam regarding Q1 API retry backoff thresholds.
                </p>
              </div>

              <div className="rounded-2xl border border-[var(--border-hairline)] bg-[var(--moss-100)]/60 p-4">
                <p className="text-[11px] font-semibold uppercase tracking-wider text-[var(--moss-container-ink)]">
                  Saved to Open Loops (Offloaded from Working Memory)
                </p>
                <label className="mt-2.5 flex cursor-pointer items-start gap-3">
                  <input
                    type="checkbox"
                    checked={loopChecked}
                    onChange={(e) => setLoopChecked(e.target.checked)}
                    className="mt-0.5 h-4 w-4 accent-[var(--moss-700)]"
                  />
                  <span
                    className={`text-sm font-semibold transition-all ${
                      loopChecked
                        ? 'text-[var(--ink-muted)] line-through'
                        : 'text-[var(--ink-primary)]'
                    }`}
                  >
                    Send retry timeout table to Sam ·{' '}
                    <span className="font-mono-num font-medium text-[var(--moss-container-ink)]">
                      Before 4:00 PM
                    </span>
                  </span>
                </label>
              </div>
            </div>

            <div className="flex justify-end">
              <button
                type="button"
                onClick={() => selectStep(3)}
                className="btn-moss inline-flex min-h-[44px] items-center gap-2 rounded-xl px-4 py-2 text-xs font-semibold"
              >
                <span>Generate Re-Entry Brief →</span>
              </button>
            </div>
          </div>
        )}

        {activeStep === 3 && (
          <div key="reentry" className="animate-fade-up flex h-full flex-col justify-between gap-5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="inline-flex items-center gap-1.5 rounded-full bg-[var(--moss-100)] px-3 py-1 text-xs font-semibold text-[var(--moss-container-ink)]">
                AI Re-Entry Brief Ready
              </span>
              <span className="font-mono-num text-xs font-medium text-[var(--ink-muted)]">
                {mins}:{secs} left in window
              </span>
            </div>

            <div className="rounded-2xl border-l-4 border-[var(--moss-700)] bg-[var(--bg-surface)] p-5 shadow-xs">
              <p className="text-[11px] font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
                Context Anchor
              </p>
              <p className="font-display mt-2 text-lg leading-relaxed text-[var(--ink-primary)]">
                “Before Sam’s call, you were drafting{' '}
                <strong>Q1 architecture &amp; retry spec</strong> with {mins}m left. Next step:
                finish the exponential backoff table in Section 3.”
              </p>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <button
                type="button"
                onClick={() => selectStep(0)}
                className="btn-moss min-h-[46px] rounded-xl px-4 py-2.5 text-sm font-semibold shadow-xs"
              >
                Resume Focus
              </button>
              <button
                type="button"
                onClick={() => selectStep(0)}
                className="min-h-[46px] rounded-xl border border-[var(--border-strong)] bg-[var(--bg-surface)] px-4 py-2.5 text-sm font-semibold text-[var(--ink-primary)] transition-colors hover:bg-[var(--bg-sand)]"
              >
                End / Take Break
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
