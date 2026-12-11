import { BrandLogoMark } from './Navbar.js';
import { WaitlistForm } from './WaitlistForm.js';

interface FooterProps {
  waitlistEnabled: boolean;
  siteUrl: string;
  waitlistCount: number;
  showBottomCta?: boolean;
}

export function Footer({
  waitlistEnabled,
  siteUrl,
  waitlistCount,
  showBottomCta = true,
}: FooterProps) {
  return (
    <footer className="border-t border-[var(--border-hairline)] bg-[var(--bg-sand)]/60">
      {showBottomCta && (
        <div className="mx-auto max-w-6xl px-4 py-16 sm:px-6">
          <div className="paper-card rounded-3xl p-6 sm:p-10">
            <div className="grid items-center gap-8 lg:grid-cols-12">
              <div className="min-w-0 lg:col-span-6">
                <p className="text-xs font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
                  {waitlistEnabled ? 'Early Access Waitlist' : 'Private Cohort Update'}
                </p>
                <h2 className="font-display mt-2 text-3xl font-medium text-[var(--ink-primary)] sm:text-4xl">
                  {waitlistEnabled
                    ? 'Stop rebuilding mental context after every interruption.'
                    : 'Calm deep work starts with the right interruption workflow.'}
                </h2>
                <p className="mt-3 text-sm leading-relaxed text-[var(--ink-secondary)]">
                  Join builders, researchers, and engineers testing Focus Log on iOS and Android.
                </p>
              </div>
              <div className="min-w-0 lg:col-span-6">
                <WaitlistForm
                  variant="footer"
                  waitlistEnabled={waitlistEnabled}
                  siteUrl={siteUrl}
                  initialCount={waitlistCount}
                />
              </div>
            </div>
          </div>
        </div>
      )}

      <div className="mx-auto max-w-6xl px-4 pb-12 pt-8 sm:px-6">
        <div className="flex flex-col justify-between gap-8 border-t border-[var(--border-hairline)] pt-8 md:flex-row md:items-center">
          <div>
            <a href="/" className="inline-flex items-center gap-2.5 text-[var(--ink-primary)]">
              <BrandLogoMark className="h-7 w-7" />
              <span className="font-display text-lg font-semibold">Focus Log</span>
            </a>
            <p className="mt-2 text-xs text-[var(--ink-muted)]">
              Adaptive focus windows, &lt;300 ms voice capture, and AI Re-Entry Briefs.
            </p>
          </div>

          <div className="flex flex-wrap gap-x-6 gap-y-2 text-xs font-medium text-[var(--ink-secondary)]">
            <a href="/#how-it-works" className="hover:text-[var(--ink-primary)]">
              How It Works
            </a>
            <a href="/#comparison" className="hover:text-[var(--ink-primary)]">
              Comparison
            </a>
            <a href="/#psychology-privacy" className="hover:text-[var(--ink-primary)]">
              Psychology &amp; Privacy
            </a>
            <a href="/privacy" className="hover:text-[var(--ink-primary)]">
              Privacy Policy
            </a>
            <a href="/terms" className="hover:text-[var(--ink-primary)]">
              Terms
            </a>
            <a href="mailto:hello@focus-log.com" className="hover:text-[var(--ink-primary)]">
              hello@focus-log.com
            </a>
          </div>
        </div>

        <p className="mt-6 text-xs text-[var(--ink-muted)]">
          © 2026 Focus Log. Crafted for calm deep work.
        </p>
      </div>
    </footer>
  );
}
