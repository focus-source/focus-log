# Focus Log — Warm Botanical Sanctuary Design System (`DESIGN.md`)

## 1. Brand Essence & Visual Philosophy
Focus Log is an AI-assisted deep-work and cognitive-recovery companion for iOS, Android, and Web. Its interface must feel like a calm, tactile studio desk — grounded in natural earth pigments, warm unbleached paper, forest moss, and terracotta clay — never clinical, neon, or gamified.

### Core Principles
- **Calm, Low-Arousal Precision:** Soft organic surfaces paired with crisp editorial typography (`Newsreader`) and tabular monospace timers (`JetBrains Mono`) so the user's directed attention stays on their work, not the chrome.
- **Accessible by Default (WCAG AA/AAA):** Every foreground/background pair exceeds 4.5:1 (most exceed 7:1 AAA). State is always communicated with **color + icon + label**, never color alone.
- **Tactile & Respectful Motion:** Spring-eased micro-interactions, slow 4-second breathing focus rings, and live voice waveforms that gracefully collapse to instant/opacity transitions when `prefers-reduced-motion` or `disableAnimations` is active.
- **Privacy-First Clarity:** Clear visual differentiation between on-device storage and encrypted cloud assistance.

---

## 2. Accessible Earth Color System

### Light Mode — "Warm Parchment"
- **Canvas / Background (`--bg-paper`):** `#F8F5EE` (Unbleached Linen)
- **Elevated Surface (`--bg-surface`):** `#FFFDFA` (Warm Cream)
- **Recessed Surface (`--bg-sand`):** `#EFE9DD` (Soft Sand)
- **Hairline Border (`--border-hairline`):** `#DBD2C3` (Warm Clay)
- **Primary Ink (`--ink-primary`):** `#1C1915` (Espresso Charcoal — 15.8:1 on Canvas)
- **Secondary Ink (`--ink-secondary`):** `#4E473E` (Umber Stone — 8.3:1 on Canvas)
- **Muted Ink (`--ink-muted`):** `#635B50` (Weathered Bark — 6.1:1 on Canvas)
- **Primary Action (`--moss-700`):** `#1F4A3F` (Deep Forest Moss — 9.8:1 w/ `#FFFDFA`)
- **Primary Hover (`--moss-800`):** `#17382F` (Deep Pine)
- **Primary Container (`--moss-100`):** `#E2EFEA` (Pale Sage — 10.4:1 w/ `#17382F`)
- **Accent / Interruption / Shield (`--terracotta-700`):** `#9B4620` (Terracotta Ochre — 6.2:1 w/ `#FFFDFA`)
- **Accent Hover (`--terracotta-800`):** `#7E3717` (Kiln Clay)
- **Accent Container (`--terracotta-100`):** `#F8E8DF` (Blush Clay — 7.4:1 w/ `#783416`)
- **Restorative / Break (`--olive-700`):** `#3B5934` (Meadow Olive — 7.8:1 w/ `#FFFDFA`)
- **Restorative Container (`--olive-100`):** `#E6EFE2` (Soft Lichen — 8.4:1 w/ `#294024`)
- **Destructive / Error (`--rust-700`):** `#9B2C2C` (Muted Rust — 7.4:1 w/ `#FFFDFA`)

### Dark Mode — "Warm Loam"
- **Canvas / Background (`--bg-paper`):** `#151311` (Deep Loam)
- **Elevated Surface (`--bg-surface`):** `#1F1C18` (Charred Cedar)
- **Recessed Surface (`--bg-sand`):** `#2A2520` (Slate Peat)
- **Hairline Border (`--border-hairline`):** `#3D362F` (Smoked Umber)
- **Primary Ink (`--ink-primary`):** `#F3EDE2` (Warm Alabaster — 15.8:1 on Canvas)
- **Secondary Ink (`--ink-secondary`):** `#C4BBB0` (Sandstone — 9.8:1 on Canvas)
- **Muted Ink (`--ink-muted`):** `#9C9286` (Dry Clay — 6.0:1 on Canvas)
- **Primary Action (`--moss-700`):** `#74B8A1` (Luminous Sage — 8.5:1 w/ `#0F241E`)
- **Primary Container (`--moss-100`):** `#1C332C` (Pine Shadow — 9.2:1 w/ `#C9E8DC`)
- **Accent / Interruption / Shield (`--terracotta-700`):** `#E69166` (Warm Apricot — 7.5:1 w/ `#261107`)
- **Accent Container (`--terracotta-100`):** `#3A2218` (Burnt Sienna — 8.7:1 w/ `#FAD6C3`)
- **Restorative / Break (`--olive-700`):** `#8FBC83` (Lichen Green — 8.9:1 w/ `#142111`)
- **Restorative Container (`--olive-100`):** `#20301D` (Deep Moss — 8.6:1 w/ `#D4E8CE`)
- **Destructive / Error (`--rust-700`):** `#E57373` (Soft Terracotta Red — 7.1:1 w/ `#290B0B`)

---

## 3. Typography Scale
- **Display Serif (`Newsreader`):** Hero headings (48–60px, `-0.025em`), Section titles (28–36px), Session Objectives (22–26px, weight 500).
- **UI Sans (`Plus Jakarta Sans`):** Body copy (15–16px, line-height 1.6), Card titles (16–18px, weight 600), Pills & Controls (13–14px, weight 600).
- **Tabular Monospace (`JetBrains Mono`):** Countdown clocks (44–56px, `tabular-nums`), Latency badges (`184 ms`), Duration steppers (`45m / 10m`).

---

## 4. Layout, Geometry & Components
- **Border Radius:** Cards `20px–24px`, Interactive Wells `16px`, Buttons `14px`, Pills/Badges `9999px`.
- **Elevation:** Prefer `1px` hairline warm clay borders + soft ambient umber shadow (`0 12px 32px -12px rgba(28,25,21,0.08)`) rather than heavy drop shadows.
- **Touch Targets:** Minimum `48×48dp` on mobile, `44×44px` on web.
- **Signature Components:**
  1. **Breathing Focus Ring:** Radial SVG/Canvas progress ring with soft 4s breathing moss halo and centered tabular clock.
  2. **Terracotta Interruption Bar:** High-contrast `<300 ms` voice capture trigger with pulsing live audio waveform.
  3. **Re-Entry Brief Card:** Framed parchment/sage card summarizing context + next micro-step after an interruption.
  4. **Restorative Break Checklist:** Meadow-olive tinted non-screen reset cards with gentle anti-scroll nudge.
