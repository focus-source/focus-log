import { InteractiveWorkflowDemo } from './InteractiveWorkflowDemo.js';
import { WaitlistForm } from './WaitlistForm.js';

interface HeroSectionProps {
  waitlistEnabled: boolean;
  siteUrl: string;
  waitlistCount: number;
}

export function HeroSection({ waitlistEnabled, siteUrl, waitlistCount }: HeroSectionProps) {
  return (
    <section
      id="hero-waitlist"
      aria-labelledby="hero-heading"
      className="relative mx-auto max-w-6xl overflow-hidden px-4 pb-16 pt-10 sm:px-6 sm:pb-24 sm:pt-14"
    >
      {/* Subtle organic botanical aura */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute -right-24 -top-16 h-80 w-80 rounded-full opacity-50 blur-3xl"
        style={{
          background:
            'radial-gradient(circle, var(--moss-100) 0%, var(--terracotta-100) 58%, transparent 78%)',
        }}
      />

      <div className="relative grid items-center gap-12 lg:grid-cols-12 lg:gap-10">
        <div className="animate-fade-up min-w-0 lg:col-span-6">
          <div className="inline-flex items-center gap-2 rounded-full border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-3.5 py-1.5 text-xs font-semibold text-[var(--moss-container-ink)] shadow-xs">
            <span className="animate-pulse-dot h-2 w-2 rounded-full bg-[var(--terracotta-700)]" />
            <span>AI-Assisted Mobile Focus Companion · iOS &amp; Android</span>
          </div>

          <h1
            id="hero-heading"
            className="font-display mt-6 text-4xl font-medium leading-[1.06] text-[var(--ink-primary)] sm:text-5xl lg:text-[3.55rem]"
          >
            Protect deep work.{' '}
            <span className="italic text-[var(--terracotta-700)]">Recover flow</span> in a single
            tap.
          </h1>

          <p className="mt-5 max-w-xl text-base leading-relaxed text-[var(--ink-secondary)] sm:text-lg">
            Adapt focus windows and restorative breaks to your cognitive load and energy—and capture
            interruptions in{' '}
            <strong className="font-semibold text-[var(--ink-primary)]">&lt;300 ms</strong> by voice
            so you never lose your train of thought or open loops.
          </p>

          <div className="mt-7">
            <WaitlistForm
              variant="hero"
              waitlistEnabled={waitlistEnabled}
              siteUrl={siteUrl}
              initialCount={waitlistCount}
            />
          </div>

          <div className="mt-6 flex flex-wrap items-center gap-x-5 gap-y-2.5 text-xs font-medium text-[var(--ink-secondary)]">
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[var(--moss-700)]" aria-hidden="true" />
              &lt;300 ms pre-warmed voice capture
            </span>
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[var(--moss-700)]" aria-hidden="true" />
              On-device privacy mode
            </span>
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[var(--moss-700)]" aria-hidden="true" />
              iOS Screen Time &amp; Android Shields
            </span>
          </div>
        </div>

        <div className="animate-fade-up min-w-0 lg:col-span-6" style={{ animationDelay: '90ms' }}>
          <InteractiveWorkflowDemo />
        </div>
      </div>
    </section>
  );
}
