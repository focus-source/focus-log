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
      className="mx-auto max-w-6xl px-4 pb-16 pt-10 sm:px-6 sm:pb-24 sm:pt-14"
    >
      <div className="grid items-center gap-12 lg:grid-cols-12 lg:gap-10">
        <div className="min-w-0 lg:col-span-6">
          <div className="inline-flex items-center gap-2 rounded-full border border-[#E6E0D5] bg-white px-3.5 py-1.5 text-xs font-semibold text-[#244B41] shadow-xs">
            <span className="h-2 w-2 rounded-full bg-[#C26D3A]" />
            <span>AI-Assisted Mobile Focus Companion · iOS &amp; Android</span>
          </div>

          <h1
            id="hero-heading"
            className="font-display mt-6 text-4xl font-medium leading-[1.08] text-[#1C1917] sm:text-5xl lg:text-[3.5rem]"
          >
            Protect deep work. Recover flow in a single tap.
          </h1>

          <p className="mt-5 max-w-xl text-base leading-relaxed text-[#57534E] sm:text-lg">
            Adapt focus windows and restorative breaks to your cognitive load and energy—and capture
            interruptions in <strong className="font-semibold text-[#1C1917]">&lt;300 ms</strong> by
            voice so you never lose your train of thought or open loops.
          </p>

          <div className="mt-7">
            <WaitlistForm
              variant="hero"
              waitlistEnabled={waitlistEnabled}
              siteUrl={siteUrl}
              initialCount={waitlistCount}
            />
          </div>

          <div className="mt-6 flex flex-wrap items-center gap-x-5 gap-y-2 text-xs font-medium text-[#57534E]">
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[#2E5E52]" aria-hidden="true" />
              &lt;300 ms pre-warmed voice capture
            </span>
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[#2E5E52]" aria-hidden="true" />
              On-device privacy mode
            </span>
            <span className="inline-flex items-center gap-1.5">
              <span className="h-1.5 w-1.5 rounded-full bg-[#2E5E52]" aria-hidden="true" />
              iOS Screen Time &amp; Android Shields
            </span>
          </div>
        </div>

        <div className="min-w-0 lg:col-span-6">
          <InteractiveWorkflowDemo />
        </div>
      </div>
    </section>
  );
}
