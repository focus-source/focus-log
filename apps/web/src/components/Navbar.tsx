import { useState } from 'react';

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
      <rect width="64" height="64" rx="16" fill="#244B41" />
      <circle cx="32" cy="32" r="18" stroke="#FAF8F4" strokeWidth="2.75" strokeOpacity="0.35" />
      <path
        d="M32 14C41.941 14 50 22.059 50 32C50 41.941 41.941 50 32 50"
        stroke="#FAF8F4"
        strokeWidth="3"
        strokeLinecap="round"
      />
      <circle cx="32" cy="32" r="5" fill="#C26D3A" />
      <path d="M32 20V25" stroke="#FAF8F4" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  );
}

export function Navbar({ waitlistEnabled, onSelectJoin }: NavbarProps) {
  const [mobileOpen, setMobileOpen] = useState(false);

  const navLinks = [
    { href: '/#how-it-works', label: 'How It Works' },
    { href: '/#comparison', label: 'Wedge Features' },
    { href: '/#psychology-privacy', label: 'Psychology & Privacy' },
  ];

  return (
    <header className="sticky top-0 z-40 px-4 pt-4 sm:px-6">
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-[#244B41] focus:px-4 focus:py-2 focus:text-sm focus:font-semibold focus:text-white"
      >
        Skip to main content
      </a>

      <nav
        aria-label="Primary"
        className="glass-nav mx-auto flex max-w-6xl items-center justify-between rounded-2xl px-4 py-3 sm:px-6"
      >
        <a
          href="/"
          className="flex items-center gap-2.5 text-[#1C1917] transition-opacity hover:opacity-85"
        >
          <BrandLogoMark className="h-8 w-8 shrink-0" />
          <span className="font-display text-xl font-semibold tracking-tight">Focus Log</span>
        </a>

        <div className="hidden items-center gap-7 md:flex">
          {navLinks.map((link) => (
            <a
              key={link.href}
              href={link.href}
              className="text-sm font-medium text-[#57534E] transition-colors hover:text-[#1C1917]"
            >
              {link.label}
            </a>
          ))}
        </div>

        <div className="hidden items-center gap-3 md:flex">
          {waitlistEnabled ? (
            <a
              href="/#hero-waitlist"
              onClick={onSelectJoin}
              className="inline-flex items-center gap-2 rounded-xl bg-[#244B41] px-4 py-2.5 text-sm font-semibold text-[#FAF8F4] shadow-sm transition-all hover:bg-[#1B3A32] active:scale-[0.99]"
            >
              Join Waitlist
            </a>
          ) : (
            <a
              href="/#how-it-works"
              className="inline-flex items-center gap-2 rounded-xl border border-[#D6CEC2] bg-white px-4 py-2 text-sm font-semibold text-[#1C1917] transition-colors hover:bg-[#F2EDE4]"
            >
              See How It Works
            </a>
          )}
        </div>

        <button
          type="button"
          className="inline-flex items-center justify-center rounded-xl border border-[#E6E0D5] bg-white p-2 text-[#1C1917] md:hidden"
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
            {mobileOpen ? <path d="M18 6L6 18M6 6l12 12" /> : <path d="M4 7h16M4 12h16M4 17h16" />}
          </svg>
        </button>
      </nav>

      {mobileOpen && (
        <div className="paper-card mx-auto mt-2 max-w-6xl rounded-2xl p-4 md:hidden">
          <div className="flex flex-col gap-3">
            {navLinks.map((link) => (
              <a
                key={link.href}
                href={link.href}
                onClick={() => setMobileOpen(false)}
                className="rounded-lg px-2 py-1.5 text-sm font-medium text-[#57534E] hover:bg-[#F2EDE4] hover:text-[#1C1917]"
              >
                {link.label}
              </a>
            ))}
            <div className="border-t border-[#E6E0D5] pt-2">
              {waitlistEnabled ? (
                <a
                  href="/#hero-waitlist"
                  onClick={() => setMobileOpen(false)}
                  className="block w-full rounded-xl bg-[#244B41] px-4 py-2.5 text-center text-sm font-semibold text-[#FAF8F4]"
                >
                  Join Waitlist
                </a>
              ) : (
                <a
                  href="/#how-it-works"
                  onClick={() => setMobileOpen(false)}
                  className="block w-full rounded-xl border border-[#D6CEC2] bg-white px-4 py-2.5 text-center text-sm font-semibold text-[#1C1917]"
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
