import { StrictMode } from 'react';
import { hydrateRoot } from 'react-dom/client';
import { AppRoot } from './components/LandingPage.js';
import type { InitialAppState } from './lib/app-state.js';

function readInitialState(): InitialAppState {
  const el = document.getElementById('__FOCUSLOG_STATE__');
  if (el?.textContent) {
    try {
      return JSON.parse(el.textContent) as InitialAppState;
    } catch {
      // Fallback below
    }
  }
  return {
    route: '/',
    siteUrl: window.location.origin,
    waitlistEnabled: true,
    flagReason: 'CLIENT_FALLBACK',
    waitlistCount: 0,
  };
}

const rootEl = document.getElementById('root');
if (rootEl) {
  hydrateRoot(
    rootEl,
    <StrictMode>
      <AppRoot initialState={readInitialState()} />
    </StrictMode>,
  );
}
