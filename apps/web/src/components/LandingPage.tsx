import type { InitialAppState } from '../lib/app-state.js';
import { ComparisonMatrix } from './ComparisonMatrix.js';
import { FeatureShowcase } from './FeatureShowcase.js';
import { Footer } from './Footer.js';
import { HeroSection } from './HeroSection.js';
import { LegalPage } from './LegalPage.js';
import { Navbar } from './Navbar.js';
import { PsychologyPrivacyStrip } from './PsychologyPrivacyStrip.js';

interface AppRootProps {
  initialState: InitialAppState;
}

export function AppRoot({ initialState }: AppRootProps) {
  if (initialState.route === '/privacy') {
    return (
      <LegalPage
        kind="privacy"
        waitlistEnabled={initialState.waitlistEnabled}
        siteUrl={initialState.siteUrl}
      />
    );
  }

  if (initialState.route === '/terms') {
    return (
      <LegalPage
        kind="terms"
        waitlistEnabled={initialState.waitlistEnabled}
        siteUrl={initialState.siteUrl}
      />
    );
  }

  return (
    <div className="min-h-screen bg-[var(--bg-paper)] text-[var(--ink-primary)]">
      <Navbar waitlistEnabled={initialState.waitlistEnabled} />

      <main id="main-content">
        <HeroSection
          waitlistEnabled={initialState.waitlistEnabled}
          siteUrl={initialState.siteUrl}
          waitlistCount={initialState.waitlistCount}
        />
        <FeatureShowcase />
        <ComparisonMatrix />
        <PsychologyPrivacyStrip />
      </main>

      <Footer
        waitlistEnabled={initialState.waitlistEnabled}
        siteUrl={initialState.siteUrl}
        waitlistCount={initialState.waitlistCount}
        showBottomCta
      />
    </div>
  );
}
