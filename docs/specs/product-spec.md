# Focus Log — Product Specification (v1.4)

**Focus Log** is an AI-assisted mobile focus companion—backed by a server-side analytics, reporting, and coaching layer—that helps users create structured focus windows, adapt session and break lengths to task load and personal energy, block selected distracting apps during focus blocks or scheduled intervals, and log interruptions via one-tap voice notes to reduce "attention residue" and uncover distraction patterns.

---

## 1. Market Trends & Psychology Foundation

### App Trends

Modern focus tools are shifting away from rigid, one-size-fits-all timers toward lower-friction, context-aware workflows:

* **Real blocking over passive timers:** Users increasingly expect apps to block distracting apps, short-form feeds, or specific hours rather than relying solely on willpower
* **Low-friction context switching & task sizing:** Modern planners and trackers highlight context switching and size priorities upfront without heavy manual stopwatches
* **Gentle, neurodivergent-friendly UX:** Calm interfaces, non-punitive endings, and clear next-step cues reduce friction around starting and resuming work
* **Adaptive audio & micro-resets:** Focus blocks pair naturally with ambient soundscapes or brief breathing and physical resets
* **Voice-note interruption edge:** Typing a distraction note breaks flow further; a fast voice note lets users capture what interrupted them and record a next step in seconds without holding open loops in memory

### Psychology Insights Guiding the Product

* **Attention Restoration & "Hard" vs. "Soft" Fascination:** Effortful directed attention fatigues inhibitory control. Research on Attention Restoration Theory shows modest/mixed effects across tasks—strongest for executive/working memory and real-world restorative settings (like stepping outside or looking away from screens)—whereas scrolling social media or news acts as "hard fascination" that drains attention rather than restoring it
* **Break Length & Depletion:** More mentally depleting tasks benefit from longer recovery breaks rather than tiny micro-breaks alone, and non-screen resets help curb attention slide
* **Rhythms & Energy Variability:** Alertness fluctuates across the day (including common dips such as post-lunch) and across stress levels. Treating focus block lengths as adjustable experiments beats rigid rules like assuming everyone has a fixed 90-minute ultradian cycle
* **Interruption Cost & Open Loops:** Interruptions cost both time during the disruption and re-orientation time ("attention residue" / context-switch cost), while uncaptured follow-ups pull on working memory. Rapid voice capture externalizes the interruption so the user can resume cleanly or pivot intentionally

---

## 2. Product Vision & Target Personas

**Core Value Proposition:** A low-friction mobile focus companion and server-backed coaching engine that adapts session and break lengths to task cognitive load and personal energy, shields selected distracting apps, and captures interruptions via one-tap voice notes to reduce attention residue and reveal distraction patterns.

**Target Personas:**

* **Knowledge Workers (Hybrid/Office):** Frequently disrupted by walk-ups, ad-hoc calls, and messaging/email; benefit from rapid voice logging, clear re-entry cues, and multi-day distraction trend analysis
* **Students & Researchers:** Need help sizing deep study blocks, taking genuinely restorative breaks instead of scrolling, and reviewing study consistency across weeks
* **Neurodivergent / Easily Distracted Makers:** Benefit from low-clutter timers, non-punitive endings, instant voice capture for sudden thoughts or context shifts, and reversible cadence adjustments

---

## 3. Core Functional Requirements (MVP — Client & Server)

### F1: AI-Assisted Focus Window Setup & App Blocklist Selection

* **Natural Input to Structured Window:** Users type or speak a rough task (e.g., *"Write onboarding docs and review PRs"*), and AI proposes a concrete **Session Objective**, **Cognitive Load** tag (`Deep / Creative`, `Analytical`, or `Routine / Admin`), and **Focus / Break Split** with one-tap overrides
* **Baseline & Adaptive Sizing:** Initial recommendations align with load and energy, and both client heuristics and server-side rhythm models refine defaults over time using historical completion rates, interruption frequency, and post-session drain ratings
* **App Blocklist & Interval Configuration:**
* Users curate a reusable **Blocklist** (e.g., Instagram, Facebook, TikTok, X, YouTube) or per-window selection
* Users can enable blocking **for the active focus window**, **for a specific time interval** (e.g., `9:00 AM – 11:30 AM` or `Next 90 minutes`), or **auto-lift during restorative breaks**


* **Optional Calendar / Task Context (Consent-Gated):** When connected, AI checks upcoming schedule commitments and warns if a suggested window overlaps with a hard stop

### F2: Active Focus Session & OS App Shielding

* **Minimalist Session Screen:** Displays the session objective, countdown ring, active blocked-app badge (with tap-to-manage), optional ambient soundscape toggle, **`I Got Interrupted`** (primary), and **`End / Complete`**
* **Platform Blocking Behavior:**
* **iOS:** Uses Screen Time APIs (`FamilyControls`, `DeviceActivity`, `ManagedSettings`) so users pick apps via Apple's picker and shields apply during sessions/intervals, accounting for OS schedule minimums (15-minute `DeviceActivitySchedule` windows, lifting shields early if a shorter session ends) and monitor-slot limits
* **Android:** Uses `UsageStatsManager` for usage analytics and an `AccessibilityService` (with clear disclosure and Play Store policy compliance) to detect/redirect when blocked apps open during active windows or intervals


* **AI Shielding Suggestions & Graceful Exit:** Suggests enabling app shields or Do Not Disturb during high-distraction hours without silently locking the user out; users can end the session/block or tap **`I Got Interrupted`** if pulled away
* **OS & Lock-Screen Integration:** Supports iOS Live Activities / Android persistent notifications with countdown visibility and a direct action to log an interruption

### F3: AI Voice Interruption Log & Re-Entry Engine

* **Instant Capture:** Tapping **`I Got Interrupted`** immediately pauses the focus timer, begins audio capture in **<300 ms** (with tap-to-stop or auto-stop on silence), and starts an **Interruption Duration Timer** in the background
* **AI Extraction Pipeline:**
* Transcribes speech to text (on-device where supported, cloud fallback per privacy settings)
* Classifies the interruption into `Call / Meeting`, `Message / Email`, `Person / Walk-up`, or `Internal Urge / Thought`
* Summarizes the interruption and extracts actionable **Follow-Up Items** (e.g., *"Reply to Priya with Q3 figures"*) into an Open Loops queue


* **Post-Log Decision & AI Re-Entry Brief:**
* **`Resume Focus`:** Displays a concise **Re-Entry Brief** combining pre-interruption context, remaining time, and the voice note/next step before restarting the timer and re-applying any pause-released app shield
* **`End Session Early / Convert to Break`:** Closes the window cleanly and lifts session-scoped app blocks without punitive messaging



### F4: AI Restorative Break Coach

* **Context-Aware Break Prompts:** Recommends non-screen resets (e.g., hydration, eye rest, stretching, walking outside, or breathing) scaled to block duration, perceived drain, and interruption count
* **Break Shielding Rule:** By default, lifts focus-block shields during restorative breaks while reminding users to step away from feeds so directed attention can genuinely recover (with an optional setting to keep selected feed apps blocked even on breaks)

### F5: Detailed Reporting & Server-Side AI Effectiveness Coaching

* **Daily, Weekly & Monthly Reports:**
* **Planned vs. Completed Focus Time:** Compares scheduled window duration, actual focused minutes, early-exit rates, and net deep-work time after subtracting interruption durations
* **Cognitive Load & Energy Breakdown:** Tracks completion rate, average block length, and post-session drain ratings across `Deep / Creative`, `Analytical`, and `Routine / Admin` by energy level
* **Interruption & Recovery Diagnostics:** Provides category breakdowns, hour-of-day/day-of-week heatmaps, session resume rates, average interruption duration, and open-loop/follow-up tracking
* **Shield & Break Effectiveness:** Compares focus stability in shielded vs. unshielded windows and tracks restorative break completion vs. drain trends
* **Export & Digest:** Supports weekly digest views/summaries and structured data exports (e.g., CSV/JSON/PDF)


* **Server-Side AI Effectiveness Suggestions:**
* Scheduled and event-driven backend jobs analyze multi-session history to surface specific, reversible improvements—such as adjusting block/break lengths for afternoon fatigue, scheduling high-load blocks during higher-completion windows, adding targeted blocklist intervals during high-interruption hours, or batching open-loop follow-ups
* Every suggestion cites observed user data (such as completion rate, sample count, or interruption frequency) and offers one-tap **Apply** or **Dismiss**



---

## 4. End-to-End User Flow (Client + Server Sync & Coaching)

```text
[App Open / Home]
       │
       ├──► (Optional) [Set Timed App Block Interval]
       │       └─ Choose apps (e.g., IG, FB) + start/end time or duration -> Active Interval Shield
       │
       ▼
[1. Create Focus Window (Text or Voice)]
   ├─ AI proposes Session Objective, Cognitive Load & Focus/Break Split (informed by server rhythm model)
   ├─ User confirms/toggles App Blocklist for window & checks calendar conflicts
   └─ Tap [Start Window] -> Shield active (if enabled), DND suggested, Live Activity shown
       │
       ▼
[2. Active Focus Mode] (Selected distracting apps shielded)
       │
       ├──── (No Interruption) ────────────────────────────────────────────────────┐
       │                                                                           │
       ▼ (Interruption Occurs)                                                     │
[3. Tap "I Got Interrupted" (App or Lock Screen)]                                  │
   ├─ Focus Timer Pauses; Interruption Timer Starts                                │
   ├─ User speaks voice note -> AI transcribes, tags & extracts to-dos            │
   └─ Decision Gate:                                                               │
       ├─ [Resume Session] ──► AI Re-Entry Brief ──► [2. Active Focus]            │
       └─ [End Session Early] ──► Lift session shield ──► [5. Wrap-Up & Sync]     │
                                                                                   │
       ┌───────────────────────────────────────────────────────────────────────────┘
       ▼ (Focus Timer Completes)
[4. AI Restorative Break Mode]
   ├─ Lift session app shield (unless "keep blocked on break" is toggled)
   ├─ AI tailors non-screen reset prompts to drain & session length
   └─ Break ends ──► Start next AI-adjusted cycle or finish window
       │
       ▼
[5. Session Wrap-Up, Batch Sync & Server AI Insights]
   ├─ Lift any remaining session-only app shield
   ├─ 1-tap drain rating + quick check of AI-extracted follow-ups
   ├─ Queue & sync records to server -> Server updates rollups, rhythm model & coaching suggestions
   └─ User views Daily/Weekly/Monthly reports & applies/dismisses AI effectiveness suggestions

```

---

## 5. Data Model, Architecture, AI SDK & Observability, Guardrails & Success Metrics

### Core Data Entities

| Entity | Key Fields | Purpose |
| --- | --- | --- |
| **`FocusWindow`** | `id`, `user_id`, `task_title`, `reentry_anchor`, `cognitive_load` (`deep_creative`, `analytical`, `routine_admin`), `energy_level` (`low`, `medium`, `high`), `suggested_focus_sec`, `suggested_break_sec`, `actual_focus_sec`, `blocklist_enabled` (bool), `selected_app_rule_ids` (array), `status` (`in_progress`, `completed`, `ended_early`), `drain_rating` (`low`, `medium`, `high`), `started_at`, `ended_at`, `ai_suggested_objective`, `ai_suggested_focus_sec`, `ai_suggested_break_sec`, `conflict_warning_shown`, `synced_at` | Captures focus blocks, app-shield choices, drain ratings, AI suggestions vs. user edits, and sync state |
| **`AppBlockRule`** | `id`, `user_id`, `label`, `platform` (`ios`, `android`, `all`), `platform_app_tokens` (opaque iOS tokens / Android package names), `mode` (`focus_window`, `scheduled_interval`), `starts_at`, `ends_at`, `keep_active_on_break` (bool), `shield_attempts_count`, `active` (bool) | Manages user-selected apps and time intervals for shielding and measuring attempted opens |
| **`InterruptionLog`** | `id`, `window_id`, `audio_uri`, `transcript`, `category`, `duration_sec`, `resumed_session` (bool), `created_at`, `ai_category` (`call_meeting`, `message_email`, `person_walkup`, `internal_urge`, `other`), `ai_summary`, `ai_extracted_todos` (array), `ai_reentry_brief`, `synced_at` | Links voice-logged interruptions to session timing, raw AI follow-up output, and re-entry context |
| **`OpenLoop`** | `id`, `user_id`, `interruption_log_id`, `focus_window_id`, `title`, `due_hint`, `status` (`open`, `resolved`, `scheduled`, `dismissed`), `scheduled_window_id`, `created_at`, `updated_at` | Tracks individual AI-extracted follow-up items so each open loop can be resolved, dismissed, or scheduled independently |
| **`BreakSession`** | `id`, `window_id`, `suggested_sec`, `actual_sec`, `prompt_selected`, `completed` (bool), `synced_at` | Tracks restorative break adoption and completion |
| **`UserRhythmProfile`** | `peak_focus_windows`, `high_interruption_hours`, `preferred_block_by_load`, `default_blocklist_id`, `privacy_mode` (`on_device_only`, `on_device_preferred`, `cloud_assisted`), `audio_retention_days` (default `7`) | Stores learned cadence patterns, default app blocklist preferences, and privacy/retention boundaries |
| **`CoachingSuggestion`** | `id`, `user_id`, `period_start`, `period_end`, `suggestion_type` (`window_sizing`, `peak_scheduling`, `app_block_interval`, `break_restoration`, `open_loop_batching`), `title`, `description`, `rationale_metrics` (JSON), `recommended_action` (JSON), `status` (`proposed`, `applied`, `dismissed`), `created_at` | Stores server-generated, data-grounded effectiveness recommendations and user decisions |

### Mobile & Server Architecture Summary

* **Client Stack & Offline-First Core:** **Flutter (Dart)** mobile app with **Drift** (offline SQLite), **Pigeon** native Swift/Kotlin bridges for iOS Screen Time (`FamilyControls`, `DeviceActivity`, `ManagedSettings`) and Live Activities plus Android foreground timer/usage/blocking APIs, and an OpenAPI-generated Dart API client (`contracts/openapi.json`), backed by offline queueing and a **<300 ms** voice capture trigger. MVP Phase 4 includes Calendar conflict warnings (`QA-06`) and ambient focus soundscapes (`F2`).
* **Server Sync, Storage & Auth:** **Cloudflare Workers** (`cf` CLI + `cloudflare.config.ts`, Hono + `@hono/zod-openapi`) with idempotent batch sync (`POST /v1/sync/batch`), **Cloudflare D1** (SQLite) operational storage with pre-aggregated daily/hourly rollups for reporting/exports, **Cloudflare R2** for short-lived voice audio, and **Direct Apple/Google JWKS Auth** (`users`, `auth_identities`, `refresh_tokens`).
* **Async AI & Reporting Workers:** Background jobs handle cloud transcription/NLP enrichment (when permitted by `privacy_mode`), nightly cadence feature extraction, report generation, and `CoachingSuggestion` creation

### AI SDK & Observability

* **AI Gateway & Structured Outputs:** Route structured JSON generation for F1, F3, F4, and F5 through **Cloudflare AI Gateway + Gemini** (paired with **Cloudflare Workers AI Whisper** / Gemini audio for cloud STT fallback when permitted by `privacy_mode`), using strict JSON schemas, runtime Zod validation enforcing bounds and enums, deterministic client fallbacks, and explicit handling of refusals or token-limit truncations before persisting AI outputs
* **Observability & Evaluation:** Enable **Cloudflare Workers Logs & Traces** plus **AI Gateway** logs for latency, errors, token usage, and cost, then layer in LLM tracing/eval tools (such as **Langfuse** or **Helicone**) to track prompt versions, schema/semantic failures, and anonymized/consented edge cases
* **Privacy in Telemetry:** Respect `privacy_mode` (`on_device_only`, `on_device_preferred`, `cloud_assisted`) by stripping or omitting raw voice transcripts and sensitive personal task details when stricter privacy or on-device processing is enabled, tracking aggregate counts, latency, and status codes instead

### Guardrails, Privacy & 30-Day MVP Targets

* **AI & Blocking Guardrails:** Keep user agency central with explicit opt-in, clear OS permission disclosures, one-tap overrides, non-punitive session endings, and data-grounded coaching explanations
* **Privacy & Retention:** Support on-device transcription/AI options, keep iOS `FamilyActivitySelection` tokens local/opaque, enforce raw audio auto-deletion after transcription (configurable, default 7 days), and support account/data export and deletion
* **30-Day MVP Benchmarks:** **≥65%** activation (completing at least one focus window within 24 hours), **≥40%** voice-note adoption on interrupted sessions, and **≥50%** session resume rate after voice-logged interruptions

---
