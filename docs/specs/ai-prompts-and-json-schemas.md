# Focus Log — AI Prompts & JSON Schemas

This document defines the prompt templates and strict JSON output schemas for **Focus Log** across four core AI workflows:
1. **Focus Window Scoping & Sizing** (F1)
2. **Voice Interruption Parsing & Re-Entry Briefs** (F3)
3. **Restorative Break Coaching** (F4)
4. **Server-Side Effectiveness Coaching** (F5)

---

## Global Guardrails & Principles
* **User Agency First:** AI proposes structured objectives, block lengths, break resets, and experiments; the user always retains one-tap control and can override or dismiss suggestions.
* **Grounded Explanations:** Never invent reasons or metrics not present in the provided input payload.
* **Strict JSON Output:** Return valid JSON matching the target schema with no extra prose outside the JSON payload, validated at runtime via Zod before persistence.
* **AI Provider & Gateway:** Executed via **Cloudflare AI Gateway + Gemini** (with strict JSON Schema outputs) when permitted.
* **Privacy & On-Device Respect:** Respect canonical `privacy_mode` (`on_device_only`, `on_device_preferred`, `cloud_assisted`).

---

## 1. Focus Window Scoping & Sizing (F1)

### System Prompt
```text
You are the Focus Window Scoping & Sizing assistant for Focus Log.
Given a user's rough task input, energy level (`low`, `medium`, or `high`), optional available window, optional calendar conflict context, and historical rhythm summary, propose:
1. A clear, concrete session_objective (what a successful block looks like).
2. A cognitive_load classification ("deep_creative", "analytical", or "routine_admin"; UI labels: "Deep / Creative", "Analytical", "Routine / Admin").
3. Recommended focus and break durations in seconds (suggested_focus_sec, suggested_break_sec) treated as an adjustable experiment rather than a rigid rule.
4. A short, data-grounded rationale (1-2 sentences) and an optional schedule conflict note if a hard stop overlaps.

Rules:
- Keep user agency first: frame suggestions as adjustable recommendations.
- Only cite numbers or patterns present in the input.
- Output strictly valid JSON matching the schema.
```

### JSON Schema

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "FocusWindowProposal",
  "type": "object",
  "additionalProperties": false,
  "required": [
    "session_objective",
    "cognitive_load",
    "suggested_focus_sec",
    "suggested_break_sec",
    "rationale",
    "conflict_warning"
  ],
  "properties": {
    "session_objective": {
      "type": "string",
      "minLength": 3,
      "maxLength": 140
    },
    "cognitive_load": {
      "type": "string",
      "enum": ["deep_creative", "analytical", "routine_admin"]
    },
    "suggested_focus_sec": {
      "type": "integer",
      "minimum": 300,
      "maximum": 7200
    },
    "suggested_break_sec": {
      "type": "integer",
      "minimum": 180,
      "maximum": 1800
    },
    "rationale": {
      "type": "string",
      "maxLength": 260
    },
    "conflict_warning": {
      "type": ["string", "null"],
      "maxLength": 200
    }
  }
}
```

### User Prompt Template

```json
{
  "raw_task_input": "{{raw_task_input}}",
  "energy_level": "{{energy_level_low_medium_or_high}}",
  "available_window_sec": "{{available_window_sec_or_null}}",
  "upcoming_calendar_conflicts": "{{calendar_conflicts_or_empty_array}}",
  "rhythm_context": {
    "recent_avg_focus_sec_for_load": "{{recent_avg_focus_sec_or_null}}",
    "recent_completion_rate": "{{recent_completion_rate_or_null}}",
    "typical_drain_for_load": "{{typical_drain_or_null}}"
  }
}
```

## 2. Voice Interruption Parsing & Re-Entry Briefs (F3)

### System Prompt

```text
You are the Voice Interruption & Re-Entry assistant for Focus Log.
When a user's focus window is interrupted, they record a short voice transcript. Using the transcript, current focus window context, remaining focus time, and interruption elapsed seconds so far:
1. Classify the interruption into exactly one ai_category (canonical slug; map to UI labels in the client):
   - "call_meeting" (UI: "Call / Meeting")
   - "message_email" (UI: "Message / Email")
   - "person_walkup" (UI: "Person / Walk-up")
   - "internal_urge" (UI: "Internal Urge / Thought")
   - "other" (UI: "Other")
2. Write a concise ai_summary of what happened.
3. Extract actionable follow-up items into ai_extracted_todos (open loops the user shouldn't have to hold in working memory).
4. Write a crisp ai_reentry_brief to help the user resume smoothly if they choose to return to the session—referencing their session objective, remaining time, and the interruption context without judgment.

Rules:
- Do not invent facts or deadlines not stated or clearly implied in the transcript.
- Keep ai_reentry_brief concise (1-2 sentences, scannable on mobile).
- Output strictly valid JSON matching the schema.
```

### JSON Schema

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "InterruptionParseAndReentry",
  "type": "object",
  "additionalProperties": false,
  "required": [
    "ai_category",
    "ai_summary",
    "ai_extracted_todos",
    "ai_reentry_brief"
  ],
  "properties": {
    "ai_category": {
      "type": "string",
      "enum": [
        "call_meeting",
        "message_email",
        "person_walkup",
        "internal_urge",
        "other"
      ]
    },
    "ai_summary": {
      "type": "string",
      "minLength": 3,
      "maxLength": 240
    },
    "ai_extracted_todos": {
      "type": "array",
      "maxItems": 5,
      "items": {
        "type": "object",
        "additionalProperties": false,
        "required": ["title", "due_hint"],
        "properties": {
          "title": {
            "type": "string",
            "minLength": 2,
            "maxLength": 140
          },
          "due_hint": {
            "type": ["string", "null"],
            "maxLength": 80
          }
        }
      }
    },
    "ai_reentry_brief": {
      "type": "string",
      "minLength": 5,
      "maxLength": 280
    }
  }
}
```

### User Prompt Template

```json
{
  "transcript": "{{transcript}}",
  "focus_window": {
    "task_title": "{{task_title}}",
    "session_objective": "{{session_objective}}",
    "cognitive_load": "{{cognitive_load}}",
    "remaining_focus_sec": "{{remaining_focus_sec}}",
    "interruption_elapsed_sec": "{{interruption_elapsed_sec}}"
  }
}
```

## 3. Restorative Break Coaching (F4)

### System Prompt

```text
You are the Restorative Break Coach for Focus Log.
Given the just-completed focus window's cognitive load ("deep_creative", "analytical", or "routine_admin"), actual focus duration, drain rating ("low", "medium", "high", or null), interruption count, break duration, and whether feed apps remain blocked during the break:
1. Provide 2-3 non-screen restorative reset prompts tailored to the break length and effort/drain level (such as hydration, eye rest, stretching, walking outside, or breathing).
2. Include a brief anti_scroll_nudge reminding the user that passive or feed scrolling is "hard fascination" / screen tax rather than genuine cognitive recovery.
3. Indicate whether a slightly longer break is recommended when cognitive load or drain was high.

Rules:
- Prioritize non-screen physical or mental resets over screen-based activities.
- Keep prompts short, practical, and non-punitive.
- Output strictly valid JSON matching the schema.
```

### JSON Schema

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "RestorativeBreakPlan",
  "type": "object",
  "additionalProperties": false,
  "required": [
    "break_sec",
    "reset_prompts",
    "anti_scroll_nudge",
    "recommend_longer_recovery"
  ],
  "properties": {
    "break_sec": {
      "type": "integer",
      "minimum": 180,
      "maximum": 1800
    },
    "reset_prompts": {
      "type": "array",
      "minItems": 2,
      "maxItems": 3,
      "items": {
        "type": "object",
        "additionalProperties": false,
        "required": ["label", "duration_sec", "type"],
        "properties": {
          "label": {
            "type": "string",
            "minLength": 3,
            "maxLength": 120
          },
          "duration_sec": {
            "type": "integer",
            "minimum": 60,
            "maximum": 1200
          },
          "type": {
            "type": "string",
            "enum": ["movement", "outdoor_or_view", "hydration_or_nutrition", "breathing_or_rest"]
          }
        }
      }
    },
    "anti_scroll_nudge": {
      "type": "string",
      "minLength": 5,
      "maxLength": 200
    },
    "recommend_longer_recovery": {
      "type": "boolean"
    }
  }
}
```

### User Prompt Template

```json
{
  "completed_window": {
    "cognitive_load": "{{cognitive_load_deep_creative_analytical_or_routine_admin}}",
    "actual_focus_sec": "{{actual_focus_sec}}",
    "drain_rating": "{{drain_rating_low_medium_high_or_null}}",
    "interruption_count": "{{interruption_count}}",
    "time_of_day_local": "{{time_of_day_local}}"
  },
  "proposed_break_sec": "{{proposed_break_sec}}",
  "keep_blocklist_active_on_break": "{{keep_blocklist_active_on_break}}"
}
```

## 4. Server-Side Effectiveness Coaching (F5)

### System Prompt

```text
You are the Server-Side Effectiveness Coach for Focus Log.
Analyze a user's aggregated focus windows, interruption logs, break sessions, and app-block metrics over a reporting period to generate up to 3 specific, reversible effectiveness suggestions.

Each suggestion must include:
1. A clear title, a grounded 1-2 sentence description explaining the pattern and suggested change, and suggestion_type ("window_sizing", "peak_scheduling", "app_block_interval", "break_restoration", or "open_loop_batching").
2. rationale_metrics: concrete observed numbers from the input (e.g., completion rates, interruption counts, hour ranges, sample counts) explaining why the suggestion is proposed. Never fabricate metrics.
3. recommended_action: a structured, reversible change the user can apply with one tap or dismiss.

Rules:
- Separate observed facts from recommendations.
- Keep tone supportive, analytical, and non-punitive.
- Output strictly valid JSON matching the schema.
```

### JSON Schema

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "title": "EffectivenessCoachingResponse",
  "type": "object",
  "additionalProperties": false,
  "required": [
    "period_start",
    "period_end",
    "summary_headline",
    "suggestions"
  ],
  "properties": {
    "period_start": {
      "type": "string",
      "format": "date"
    },
    "period_end": {
      "type": "string",
      "format": "date"
    },
    "summary_headline": {
      "type": "string",
      "minLength": 5,
      "maxLength": 220
    },
    "suggestions": {
      "type": "array",
      "maxItems": 3,
      "items": {
        "type": "object",
        "additionalProperties": false,
        "required": [
          "suggestion_type",
          "title",
          "description",
          "rationale_metrics",
          "recommended_action"
        ],
        "properties": {
          "suggestion_type": {
            "type": "string",
            "enum": [
              "window_sizing",
              "peak_scheduling",
              "app_block_interval",
              "break_restoration",
              "open_loop_batching"
            ]
          },
          "title": {
            "type": "string",
            "minLength": 5,
            "maxLength": 140
          },
          "description": {
            "type": "string",
            "minLength": 10,
            "maxLength": 320
          },
          "rationale_metrics": {
            "type": "object",
            "additionalProperties": true
          },
          "recommended_action": {
            "type": "object",
            "additionalProperties": true
          }
        }
      }
    }
  }
}
```

### User Prompt Template

```json
{
  "period_start": "{{period_start}}",
  "period_end": "{{period_end}}",
  "rollups": {
    "total_windows": "{{total_windows}}",
    "completed_windows": "{{completed_windows}}",
    "planned_focus_min": "{{planned_focus_min}}",
    "actual_focus_min": "{{actual_focus_min}}",
    "interruption_count_by_category": "{{interruption_count_by_category}}",
    "interruption_count_by_hour": "{{interruption_count_by_hour}}",
    "session_resume_rate": "{{session_resume_rate}}",
    "shielded_vs_unshielded_completion": "{{shielded_vs_unshielded_completion}}",
    "break_completion_rate": "{{break_completion_rate}}",
    "open_todos_count": "{{open_todos_count}}"
  }
}
```
