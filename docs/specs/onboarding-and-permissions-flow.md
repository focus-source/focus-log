# Focus Log — Onboarding & Permissions Flow (v1.4)

A strong onboarding flow gets users into their first focus window fast (supporting the **≥65%** 24-hour activation target) while introducing **microphone**, **notifications/Live Activities**, **optional app blocking**, and **AI/privacy preferences** in context—before asking for heavy OS permissions.

---

## 1. Onboarding Sequence (4 Steps, Skippable Where Optional)

```text
[Sign In: Apple / Google]
       │
       ▼
[Step 1: How Focus Breaks For You]
   ├─ Pick primary distractions (Calls/Walk-ups, Messages/Email, Social/Feeds, Urges)
   └─ Set AI & Voice Privacy Mode (On-Device Preferred vs. Cloud-Assisted)
       │
       ▼
[Step 2: Voice Capture Readiness (Mic)]
   ├─ Explain <300 ms voice interruption logging + open-loop/re-entry briefs
   └─ Request Microphone permission (with clear fallback to text/skip for now)
       │
       ▼
[Step 3: Timer & Lock-Screen Updates (Notifications)]
   ├─ Explain Live Activities / persistent timer + quick interruption action
   └─ Request Notification permission
       │
       ▼
[Step 4: Optional App Blocklist Setup]
   ├─ Pick distracting apps (e.g., Instagram, Facebook, X, YouTube)
   ├─ Connect iOS Screen Time (FamilyControls) or Android usage/blocking access
   └─ [Start First Focus Window]  (or [Skip for Now -> Home])

```

---

## 2. Screen-by-Screen Onboarding Copy & Permission Prompts

### Sign-In & Account Linking

* **Screen Copy:**
* Headline: *"Sign in to sync your focus windows, open loops, and weekly insights."*
* Buttons: **`Continue with Apple`** · **`Continue with Google`**


* **Behavior:** Supports both Apple and Google sign-in for App Store and Google Play compliance, and supports explicit cross-provider account linking (`POST /v1/auth/link`) so focus history and rhythm profiles are never split even when Apple Private Relay emails differ from Google emails.

### Step 1 — AI & Privacy Preferences (`privacy_mode`)

* **Screen Copy:**
* Headline: *"Choose how Focus Log processes voice notes and coaching."*
* Option A (`on_device_preferred`, default): *"Keep voice transcription and parsing on your device whenever supported; limit cloud AI enrichment."*
* Option B (`cloud_assisted`): *"Use cloud AI (via Cloudflare AI Gateway + Gemini) for richer interruption summaries, follow-up extraction, and multi-session coaching."*
* Note: *"You can switch between `on_device_only` (zero cloud audio or AI calls), `on_device_preferred`, and `cloud_assisted` anytime in Settings. Raw voice audio auto-deletes after transcription (default: 7 days)."*



### Step 2 — Microphone Permission (For `<300 ms` Voice Logs)

* **Pre-Permission Prompt:**
* Headline: *"Log interruptions in under 300 ms without breaking your train of thought."*
* Body: *"When a call, colleague, or message interrupts you, tap once to speak what happened and capture any follow-up before you forget."*
* Actions: **`Enable Microphone`** · **`Not Now`**


* **If Denied:** Allows starting focus windows and logging interruptions via text or tap-only duration tracking, with a clear link to OS Settings when ready.

### Step 3 — Notifications & Lock-Screen Controls

* **Pre-Permission Prompt:**
* Headline: *"See remaining focus time and log interruptions from your lock screen."*
* Body: *"Used for focus/break timer alerts, Live Activities or persistent timer notifications, and quick interruption logging."*
* Actions: **`Allow Notifications`** · **`Maybe Later`**



### Step 4 — Optional App Blocklist & OS Shielding

* **Pre-Permission Prompt:**
* Headline: *"Optional: shield distracting apps during focus windows or scheduled hours."*
* Body: *"Pick apps like Instagram or Facebook. Shields turn on only when you enable them for a focus window or time interval, and lift automatically on breaks by default."*
* Actions: **`Choose Apps to Block`** · **`Skip for Now`**


* **Platform-Specific Setup Notes:**
* **iOS:** Explains Apple's Screen Time / Family Controls authorization and opens the system app picker (`FamilyActivityPicker`), noting that app selection tokens stay opaque/local and scheduled intervals follow iOS Screen Time rules (such as 15-minute `DeviceActivitySchedule` minimums when scheduled directly).
* **Android:** Explains why usage monitoring (`UsageStatsManager`) or an `AccessibilityService` is needed to detect/redirect blocked apps during active rules, provides transparent disclosure, and offers a quick tip to exclude Focus Log from aggressive battery optimization if timers or blocks stop in the background.



---

## 3. Settings & Permissions Management (Accessible Anytime)

| Setting Section | Controls & Options | Purpose |
| --- | --- | --- |
| **App Blocklist & Schedules** | Manage default blocked apps, toggle `keep_active_on_break`, configure timed intervals, and view OS permission status | Keeps blocking optional, transparent, and easy to adjust without forcing lockouts |
| **AI & Privacy** | Switch `privacy_mode` (`on_device_only` / `on_device_preferred` / `cloud_assisted`), toggle optional calendar context, configure raw audio retention (default 7 days), and trigger data export or account/data deletion (`DELETE /v1/me`) | Gives users explicit control over AI processing, data retention, and privacy |
| **OS Permissions & Diagnostics** | Re-check Microphone, Notifications/Live Activities, iOS Screen Time, or Android Usage/Accessibility & battery settings | Helps users recover quickly if a permission was skipped or revoked by the OS |

