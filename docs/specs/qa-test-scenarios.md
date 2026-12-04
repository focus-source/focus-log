# Focus Log — QA Test Scenarios (v1.4)

This QA test plan covers the core flows in [product-spec.md](./product-spec.md): onboarding & permissions, focus window setup & timer lifecycle, `<300 ms` voice interruption capture & AI re-entry briefs, iOS/Android app blocklists & timed intervals, restorative breaks, offline sync, and server-side reports & effectiveness coaching.

---

## 1. Onboarding, Auth & Permissions

| ID | Scenario | Steps | Expected Result |
| --- | --- | --- | --- |
| **QA-01** | **Account linking across Apple & Google sign-in** | Sign in with Google on test account, link Apple Sign-In (including Apple Private Relay email) via `POST /v1/auth/link`, and inspect synced profile. | Both providers resolve to the same internal `user_id` without duplicating `FocusWindow` or `UserRhythmProfile` records. |
| **QA-02** | **Optional permissions skipped during onboarding** | Tap **`Not Now`** / **`Maybe Later`** / **`Skip for Now`** on Mic, Notifications, and App Blocklist steps. | User reaches Home and can start a focus window immediately; settings still allow enabling permissions later. |
| **QA-03** | **Microphone permission denied fallback** | Deny microphone access at OS prompt, start a focus window, and tap **`I Got Interrupted`**. | Focus timer pauses, interruption duration timer runs, and UI offers text/tap logging plus a link to OS Settings without crashing. |
| **QA-04** | **Privacy mode selection & telemetry boundary** | Test `privacy_mode = on_device_preferred` and `privacy_mode = on_device_only`, log a voice interruption, and inspect outbound network/trace payloads. | `on_device_preferred` uses on-device processing where supported and strips raw transcripts/task text from telemetry; `on_device_only` blocks cloud audio uploads and cloud AI calls completely. |
| **QA-18** | **Account & data deletion (`DELETE /v1/me`)** | Trigger account deletion from Settings while having synced windows, interruption logs, open loops, and uploaded R2 audio objects. | Cascading deletion removes all user rows across D1 tables (`users`, `focus_windows`, `interruption_logs`, `open_loops`, etc.) and purges associated R2 audio objects. |

---

## 2. Focus Window Setup, Active Timer & Break Coach

| ID | Scenario | Steps | Expected Result |
| --- | --- | --- | --- |
| **QA-05** | **AI window proposal & one-tap overrides** | Enter a rough task (e.g., *"Draft Q1 roadmap and review PRs"*), select energy level, adjust focus/break split via `-5m / +5m` or load pills, and start. | AI proposes objective, cognitive load, and focus/break split; user overrides (`suggested_focus_sec` and `suggested_break_sec`) persist independently from AI proposals on `FocusWindow`. |
| **QA-06** | **Calendar conflict warning** | Connect calendar with an overlapping event during a proposed window and view setup screen. | A non-blocking conflict warning appears while still allowing the user to start or adjust the window. |
| **QA-07** | **Lock-screen / Live Activity / persistent timer sync** | Start a focus window, lock or background the device, and observe Live Activity / persistent notification countdown. | Remaining time stays accurate across backgrounding/foregrounding and exposes a quick interruption trigger. |
| **QA-08** | **Restorative break & anti-scroll guidance** | Complete a focus block (especially a high-drain or `Deep / Creative` block) and enter the break screen. | Break timer starts with 2–3 non-screen reset prompts and an anti-scroll nudge against passive feed scrolling. |

---

## 3. `<300 ms` Voice Interruption Log, Re-Entry & Open Loops

| ID | Scenario | Steps | Expected Result |
| --- | --- | --- | --- |
| **QA-09** | **Sub-300 ms voice capture start & timer pause** | During an active focus window, tap **`I Got Interrupted`** and measure time from tap to audio recording active state. | Focus timer pauses immediately, interruption timer starts, and audio capture begins in **<300 ms**. |
| **QA-10** | **Auto-stop on silence & 15-second cap** | Test stopping early via tap, pausing for silence, and speaking past the 15-second max capture window. | Capture stops cleanly under all three conditions and transitions to transcription/parsing without hanging. |
| **QA-11** | **Category tagging, open-loop to-do & Re-Entry Brief** | Speak an interruption containing a follow-up (e.g., *"Quick call from Sam—need to send retry timeout table"*), tap **`Resume Focus`**, and resolve an open loop via `PATCH /v1/open-loops/:id`. | Output matches schema (`ai_category = call_meeting`, `ai_summary`, `ai_extracted_todos`, `ai_reentry_brief`), creates per-item `open_loops` rows, shows the Re-Entry Brief before resuming, and resolves individual loops cleanly. |
| **QA-12** | **End session early non-punitive path** | After logging an interruption, tap **`End / Take Break`** instead of **`Resume Focus`**. | Window closes cleanly with `status = ended_early`, session-scoped shields lift, and no punitive failure copy is shown. |

---

## 4. App Blocklist, Timed Intervals, Offline Sync & Server Coaching

| ID | Scenario | Steps | Expected Result |
| --- | --- | --- | --- |
| **QA-13** | **iOS short focus block (<15 min) & early shield lift** | On iOS with Screen Time enabled, start a 10-minute focus block with blocked apps selected, then complete or end early at minute 6. | Shield is active during the focus block and lifts cleanly when the session ends early despite iOS's 15-minute `DeviceActivitySchedule` minimum. |
| **QA-14** | **Break shielding default vs. `keep_active_on_break`** | Complete a focus block with `keep_active_on_break = false`, then repeat with `keep_active_on_break = true`. | Default lifts focus-window shields on break; toggling `keep_active_on_break = true` keeps selected apps shielded during the break. |
| **QA-15** | **Standalone timed block interval** | Set a timed app block interval (e.g., for 90 minutes or a specific time range) without an active focus window. | Selected apps are blocked for the interval, `shield_attempts_count` increments on attempted opens, and blocking lifts when the interval ends. |
| **QA-16** | **Offline capture & idempotent batch sync** | Turn off network connectivity, run a focus window, log a voice interruption, complete a break, reconnect, and replay the sync batch. | Local records and queued audio/logs persist offline, transcribe/sync once online, and deduplicate cleanly without duplicate rows on retry. |
| **QA-17** | **Server reports, exports & one-tap coaching suggestions** | Sync multi-session history with a clear pattern (e.g., afternoon interruptions), open Insights/Reports, and tap **`Apply`** or **`Dismiss`** on a suggestion. | Daily/weekly/monthly reports and exports reflect synced rollups, and suggestions cite observed metrics and update `CoachingSuggestion.status` cleanly. |

---
