import { useEffect, useId, useState, type FormEvent } from 'react';
import { WAITLIST_DISPLAY_OFFSET, type WaitlistPlatform } from '../lib/waitlist.js';

interface WaitlistFormProps {
  variant: 'hero' | 'footer';
  waitlistEnabled: boolean;
  siteUrl: string;
  initialCount?: number;
}

type SubmitState =
  | { status: 'idle' }
  | { status: 'submitting' }
  | { status: 'error'; message: string }
  | {
      status: 'confirmed';
      alreadyJoined: boolean;
      referralCode: string;
      platform: WaitlistPlatform;
      waitlistPosition?: number;
    };

const PLATFORM_OPTIONS: ReadonlyArray<{ value: WaitlistPlatform; label: string }> = [
  { value: 'ios', label: 'iOS' },
  { value: 'android', label: 'Android' },
  { value: 'both', label: 'Both' },
];

export function WaitlistForm({
  variant,
  waitlistEnabled,
  siteUrl,
  initialCount = WAITLIST_DISPLAY_OFFSET,
}: WaitlistFormProps) {
  const emailId = useId();
  const roleId = useId();
  const errorId = useId();

  const [email, setEmail] = useState('');
  const [role, setRole] = useState('');
  const [platform, setPlatform] = useState<WaitlistPlatform>('both');
  const [companyWebsite, setCompanyWebsite] = useState('');
  const [referredBy, setReferredBy] = useState('');
  const [formStartedAt, setFormStartedAt] = useState<number | undefined>(undefined);
  const [submitState, setSubmitState] = useState<SubmitState>({ status: 'idle' });
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    setFormStartedAt(Date.now());
    const params = new URLSearchParams(window.location.search);
    const refParam = params.get('ref')?.trim();
    if (refParam && /^FL-[A-Z0-9]{6}$/i.test(refParam)) {
      setReferredBy(refParam.toUpperCase());
    }
  }, []);

  if (!waitlistEnabled) {
    return (
      <div data-testid={`waitlist-paused-${variant}`} className="paper-card rounded-2xl p-6">
        <div className="flex items-start gap-3">
          <span className="mt-1 inline-flex h-2.5 w-2.5 shrink-0 rounded-full bg-[var(--terracotta-700)]" />
          <div>
            <p className="text-sm font-semibold text-[var(--ink-primary)]">
              Early access waitlist is currently paused
            </p>
            <p className="mt-1 text-sm text-[var(--ink-secondary)]">
              Our current private beta cohort for iOS and Android is full. Explore how Focus Log
              protects deep work and check back soon for the next onboarding wave.
            </p>
            <a
              href="#how-it-works"
              className="mt-4 inline-flex items-center gap-1.5 text-sm font-semibold text-[var(--moss-container-ink)] underline decoration-[var(--border-strong)] underline-offset-4 hover:decoration-[var(--moss-700)]"
            >
              Explore the interactive workflow
              <span aria-hidden="true">-&gt;</span>
            </a>
          </div>
        </div>
      </div>
    );
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const trimmedEmail = email.trim();
    if (!trimmedEmail || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmedEmail)) {
      setSubmitState({
        status: 'error',
        message: 'Please enter a valid email address so we can send your invite.',
      });
      return;
    }

    setSubmitState({ status: 'submitting' });
    setCopied(false);

    try {
      const response = await fetch('/api/waitlist', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: trimmedEmail,
          platform,
          role: role.trim() || undefined,
          referredBy: referredBy || undefined,
          companyWebsite,
          formStartedAt,
        }),
      });

      const payload = (await response.json()) as {
        status?: string;
        referralCode?: string;
        platform?: WaitlistPlatform;
        waitlistPosition?: number;
        error?: { message?: string };
      };

      if (!response.ok) {
        setSubmitState({
          status: 'error',
          message:
            payload.error?.message ?? 'Could not complete waitlist signup. Please try again.',
        });
        return;
      }

      setSubmitState({
        status: 'confirmed',
        alreadyJoined: payload.status === 'already_joined',
        referralCode: payload.referralCode ?? 'FL-EARLY1',
        platform: payload.platform ?? platform,
        waitlistPosition: payload.waitlistPosition,
      });
    } catch {
      setSubmitState({
        status: 'error',
        message: 'Network connection interrupted. Please try submitting again.',
      });
    }
  }

  if (submitState.status === 'confirmed') {
    const shareBase =
      typeof window !== 'undefined' ? window.location.origin : siteUrl.replace(/\/+$/, '');
    const shareUrl = `${shareBase}/?ref=${submitState.referralCode}`;

    return (
      <div
        data-testid={`waitlist-confirmed-${variant}`}
        role="status"
        aria-live="polite"
        className="paper-card animate-fade-up min-w-0 overflow-hidden rounded-2xl border-[var(--moss-700)]/40 bg-[var(--moss-100)]/60 p-5 sm:p-6"
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <span className="inline-flex items-center gap-1.5 rounded-full bg-[var(--moss-700)] px-3 py-1 text-xs font-semibold text-[var(--moss-ink)]">
            {submitState.alreadyJoined ? 'Already on list' : 'Spot reserved'}
          </span>
          <span className="font-mono-num shrink-0 whitespace-nowrap rounded-lg border border-[var(--border-hairline)] bg-[var(--bg-surface)] px-2.5 py-1 text-xs font-semibold text-[var(--moss-container-ink)]">
            {submitState.referralCode}
          </span>
        </div>

        <h3 className="font-display mt-3 text-xl font-medium leading-snug text-[var(--ink-primary)] sm:text-2xl">
          {submitState.alreadyJoined
            ? 'You are already reserved for early access.'
            : 'You are on the Focus Log waitlist.'}
        </h3>
        <p className="mt-1 text-sm text-[var(--ink-secondary)]">
          Platform preference:{' '}
          <strong className="font-semibold uppercase text-[var(--ink-primary)]">
            {submitState.platform}
          </strong>
          {submitState.waitlistPosition ? ` · Cohort member #${submitState.waitlistPosition}` : ''}
        </p>

        <div className="mt-4 rounded-xl border border-[var(--border-hairline)] bg-[var(--bg-surface)] p-3.5">
          <p className="text-xs font-medium uppercase tracking-wider text-[var(--ink-secondary)]">
            Share with a teammate to unlock priority beta access
          </p>
          <div className="mt-2 flex flex-col gap-2 sm:flex-row">
            <input
              id={`${emailId}-referral-url`}
              name="referralUrl"
              type="text"
              readOnly
              aria-label="Your personal referral invite link"
              value={shareUrl}
              className="font-mono-num min-w-0 flex-1 rounded-lg border border-[var(--border-hairline)] bg-[var(--bg-paper)] px-3 py-2 text-xs text-[var(--ink-primary)]"
            />
            <button
              type="button"
              onClick={async () => {
                try {
                  await navigator.clipboard.writeText(shareUrl);
                  setCopied(true);
                } catch {
                  setCopied(true);
                }
              }}
              className="btn-moss shrink-0 rounded-lg px-4 py-2 text-xs font-semibold"
            >
              {copied ? 'Copied!' : 'Copy Invite Link'}
            </button>
          </div>
        </div>

        {submitState.alreadyJoined && (
          <div className="mt-3 flex justify-end">
            <button
              type="button"
              onClick={() => {
                setEmail('');
                setCopied(false);
                setSubmitState({ status: 'idle' });
              }}
              className="text-xs font-semibold text-[var(--moss-container-ink)] underline underline-offset-4"
            >
              Use a different email
            </button>
          </div>
        )}
      </div>
    );
  }

  const hasError = submitState.status === 'error';

  return (
    <form
      onSubmit={handleSubmit}
      noValidate
      data-testid={`waitlist-form-${variant}`}
      className="paper-card rounded-2xl p-5 sm:p-6"
    >
      {/* Off-screen honeypot field for bot filtering */}
      <div className="sr-only" aria-hidden="true">
        <label htmlFor={`${emailId}-company`}>Company website</label>
        <input
          id={`${emailId}-company`}
          type="text"
          name="companyWebsite"
          tabIndex={-1}
          autoComplete="off"
          value={companyWebsite}
          onChange={(e) => setCompanyWebsite(e.target.value)}
        />
      </div>

      <div className="flex flex-col gap-3.5">
        <div className="flex flex-col gap-2.5 sm:flex-row">
          <div className="flex-1">
            <label htmlFor={emailId} className="sr-only">
              Work or personal email
            </label>
            <input
              id={emailId}
              name="email"
              type="email"
              required
              autoComplete="email"
              placeholder="you@domain.com"
              aria-invalid={hasError}
              aria-describedby={hasError ? errorId : undefined}
              value={email}
              onChange={(e) => {
                setEmail(e.target.value);
                if (hasError) {
                  setSubmitState({ status: 'idle' });
                }
              }}
              className="min-h-[46px] w-full rounded-xl border border-[var(--border-strong)] bg-[var(--bg-paper)] px-4 py-3 text-sm text-[var(--ink-primary)] placeholder:text-[var(--ink-muted)] focus:border-[var(--moss-700)] focus:bg-[var(--bg-surface)]"
            />
          </div>

          <button
            type="submit"
            disabled={submitState.status === 'submitting'}
            className="btn-moss inline-flex min-h-[46px] shrink-0 items-center justify-center rounded-xl px-6 py-3 text-sm font-semibold shadow-sm disabled:cursor-not-allowed disabled:opacity-65"
          >
            {submitState.status === 'submitting' ? 'Reserving spot...' : 'Join Waitlist'}
          </button>
        </div>

        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div
            role="radiogroup"
            aria-label="Preferred mobile platform"
            className="flex flex-wrap items-center gap-1.5"
          >
            <span className="mr-1 text-xs font-medium text-[var(--ink-secondary)]">Platform:</span>
            {PLATFORM_OPTIONS.map((option) => {
              const selected = platform === option.value;
              return (
                <button
                  key={option.value}
                  type="button"
                  role="radio"
                  aria-checked={selected}
                  onClick={() => setPlatform(option.value)}
                  className={`min-h-[34px] rounded-lg px-3 py-1.5 text-xs font-semibold transition-colors ${
                    selected
                      ? 'bg-[var(--ink-primary)] text-[var(--bg-surface)]'
                      : 'border border-[var(--border-hairline)] bg-[var(--bg-paper)] text-[var(--ink-secondary)] hover:bg-[var(--bg-sand)]'
                  }`}
                >
                  {option.label}
                </button>
              );
            })}
          </div>

          <div className="flex-1 sm:max-w-[230px]">
            <label htmlFor={roleId} className="sr-only">
              Optional role or workflow
            </label>
            <input
              id={roleId}
              name="role"
              type="text"
              maxLength={80}
              placeholder="Role (optional)"
              value={role}
              onChange={(e) => setRole(e.target.value)}
              className="min-h-[34px] w-full rounded-lg border border-[var(--border-hairline)] bg-[var(--bg-paper)] px-3 py-1.5 text-xs text-[var(--ink-primary)] placeholder:text-[var(--ink-muted)] focus:border-[var(--moss-700)] focus:bg-[var(--bg-surface)]"
            />
          </div>
        </div>

        {hasError && (
          <p id={errorId} role="alert" className="text-xs font-semibold text-[var(--rust-700)]">
            {submitState.message}
          </p>
        )}

        <p className="text-xs text-[var(--ink-muted)]">
          No spam. Private beta invites roll out weekly for iOS &amp; Android.
          {initialCount > 0 ? ` ${initialCount}+ builders already queued.` : ''}
        </p>
      </div>
    </form>
  );
}
