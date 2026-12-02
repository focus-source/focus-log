# Focus Log — Product Specification (v1.1)

**Focus Log** is an AI-assisted mobile focus companion that helps users create structured focus windows, adapt session and break lengths to task load and personal energy, and log interruptions via one-tap voice notes to reduce "attention residue" and uncover distraction patterns. By combining evidence-based break and attention principles with AI-powered parsing, re-entry briefs, and pattern insights, it acts as an external working-memory and cadence assistant while keeping user control explicit.

---

## 1. Market Trends & Psychology Foundation

### App Trends

Modern focus tools are shifting away from one-size-fits-all Pomodoro timers toward lower-friction, context-aware workflows:

* **Real blocking over passive timers:** Users increasingly want apps that block distracting apps, feeds, or the internet rather than relying solely on willpower.
* **Low-friction context switching & task sizing:** Modern planners and trackers highlight context switching and help size priorities upfront without heavy manual stopwatches.
* **Gentle, neurodivergent-friendly UX:** Calm interfaces, non-punitive completion flows, and clear next-step cues reduce friction around starting and resuming work.
* **Adaptive audio & micro-resets:** Focus blocks frequently pair with ambient soundscapes or brief breathing and recovery prompts.
* **Voice-note interruption edge:** Typing a distraction note breaks flow further; a fast voice note lets users capture what interrupted them and record a next step in seconds without holding open loops in memory.

### Psychology Insights Guiding the Product

* **Attention Restoration & "Hard" vs. "Soft" Fascination:** Effortful directed attention fatigues inhibitory control. Research on Attention Restoration Theory shows modest/mixed effects across tasks—strongest for executive/working memory and real-world restorative settings (like stepping outside or looking away from screens)—whereas scrolling social media or news acts as "hard fascination" that drains attention rather than restoring it.
* **Break Length & Depletion:** More mentally depleting tasks benefit from longer recovery breaks rather than tiny micro-breaks alone, and non-screen resets help curb attention slide.
* **Rhythms & Energy Variability:** Alertness fluctuates across the day (including common dips such as post-lunch) and across stress levels. Treating focus block lengths (e.g., 25–90 minutes) as adjustable experiments beats rigid rules like assuming everyone has a fixed 90-minute ultradian cycle.
* **Interruption Cost & Open Loops:** Interruptions cost both time during the disruption and re-orientation time ("attention residue" / context-switch cost), while uncaptured follow-ups pull on working memory. Rapid voice capture externalizes the interruption so the user can resume cleanly or pivot intentionally.

---

## 2. Product Vision & Target Personas

**Core Value Proposition:** A low-friction mobile focus companion that adapts session and break lengths to task cognitive load and personal energy, and captures interruptions via one-tap voice notes to reduce attention residue and surface distraction patterns.

**Target Personas:**

* **Knowledge Workers (Hybrid/Office):** Frequently disrupted by walk-ups, ad-hoc calls, and messaging/email; benefit from rapid voice logging and clear re-entry cues.
* **Students & Researchers:** Need help sizing deep study blocks and choosing genuinely restorative breaks instead of feed scrolling.
* **Neurodivergent / Easily Distracted Makers:** Benefit from low-clutter timers, non-punitive endings, and instant voice capture for sudden thoughts or context shifts.

---

## 3. Core Functional Requirements (MVP — AI-Assisted)

### F1: AI-Assisted Focus Window Setup

* **Natural Input to Structured Window:** Users type or speak a rough task (e.g., *"Write onboarding docs and review PRs"*), and AI proposes a concrete **Session Objective**, **Cognitive Load** tag (`Deep / Creative`, `Analytical`, or `Routine / Admin`), and **Focus / Break Split** with one-tap overrides.
* **Baseline & Adaptive Sizing:** Initial recommendations align with load and energy (for example, longer focus/break splits for high-energy deep work, shorter splits for routine/admin or lower energy), and AI refines defaults over time using historical completion rates, interruption frequency, and post-session drain ratings.
* **Optional Calendar / Task Context (Consent-Gated):** When connected, AI checks upcoming schedule commitments and warns if a suggested window overlaps with a hard stop.

### F2: Active Focus Session & Adaptive Shielding

* **Minimalist Session Screen:** Displays the session objective, countdown ring, optional ambient soundscape toggle, **`I Got Interrupted`** (primary), and **`End / Complete`**.
* **AI Shielding Suggestions:** Recommends enabling Do Not Disturb or app/distraction limits when historical patterns show high message-driven switching during that hour, without silently locking the user out.
* **OS & Lock-Screen Integration:** Supports iOS Live Activities / Android persistent notifications with countdown visibility and a direct lock-screen/notification trigger to log an interruption.

### F3: AI Voice Interruption Log & Re-Entry Engine

* **Instant Capture:** Tapping **`I Got Interrupted`** immediately pauses the focus timer, begins audio capture in **<300 ms** (with tap-to-stop or auto-stop on silence), and starts an **Interruption Duration Timer** in the background.
* **AI Extraction Pipeline:**
* Transcribes speech to text (on-device where supported, cloud fallback per privacy settings).
* Classifies the interruption into `Call / Meeting`, `Message / Email`, `Person / Walk-up`, or `Internal Urge / Thought`.
* Summarizes the interruption and extracts actionable **Follow-Up Items** (e.g., *"Reply to Priya with Q3 figures"*) into an Open Loops queue.


* **Post-Log Decision & AI Re-Entry Brief:**
* **`Resume Focus`:** Displays a concise **Re-Entry Brief** combining pre-interruption context, remaining time, and the voice note/next step before restarting the timer.
* **`End Session Early / Convert to Break`:** Closes the window cleanly without punitive "failed" messaging.



### F4: AI Restorative Break Coach

* **Context-Aware Break Prompts:** Recommends non-screen resets (e.g., hydration, eye rest, stretching, walking outside, or breathing) scaled to block duration, perceived drain, and interruption count.
* **Anti-Scroll Nudge:** Reminds users at break start to step away from feeds so directed attention can genuinely recover.

### F5: AI Distraction & Cadence Insights

* **Core Metrics & Grounded Briefs:** Tracks planned vs. completed focus minutes, interruption breakdown by category, peak vulnerability hours, session resume rate, and captured open loops/follow-ups in plain, factual summaries.
* **Reversible Experiments:** Surfaces specific, one-tap-applicable suggestions (such as shorter blocks during high-interruption afternoon hours) that users can accept or dismiss.

---

## 4. End-to-End AI-Assisted User Flow

```text
[App Open / Home]
       │
       ▼
[1. Create Focus Window (Text or Voice)]
   ├─ AI proposes Session Objective, Cognitive Load & Focus/Break Split
   ├─ Optional calendar check flags upcoming conflicts
   └─ User confirms or tweaks -> [Start Window]
       │
       ▼
[2. Active Focus Mode] (DND / AI block suggestion active, Lock-Screen action ready)
       │
       ├──── (No Interruption) ────────────────────────────────────────┐
       │                                                               │
       ▼ (Interruption Occurs)                                         │
[3. Tap "I Got Interrupted" (App or Lock Screen)]                      │
   ├─ Focus Timer Pauses; Interruption Timer Starts                    │
   ├─ User speaks voice note -> AI transcribes, tags & extracts to-dos │
   └─ Decision Gate:                                                   │
       ├─ [Resume Session] ──► AI Re-Entry Brief ──► [2. Active Focus] │
       └─ [End Session Early] ──────────────────────► [5. Wrap-Up]    │
                                                                       │
       ┌───────────────────────────────────────────────────────────────┘
       ▼ (Timer Completes)
[4. AI Restorative Break Mode]
   ├─ AI tailors non-screen reset prompts to drain & session length
   └─ Break ends ──► Start next AI-adjusted cycle or finish window
       │
       ▼
[5. Session Wrap-Up & AI Insights]
   ├─ 1-tap drain rating + quick check of AI-extracted follow-ups
   └─ Updates user rhythm model & weekly grounded focus digest

```

---

## 5. Data Model, Guardrails & Success Metrics

### Core Data Entities

| Entity | Key Fields | Purpose |
| --- | --- | --- |
| **`FocusWindow`** | `id`, `user_id`, `task_title`, `reentry_anchor`, `cognitive_load`, `energy_level`, `suggested_focus_sec`, `actual_focus_sec`, `status` (`completed`, `ended_early`), `drain_rating`, `started_at`, `ended_at`, `ai_suggested_objective`, `ai_suggested_focus_sec`, `ai_suggested_break_sec`, `conflict_warning_shown` | Captures planned vs. actual focus blocks, drain ratings, and AI suggestions vs. user overrides to tune future recommendations |
| **`InterruptionLog`** | `id`, `window_id`, `audio_uri`, `transcript`, `category`, `extracted_todo`, `duration_sec`, `resumed_session` (bool), `created_at`, `ai_category`, `ai_summary`, `ai_extracted_todos` (array), `ai_reentry_brief` | Links each voice-logged interruption to session timing, open loops/follow-ups, and re-entry context |
| **`BreakSession`** | `id`, `window_id`, `suggested_sec`, `actual_sec`, `prompt_selected`, `completed` (bool) | Tracks restorative break adoption and completion |
| **`UserRhythmProfile`** | `peak_focus_windows`, `high_interruption_hours`, `preferred_block_by_load`, `privacy_mode` | Stores learned cadence patterns and user privacy/on-device AI preferences |

### Guardrails, Technical Priorities & 30-Day MVP Targets

* **AI Guardrails:** Keep user agency central with one-tap overrides and easy dismissal; ground insights in observed session data rather than invented reasons.
* **Performance, Offline & Privacy:** Start voice capture in **<300 ms**, queue audio/logs offline for later processing, support on-device speech/AI options, and auto-delete raw audio after transcription (configurable, default 7 days).
* **30-Day MVP Benchmarks:** **≥65%** activation (completing at least one focus window within 24 hours), **≥40%** voice-note adoption on interrupted sessions, and **≥50%** session resume rate after voice-logged interruptions.