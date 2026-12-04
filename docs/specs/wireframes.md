# Focus Log — Screen-by-Screen UI Copy & Wireframes (v1.4)

This guide maps out the primary mobile screens, layout wireframes, and UI copy for **Focus Log**, aligned with the v1.4 specification (adaptive focus windows, app blocklist & timed intervals, `<300 ms` voice interruption logging with AI re-entry briefs, non-screen restorative break coaching, and grounded reports/suggestions).

---

## 1. Home & Quick Window Setup (F1)

```text
+-------------------------------------------------------+
|  Focus Log                   [Shields: Off v]  [Gear] |
+-------------------------------------------------------+
|  Today: 2h 10m focused · 3 open loops                 |
|                                                       |
|  +-------------------------------------------------+  |
|  | What are you focusing on?                 [Mic] |  |
|  | "Write Q1 product spec & review open PRs"         |  |
|  +-------------------------------------------------+  |
|                                                       |
|  AI Suggested Plan (tap any pill to adjust)           |
|  · Objective: "Finish Q1 spec outline & 2 PRs"       |
|  · Load: [Deep / Creative]  Analytical  Routine      |
|  · Split: [45m Focus]  [10m Break]  (-5m / +5m)      |
|  · Blocklist: [On — IG, X, YouTube]  [Break: Lift]  |
|                                                       |
|  [  Start Focus Window  ]                             |
|                                                       |
|  Quick Timed App Block: [Block Social for 90m]        |
+-------------------------------------------------------+
|  [ Focus ]        [ Open Loops (3) ]      [ Insights ]|
+-------------------------------------------------------+

```

* **Header:** Shows current app-shield status (`Shields: Off` / `Shields: Active`) and Settings (`Gear`), keeping top-level navigation uncluttered.
* **Task Input (`[Mic]`):** Accepts typed or spoken task text and generates a concrete **Session Objective**, **Cognitive Load** tag (`Deep / Creative`, `Analytical`, or `Routine / Admin`), and **Focus / Break Split** with one-tap overrides.
* **Blocklist & Timed Interval Controls:** Lets users toggle shielding for the focus window, choose whether shields lift on breaks (`Break: Lift` by default, with option to keep blocked on break), or start a standalone timed block interval.
* **Calendar / Conflict Banner (when applicable):** Displays a calm note if an upcoming event overlaps the planned window, without forcing a block.

---

## 2. Active Focus Session Screen (F2)

```text
+-------------------------------------------------------+
|  [Minimize]        Deep · Shield Active         [Audio]|
+-------------------------------------------------------+
|                                                       |
|            Finish Q1 spec outline & 2 PRs             |
|                                                       |
|                    +-----------+                      |
|                    |   38:15   |                      |
|                    | remaining |                      |
|                    +-----------+                      |
|                                                       |
|  Shielded: IG, X, YouTube · Auto-lifts at break       |
|                                                       |
|                                                       |
|  +-------------------------------------------------+  |
|  |           [Mic]  I Got Interrupted              |  |
|  +-------------------------------------------------+  |
|                                                       |
|                 [ End / Complete ]                    |
+-------------------------------------------------------+

```

* **Minimalist Canvas:** Highlights only the session objective, countdown ring, active shield badge, optional focus soundscape toggle (`[Audio]`), and the two core actions.
* **Primary Action (`I Got Interrupted`):** High-contrast button wired for **<300 ms** recording start; also mirrored on iOS Live Activities and Android persistent notifications for lock-screen capture.
* **Non-Punitive Exit (`End / Complete`):** Lets users finish early or wrap up cleanly without failure states.

---

## 3. Voice Interruption Capture & AI Re-Entry Sheet (F3)

### Step 3A — Instant Capture (<300 ms)

```text
+-------------------------------------------------------+
|  Focus Paused · Interruption Timer: 00:04             |
|                                                       |
|  Listening... say what broke focus & any next step    |
|                                                       |
|                       ( (( ● )) )                     |
|                   [ Tap to Stop / Done ]              |
|                                                       |
|  Auto-stops after brief pause (max 15s)               |
+-------------------------------------------------------+

```

### Step 3B — Parsed Summary, Open Loop & Re-Entry Brief

```text
+-------------------------------------------------------+
|  Interruption Logged (01:40)            [Edit Tag]    |
|                                                       |
|  Category: [Call / Meeting]                           |
|  Summary: "Quick call from Sam about Q1 API retries." |
|                                                       |
|  Saved to Open Loops:                                 |
|  [x] Send retry timeout table to Sam                  |
|                                                       |
|  Re-Entry Brief                                       |
|  "Before Sam's call, you were working on 'Finish Q1    |
|   spec outline & 2 PRs' with 38m left. Next step:      |
|   complete the API retry section."                    |
|                                                       |
|  [  Resume Focus  ]         [ End / Take Break ]      |
+-------------------------------------------------------+

```

* **Immediate Pause & Timer:** Focus countdown pauses on tap while an interruption duration counter tracks how long focus was broken.
* **AI Extraction & Open Loops:** Displays `ai_category` (`Call / Meeting`, `Message / Email`, `Person / Walk-up`, or `Internal Urge / Thought`), `ai_summary`, and extracted follow-up items so they leave working memory immediately.
* **Re-Entry Decision:** **`Resume Focus`** surfaces the **AI Re-Entry Brief** and restarts the timer (and re-applies any pause-released shield); **`End / Take Break`** closes or transitions cleanly.

---

## 4. Restorative Break Coach & Session Wrap-Up (F4 & F5)

### Restorative Break Screen

```text
+-------------------------------------------------------+
|  Restorative Break · Shields Lifted                   |
|                                                       |
|                        09:45                          |
|                                                       |
|  Step away from feeds so directed attention can       |
|  genuinely recover.                                   |
|                                                       |
|  Suggested Non-Screen Resets                          |
|  · [ ] Step outside or look out a window (4m)         |
|  · [ ] Shoulder & neck stretch + drink water (3m)     |
|  · [ ] Slow breathing reset (3m)                      |
|                                                       |
|  [ Start Next Window ]         [ Finish for Now ]     |
+-------------------------------------------------------+

```

### Session Wrap-Up & Insights Summary

```text
+-------------------------------------------------------+
|  Window Wrapped Up · 41m focused (1 interruption)     |
|                                                       |
|  How draining was this block?                         |
|  [ Low ]            [ Medium ]           [ High ]     |
|                                                       |
|  Insights & Suggestions                               |
|  · Top trigger this week: Message / Email (2–4 PM)    |
|  · Suggestion: Enable Social Block 2:00–4:30 PM       |
|    Based on 6 afternoon sessions (50% early exits).   |
|    [ Apply ]   [ Dismiss ]                            |
|                                                       |
|  [ View Full Weekly Report & Export ]                 |
+-------------------------------------------------------+

```

* **Non-Screen Break Resets:** Prioritizes physical/mental resets and includes the anti-scroll nudge against passive feed scrolling.
* **Grounded Wrap-Up & Coaching:** Captures a 1-tap drain rating to feed cadence models and presents data-cited, reversible suggestions with **`Apply`** and **`Dismiss`** controls.

---
