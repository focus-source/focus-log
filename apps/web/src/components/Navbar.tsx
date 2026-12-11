import { useEffect, useState } from 'react';

interface NavbarProps {
  waitlistEnabled: boolean;
  onSelectJoin?: () => void;
}

export function BrandLogoMark({ className = 'h-8 w-8' }: { className?: string }) {
  return (
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 64 64"
      fill="none"
      className={className}
      aria-hidden="true"
    >
      <rect width="64" height="64" rx="16" fill="var(--moss-700)" />
      <circle
        cx="32"
        cy="32"
        r="18"
        stroke="var(--moss-ink)"
        strokeWidth="2.75"
        strokeOpacity="0.35"
      />
      <path
        d="M32 14C41.941 14 50 22.059 50 32C50 41.941 41.941 50 32 50"
        stroke="var(--moss-ink)"
        strokeWidth="3"
        strokeLinecap="round"
      />
      <circle cx="32" cy="32" r="5" fill="var(--terracotta-700)" />
      <path d="M32 20V25" stroke="var(--moss-ink)" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  );
}

export function Navbar({ waitlistEnabled, onSelectJoin }: NavbarProps) {
  const [mobileOpen, setMobileOpen] = useState(false);
  const [isDark, setIsDark] = useState(false);
  const [scrollProgress, setScrollProgress] = useState(0);

  useEffect(() => {
    setIsDark(document.documentElement.getAttribute('data-theme') === 'dark');

    function handleScroll() {
      const doc = document.documentElement;
      const scrollable = doc.scrollHeight - window.innerHeight;
      if (scrollable <= 0) {
        setScrollProgress(0);
        return;
      }
      setScrollProgress(Math.min(100, Math.max(0, (window.scrollY / scrollable) * 100)));
    }

    handleScroll();
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  function toggleTheme() {
    const nextDark = !isDark;
    setIsDark(nextDark);
    if (nextDark) {
      document.documentElement.setAttribute('data-theme', 'dark');
    } else {
      document.documentElement.removeAttribute('data-theme');
    }
    try {
      localStorage.setItem('fl-theme', nextDark ? 'dark' : 'light');
    } catch {
      // Ignore storage failures in restricted contexts
    }
  }

  const navLinks = [
    { href: '/#how-it-works', label: 'How It Works' },
    { href: '/#comparison', label: 'Wedge Features' },
    { href: '/#psychology-privacy', label: 'Psychology & Privacy' },
  ];

  return (
    <header className="sticky top-0 z-40 px-4 pt-3 sm:px-6">
      {/* Subtle reading progress hairline */}
      <div
        aria-hidden="true"
        className="pointer-events-none fixed left-0 top-0 z-50 h-[2.5px] bg-[var(--moss-700)] transition-[width] duration-150"
        style={{ width: `${scrollProgress}%` }}
      />

      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-[var(--moss-700)] focus:px-4 focus:py-2 focus:text-sm focus:font-semibold focus:text-[var(--moss-ink)]"
      >
        Skip to main content
      </a>

      <nav
        aria-label="Primary"
        className="glass-nav mx-auto flex max-w-6xl items-center justify-between rounded-2xl px-4 py-2.5 sm:px-5"
      >
        <a
          href="/"
          className="flex items-center gap-2.5 text-[var(--ink-primary)] transition-opacity hover:opacity-85"
        >
          <BrandLogoMark className="h-8 w-8 shrink-0" />
          <span className="font-display text-xl font-semibold tracking-tight">Focus Log</span>
        </a>

        <div className="hidden items-center gap-7 md:flex">
          {navLinks.map((link) => (
            <a
              key={link.href}
              href={link.href}
              className="text-sm font-medium text-[var(--ink-secondary)] transition-colors hover:text-[var(--ink-primary)]"
            >
              {link.label}
            </a>
          ))}
        </div>

        <div className="hidden items-center gap-2.5 md:flex">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label={
              isDark ? 'Switch to Warm Parchment light theme' : 'Switch to Warm Loam dark theme'
            }
            aria-pressed={isDark}
            title={isDark ? 'Warm Parchment (Light)' : 'Warm Loam (Dark)'}
            className="inline-flex h-10 w-10 items-center justify-center rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)] transition-colors hover:border-[var(--border-strong)] hover:text-[var(--ink-primary)]"
          >
            {isDark ? (
              <svg
                className="h-4 w-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <circle cx="12" cy="12" r="4" />
                <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41" />
              </svg>
            ) : (
              <svg
                className="h-4 w-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
              </svg>
            )}
          </button>

          {waitlistEnabled ? (
            <a
              href="/#hero-waitlist"
              onClick={onSelectJoin}
              className="btn-moss inline-flex min-h-[42px] items-center gap-2 rounded-xl px-4 py-2 text-sm font-semibold shadow-sm"
            >
              Join Waitlist
            </a>
          ) : (
            <a
              href="/#how-it-works"
              className="inline-flex min-h-[42px] items-center gap-2 rounded-xl border border-[var(--border-strong)] bg-[var(--bg-surface)] px-4 py-2 text-sm font-semibold text-[var(--ink-primary)] transition-colors hover:bg-[var(--bg-sand)]"
            >
              See How It Works
            </a>
          )}
        </div>

        <div className="flex items-center gap-2 md:hidden">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label={
              isDark ? 'Switch to Warm Parchment light theme' : 'Switch to Warm Loam dark theme'
            }
            aria-pressed={isDark}
            className="inline-flex h-10 w-10 items-center justify-center rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-secondary)]"
          >
            {isDark ? (
              <svg
                className="h-4 w-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <circle cx="12" cy="12" r="4" />
                <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41" />
              </svg>
            ) : (
              <svg
                className="h-4 w-4"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                aria-hidden="true"
              >
                <path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" />
              </svg>
            )}
          </button>

          <button
            type="button"
            className="inline-flex h-10 w-10 items-center justify-center rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] text-[var(--ink-primary)]"
            aria-label="Toggle navigation menu"
            aria-expanded={mobileOpen}
            onClick={() => setMobileOpen((prev) => !prev)}
          >
            <svg
              className="h-5 w-5"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              aria-hidden="true"
            >
              {mobileOpen ? (
                <path d="M18 6L6 18M6 6l12 12" />
              ) : (
                <path d="M4 7h16M4 12h16M4 17h16" />
              )}
            </svg>
          </button>
        </div>
      </nav>

      {mobileOpen && (
        <div className="paper-card animate-fade-up mx-auto mt-2 max-w-6xl rounded-2xl p-4 md:hidden">
          <div className="flex flex-col gap-2">
            {navLinks.map((link) => (
              <a
                key={link.href}
                href={link.href}
                onClick={() => setMobileOpen(false)}
                className="rounded-xl px-3 py-2.5 text-sm font-medium text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)] hover:text-[var(--ink-primary)]"
              >
                {link.label}
              </a>
            ))}
            <div className="border-t border-[var(--border-hairline)] pt-3">
              {waitlistEnabled ? (
                <a
                  href="/#hero-waitlist"
                  onClick={() => setMobileOpen(false)}
                  className="btn-moss block w-full rounded-xl px-4 py-3 text-center text-sm font-semibold"
                >
                  Join Waitlist
                </a>
              ) : (
                <a
                  href="/#how-it-works"
                  onClick={() => setMobileOpen(false)}
                  className="block w-full rounded-xl border border-[var(--border-strong)] bg-[var(--bg-surface)] px-4 py-3 text-center text-sm font-semibold text-[var(--ink-primary)]"
                >
                  See How It Works
                </a>
              )}
            </div>
          </div>
        </div>
      )}
    </header>
  );
}
