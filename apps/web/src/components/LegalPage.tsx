import { Footer } from './Footer.js';
import { Navbar } from './Navbar.js';

interface LegalPageProps {
  kind: 'privacy' | 'terms';
  waitlistEnabled: boolean;
  siteUrl: string;
}

export function LegalPage({ kind, waitlistEnabled, siteUrl }: LegalPageProps) {
  const isPrivacy = kind === 'privacy';

  return (
    <div className="min-h-screen bg-[var(--bg-paper)] text-[var(--ink-primary)]">
      <Navbar waitlistEnabled={waitlistEnabled} />

      <main id="main-content" className="mx-auto max-w-3xl px-4 py-14 sm:px-6">
        <article className="paper-card rounded-3xl p-7 sm:p-10">
          <p className="text-xs font-semibold uppercase tracking-widest text-[var(--moss-container-ink)]">
            {isPrivacy ? 'Privacy Principles' : 'Terms of Early Access'}
          </p>
          <h1 className="font-display mt-3 text-3xl font-medium text-[var(--ink-primary)] sm:text-4xl">
            {isPrivacy
              ? 'Privacy & On-Device Processing Commitments'
              : 'Focus Log Waitlist & Early Access Terms'}
          </h1>

          {isPrivacy ? (
            <div className="mt-6 space-y-4 text-sm leading-relaxed text-[var(--ink-secondary)]">
              <p>
                <strong className="text-[var(--ink-primary)]">On-device privacy control:</strong>{' '}
                Users can set their Focus Log mobile app to <em>On-Device Only</em>, which blocks
                cloud AI calls and audio uploads completely while preserving local open-loop
                extraction and window sizing.
              </p>
              <p>
                <strong className="text-[var(--ink-primary)]">Auto-expiring audio:</strong> When
                cloud voice transcription is enabled, raw interruption audio expires automatically
                on a short user-configured retention window (default 7 days) and is removed on
                account deletion.
              </p>
              <p>
                <strong className="text-[var(--ink-primary)]">Waitlist data hygiene:</strong> Your
                email and preferred mobile platform are stored solely to coordinate beta access
                invitations and optional referral tracking. We never sell or share waitlist emails
                with third-party brokers.
              </p>
            </div>
          ) : (
            <div className="mt-6 space-y-4 text-sm leading-relaxed text-[var(--ink-secondary)]">
              <p>
                <strong className="text-[var(--ink-primary)]">Early access invitations:</strong>{' '}
                Joining the waitlist reserves a spot in our progressive iOS (TestFlight) and Android
                rollout. Waitlist availability may be toggled dynamically via Cloudflare Flagship.
              </p>
              <p>
                <strong className="text-[var(--ink-primary)]">Contact:</strong> For beta access or
                privacy questions, contact{' '}
                <a
                  href="mailto:hello@focus-log.com"
                  className="font-semibold text-[var(--moss-container-ink)] underline"
                >
                  hello@focus-log.com
                </a>
                .
              </p>
            </div>
          )}

          <div className="mt-8 border-t border-[var(--border-hairline)] pt-6">
            <a
              href="/"
              className="inline-flex items-center gap-2 text-sm font-semibold text-[var(--moss-container-ink)] hover:underline"
            >
              &lt;- Back to Focus Log home
            </a>
          </div>
        </article>
      </main>

      <Footer
        waitlistEnabled={waitlistEnabled}
        siteUrl={siteUrl}
        waitlistCount={0}
        showBottomCta={false}
      />
    </div>
  );
}
