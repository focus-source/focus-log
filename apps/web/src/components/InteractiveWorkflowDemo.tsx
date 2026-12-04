import { useEffect, useState } from 'react';

interface DemoStep {
  id: string;
  label: string;
  badge: string;
}

const DEMO_STEPS: ReadonlyArray<DemoStep> = [
  { id: 'focus', label: '1. Deep Focus', badge: 'Shielded' },
  { id: 'capture', label: '2. <300 ms Voice', badge: '184 ms' },
  { id: 'loops', label: '3. Open Loop', badge: 'Extracted' },
  { id: 'reentry', label: '4. Re-Entry Brief', badge: 'Recover' },
];

const WAVEFORM_HEIGHTS = [38, 72, 94, 52, 86, 64, 98, 46, 78, 60, 88, 42];

export function InteractiveWorkflowDemo() {
  const [activeStep, setActiveStep] = useState(0);
  const [autoAdvance, setAutoAdvance] = useState(false);
  const [remainingSec, setRemainingSec] = useState(42 * 60 + 18);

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
    }, 4600);
    return () => window.clearInterval(timer);
  }, [autoAdvance]);

  useEffect(() => {
    if (activeStep !== 0) {
      return undefined;
    }
    const tick = window.setInterval(() => {
      setRemainingSec((prev) => (prev > 2200 ? prev - 1 : 42 * 60 + 18));
    }, 1000);
    return () => window.clearInterval(tick);
  }, [activeStep]);

  const mins = String(Math.floor(remainingSec / 60)).padStart(2, '0');
  const secs = String(remainingSec % 60).padStart(2, '0');

  function selectStep(index: number) {
    setAutoAdvance(false);
    setActiveStep(index);
  }

  return (
    <div
      className="paper-card relative overflow-hidden rounded-3xl p-5 sm:p-7"
      onMouseEnter={() => setAutoAdvance(false)}
    >
      <div className="mb-5 flex flex-wrap items-center justify-between gap-3 border-b border-[#E6E0D5] pb-4">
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
                className={`rounded-xl px-3 py-1.5 text-xs font-semibold transition-all ${
                  isSelected
                    ? 'bg-[#244B41] text-[#FAF8F4] shadow-sm'
                    : 'bg-[#FAF8F4] text-[#57534E] hover:bg-[#F2EDE4]'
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
          className="text-xs font-medium text-[#78716C] underline decoration-[#E6E0D5] underline-offset-4 hover:text-[#1C1917]"
        >
          {autoAdvance ? 'Pause tour' : 'Auto-play'}
        </button>
      </div>

      {/* Stage Canvas */}
      <div className="min-h-[340px] rounded-2xl border border-[#E6E0D5] bg-[#FAF8F4] p-5 sm:p-6">
        {activeStep === 0 && (
          <div key="focus" className="flex h-full flex-col justify-between gap-6">
            <div className="flex items-center justify-between gap-3">
              <span className="inline-flex items-center gap-2 rounded-full bg-[#E6F0EC] px-3 py-1 text-xs font-semibold text-[#244B41]">
                <span className="h-2 w-2 rounded-full bg-[#2E5E52]" />
                Deep / Creative Window
              </span>
              <span className="rounded-full border border-[#E6E0D5] bg-white px-3 py-1 text-xs font-medium text-[#57534E]">
                App Shield Active · 4 apps
              </span>
            </div>

            <div className="my-2 text-center">
              <p className="text-xs font-semibold uppercase tracking-widest text-[#78716C]">
                Current Objective
              </p>
              <p className="mt-1 text-base font-semibold text-[#1C1917]">
                Draft Q1 architecture &amp; finalize retry spec
              </p>
              <p
                aria-live="off"
                className="font-mono-num mt-4 text-5xl font-semibold tracking-tight text-[#1C1917] sm:text-6xl"
              >
                {mins}:{secs}
              </p>
              <p className="mt-2 text-xs text-[#57534E]">
                Break in 42m · Ambient Brown Noise · Shields auto-lift on break
              </p>
            </div>

            <div className="flex flex-col gap-2.5 sm:flex-row">
              <button
                type="button"
                onClick={() => selectStep(1)}
                className="flex-1 rounded-xl bg-[#C26D3A] px-4 py-3 text-sm font-semibold text-white shadow-sm transition-colors hover:bg-[#A25529]"
              >
                I Got Interrupted (Tap &lt;300 ms)
              </button>
              <button
                type="button"
                onClick={() => selectStep(3)}
                className="rounded-xl border border-[#D8D0C3] bg-white px-4 py-3 text-xs font-semibold text-[#57534E] hover:bg-[#F2EDE4]"
              >
                Preview Re-Entry
              </button>
            </div>
          </div>
        )}

        {activeStep === 1 && (
          <div key="capture" className="flex h-full flex-col justify-between gap-5">
            <div className="flex items-center justify-between gap-2">
              <span className="inline-flex items-center gap-2 rounded-full bg-[#FBECE3] px-3 py-1 text-xs font-semibold text-[#A25529]">
                <span className="h-2 w-2 rounded-full bg-[#C26D3A]" />
                Focus Paused · Capturing Voice
              </span>
              <span className="font-mono-num rounded-lg border border-[#F3D2BE] bg-white px-2.5 py-1 text-xs font-semibold text-[#A25529]">
                Started in 184 ms
              </span>
            </div>

            <div className="rounded-2xl border border-[#E6E0D5] bg-white p-4">
              <div className="flex h-12 items-center justify-center gap-1.5" aria-hidden="true">
                {WAVEFORM_HEIGHTS.map((height, idx) => (
                  <span
                    key={idx}
                    style={{
                      height: `${height}%`,
                      animationDelay: `${idx * 75}ms`,
                    }}
                    className="animate-wave-bar w-1.5 rounded-full bg-[#C26D3A]"
                  />
                ))}
              </div>
              <p className="mt-3 text-center text-sm italic text-[#1C1917]">
                &ldquo;Quick call from Sam — need to send the retry timeout table before 4
                PM.&rdquo;
              </p>
              <p className="mt-1.5 text-center text-xs text-[#78716C]">
                Pre-warmed recorder · Auto-stops on silence (15s cap)
              </p>
            </div>

            <button
              type="button"
              onClick={() => selectStep(2)}
              className="w-full rounded-xl bg-[#1C1917] px-4 py-3 text-sm font-semibold text-[#FAF8F4] hover:bg-[#2E2926]"
            >
              Extract Structured Context &amp; Open Loop -&gt;
            </button>
          </div>
        )}

        {activeStep === 2 && (
          <div key="loops" className="flex h-full flex-col justify-between gap-4">
            <div className="flex items-center justify-between">
              <span className="rounded-full bg-[#FBECE3] px-3 py-1 text-xs font-semibold text-[#A25529]">
                Category: Call / Meeting
              </span>
              <span className="font-mono-num text-xs text-[#57534E]">Elapsed 00:14</span>
            </div>

            <div className="rounded-2xl border border-[#E6E0D5] bg-white p-4">
              <p className="text-xs font-semibold uppercase tracking-wider text-[#78716C]">
                Structured Summary
              </p>
              <p className="mt-1 text-sm font-medium text-[#1C1917]">
                Unplanned sync with Sam surfaced a deliverable outside the current focus block.
              </p>

              <div className="mt-4 rounded-xl border border-[#D6E2DC] bg-[#F4F8F6] p-3.5">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-semibold text-[#244B41]">Saved to Open Loops</span>
                  <span className="rounded bg-white px-2 py-0.5 text-[11px] font-medium text-[#57534E]">
                    Due: Before 4 PM
                  </span>
                </div>
                <p className="mt-1.5 text-sm font-semibold text-[#1C1917]">
                  Send retry timeout table to Sam
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={() => selectStep(3)}
              className="w-full rounded-xl bg-[#244B41] px-4 py-3 text-sm font-semibold text-[#FAF8F4] hover:bg-[#1B3A32]"
            >
              Generate AI Re-Entry Brief -&gt;
            </button>
          </div>
        )}

        {activeStep === 3 && (
          <div key="reentry" className="flex h-full flex-col justify-between gap-4">
            <div className="flex items-center justify-between">
              <span className="rounded-full bg-[#E6F0EC] px-3 py-1 text-xs font-semibold text-[#244B41]">
                AI Re-Entry Brief Ready
              </span>
              <span className="font-mono-num text-xs text-[#57534E]">37:12 left</span>
            </div>

            <div className="rounded-2xl bg-[#244B41] p-5 text-[#FAF8F4]">
              <p className="text-xs font-semibold uppercase tracking-wider text-[#B6D4C9]">
                Pick Up Where You Left Off
              </p>
              <p className="font-display mt-2 text-lg leading-snug">
                You parked Sam&apos;s timeout request cleanly in Open Loops. Resume Section 3
                (backoff thresholds) of the Q1 architecture draft.
              </p>
              <div className="mt-3 flex flex-wrap gap-2 text-xs text-[#DCECE5]">
                <span className="rounded-lg bg-white/10 px-2.5 py-1">Mental context offloaded</span>
                <span className="rounded-lg bg-white/10 px-2.5 py-1">App shields armed</span>
              </div>
            </div>

            <div className="flex flex-col gap-2.5 sm:flex-row">
              <button
                type="button"
                onClick={() => selectStep(0)}
                className="flex-1 rounded-xl bg-[#1C1917] px-4 py-3 text-sm font-semibold text-[#FAF8F4] hover:bg-[#2E2926]"
              >
                Resume Focus cleanly
              </button>
              <button
                type="button"
                onClick={() => selectStep(0)}
                className="rounded-xl border border-[#D8D0C3] bg-white px-4 py-3 text-xs font-semibold text-[#57534E] hover:bg-[#F2EDE4]"
              >
                End &amp; Take Break (Non-Punitive)
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
