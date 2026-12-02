# Focus Log — Product Specification (v1.2)

**Focus Log** is an AI-assisted mobile focus companion that helps users create structured focus windows, adapt session and break lengths to task load and personal energy, block selected distracting apps during focus blocks or scheduled intervals, and log interruptions via one-tap voice notes to reduce "attention residue" and uncover distraction patterns.

---

## 1. Market Trends & Psychology Foundation

### App Trends

* **Real blocking over passive timers:** Users increasingly expect apps to actually block distracting apps, short-form feeds, or specific hours rather than relying purely on willpower.
* **Low-friction context switching & task sizing:** Modern focus and planning tools highlight context switching and size priorities upfront without heavy manual stopwatches.
* **Gentle, neurodivergent-friendly UX:** Low-clutter timers, non-punitive endings, and clear next-step cues reduce friction around starting and resuming work.
* **Adaptive audio & micro-resets:** Focus blocks pair naturally with ambient soundscapes or brief breathing and physical resets.
* **Voice-note interruption edge:** Typing a distraction note breaks flow further; a fast voice note lets users capture what interrupted them and record a next step in seconds without holding open loops in memory.

### Psychology Insights Guiding the Product

* **Attention Restoration & "Hard" vs. "Soft" Fascination:** Effortful directed attention fatigues inhibitory control. Research on Attention Restoration Theory shows mixed/modest effects across tasks—strongest for executive/working memory and real-world restorative settings (like stepping outside or looking away from screens)—while scrolling social media or news acts as "hard fascination" that drains attention rather than restoring it.
* **Break Length & Depletion:** More mentally depleting tasks benefit from longer recovery breaks rather than tiny micro-breaks alone, and non-screen resets help curb attention slide.
* **Rhythms & Energy Variability:** Alertness fluctuates across the day (including common dips such as post-lunch) and across stress levels. Treating focus block lengths as adjustable experiments beats rigid rules like assuming everyone has a fixed 90-minute ultradian cycle.
* **Interruption Cost & Open Loops:** Interruptions cost both time during the disruption and re-orientation time ("attention residue" / context-switch cost), while uncaptured follow-ups pull on working memory. Rapid voice capture externalizes the interruption so the user can resume cleanly or pivot intentionally.

---

## 2. Core Functional Requirements (MVP — AI-Assisted + App Blocking)

### F1: AI-Assisted Focus Window Setup & App Blocklist Selection

* **Natural Input to Structured Window:** Users type or speak a rough task (e.g., *"Write onboarding docs and review PRs"*), and AI proposes a concrete **Session Objective**, **Cognitive Load** tag (`Deep / Creative`, `Analytical`, or `Routine / Admin`), and **Focus / Break Split** with one-tap overrides.
* **Baseline & Adaptive Sizing:** Initial recommendations align with load and energy, and AI refines defaults over time using historical completion rates, interruption frequency, and post-session drain ratings.
* **App Blocklist & Interval Configuration:**
* Users curate a reusable **Blocklist** (e.g., Instagram, Facebook, TikTok, X, YouTube) or per-window selection.
* Users can enable blocking **for the active focus window**, **for a specific time interval** (e.g., `9:00 AM – 11:30 AM` or `Next 90 minutes`), or **auto-lift during restorative breaks**.


* **Optional Calendar / Task Context (Consent-Gated):** When connected, AI checks upcoming schedule commitments and warns if a suggested window overlaps with a hard stop.

### F2: Active Focus Session & OS App Shielding

* **Minimalist Session Screen:** Displays the session objective, countdown ring, active blocked-app badge (with tap-to-manage), optional ambient soundscape toggle, **`I Got Interrupted`**, and **`End / Complete`**.
* **Platform Blocking Behavior:**
* **iOS:** Uses Screen Time APIs (`FamilyControls`, `DeviceActivity`, `ManagedSettings`) so users pick apps via Apple's picker and shields apply during sessions/intervals, accounting for OS schedule minimums (15-minute `DeviceActivitySchedule` windows, lifting shields early if a shorter session ends) and monitor-slot limits.
* **Android:** Uses `UsageStatsManager` for usage analytics and an `AccessibilityService` (with clear disclosure and Play Store policy compliance) to detect/redirect when blocked apps open during active windows or intervals.


* **AI Shielding Suggestions & Graceful Exit:** AI suggests enabling app shields or Do Not Disturb during high-distraction hours without silently locking the user out; users can end the session/block or tap **`I Got Interrupted`** if pulled away.
* **OS & Lock-Screen Integration:** Supports iOS Live Activities / Android persistent notifications with countdown visibility and a direct action to log an interruption.

### F3: AI Voice Interruption Log & Re-Entry Engine

* **Instant Capture:** Tapping **`I Got Interrupted`** immediately pauses the focus timer, begins audio capture in **<300 ms** (with tap-to-stop or auto-stop on silence), and starts an **Interruption Duration Timer** in the background.
* **AI Extraction Pipeline:**
* Transcribes speech to text (on-device where supported, cloud fallback per privacy settings).
* Classifies the interruption into `Call / Meeting`, `Message / Email`, `Person / Walk-up`, or `Internal Urge / Thought`.
* Summarizes the interruption and extracts actionable **Follow-Up Items** (e.g., *"Reply to Priya with Q3 figures"*) into an Open Loops queue.


* **Post-Log Decision & AI Re-Entry Brief:**
* **`Resume Focus`:** Displays a concise **Re-Entry Brief** combining pre-interruption context, remaining time, and the voice note/next step before restarting the timer and re-applying any pause-released app shield.
* **`End Session Early / Convert to Break`:** Closes the window cleanly and lifts session-scoped app blocks without punitive messaging.



### F4: AI Restorative Break Coach

* **Context-Aware Break Prompts:** Recommends non-screen resets (e.g., hydration, eye rest, stretching, walking outside, or breathing) scaled to block duration, perceived drain, and interruption count.
* **Break Shielding Rule:** By default, lifts focus-block shields during restorative breaks while reminding users to step away from feeds so directed attention can genuinely recover (with an optional setting to keep selected feed apps blocked even on breaks).

### F5: AI Distraction & Cadence Insights

* **Core Metrics & Grounded Briefs:** Tracks planned vs. completed focus minutes, interruption breakdown by category, blocked-app open attempts/escapes, peak vulnerability hours, session resume rate, and captured open loops/follow-ups in plain, factual summaries.
* **Reversible Experiments:** Surfaces specific, one-tap-applicable suggestions (such as enabling app blocks during high-interruption afternoon hours) that users can accept or dismiss.

---

## 3. End-to-End User Flow (With App Blocking & Timed Intervals)

```text
[App Open / Home]
       │
       ├──► (Optional) [Set Timed App Block Interval]
       │       └─ Choose apps (e.g., IG, FB) + start/end time or duration -> Active Interval Shield
       │
       ▼
[1. Create Focus Window (Text or Voice)]
   ├─ AI proposes Session Objective, Cognitive Load & Focus/Break Split
   ├─ User confirms/toggles App Blocklist for window & checks calendar conflicts
   └─ Tap [Start Window] -> Shield active (if enabled), DND suggested, Live Activity shown
       │
       ▼
[2. Active Focus Mode] (Selected distracting apps shielded)
       │
       ├──── (No Interruption) ──────────────────────────────────────────────┐
       │                                                                     │
       ▼ (Interruption Occurs)                                               │
[3. Tap "I Got Interrupted" (App or Lock Screen)]                            │
   ├─ Focus Timer Pauses; Interruption Timer Starts                          │
   ├─ User speaks voice note -> AI transcribes, tags & extracts to-dos       │
   └─ Decision Gate:                                                         │
       ├─ [Resume Session] ──► AI Re-Entry Brief ──► [2. Active Focus]       │
       └─ [End Session Early] ──► Lift session shield ──► [5. Wrap-Up]      │
                                                                             │
       ┌─────────────────────────────────────────────────────────────────────┘
       ▼ (Focus Timer Completes)
[4. AI Restorative Break Mode]
   ├─ Lift session app shield (unless "keep blocked on break" is toggled)
   ├─ AI tailors non-screen reset prompts to drain & session length
   └─ Break ends ──► Start next AI-adjusted cycle or finish window
       │
       ▼
[5. Session Wrap-Up & AI Insights]
   ├─ Lift any remaining session-only app shield
   ├─ 1-tap drain rating + quick check of AI-extracted follow-ups
   └─ Updates user rhythm model & weekly grounded focus digest

```

---

## 4. Data Model, Guardrails & Success Metrics

### Core Data Entities

| Entity | Key Fields | Purpose |
| --- | --- | --- |
| **`FocusWindow`** | `id`, `user_id`, `task_title`, `reentry_anchor`, `cognitive_load`, `energy_level`, `suggested_focus_sec`, `actual_focus_sec`, `blocklist_enabled` (bool), `selected_app_refs` (array), `status` (`completed`, `ended_early`), `drain_rating`, `started_at`, `ended_at`, `ai_suggested_objective`, `ai_suggested_focus_sec`, `ai_suggested_break_sec`, `conflict_warning_shown` | Captures focus blocks, app-shield choices, drain ratings, and AI recommendations vs. user edits |
| **`AppBlockRule`** | `id`, `user_id`, `label`, `platform_app_tokens` (opaque iOS tokens / Android package names), `mode` (`focus_window`, `scheduled_interval`), `starts_at`, `ends_at`, `keep_active_on_break` (bool), `shield_attempts_count`, `active` (bool) | Manages user-selected apps and time intervals for shielding and measuring attempted opens |
| **`InterruptionLog`** | `id`, `window_id`, `audio_uri`, `transcript`, `category`, `extracted_todo`, `duration_sec`, `resumed_session` (bool), `created_at`, `ai_category`, `ai_summary`, `ai_extracted_todos` (array), `ai_reentry_brief` | Links voice-logged interruptions to session timing, open loops, and re-entry context |
| **`BreakSession`** | `id`, `window_id`, `suggested_sec`, `actual_sec`, `prompt_selected`, `completed` (bool) | Tracks restorative break adoption and completion |
| **`UserRhythmProfile`** | `peak_focus_windows`, `high_interruption_hours`, `preferred_block_by_load`, `default_blocklist_id`, `privacy_mode` | Stores learned cadence patterns, default app blocklist preferences, and privacy boundaries |

### Guardrails, Technical Priorities & 30-Day MVP Targets

* **AI & Blocking Guardrails:** Keep user agency central with explicit opt-in, clear OS permission explanations, one-tap overrides, and non-punitive session endings; ground insights in observed session and block data.
* **Performance, Offline & Privacy:** Start voice capture in **<300 ms**, queue audio/logs offline, support on-device speech/AI options, keep iOS `FamilyActivity` selection tokens local/opaque, and auto-delete raw audio after transcription (configurable, default 7 days).
* **30-Day MVP Benchmarks:** **≥65%** activation (completing at least one focus window within 24 hours), **≥40%** voice-note adoption on interrupted sessions, and **≥50%** session resume rate after voice-logged interruptions.

---
