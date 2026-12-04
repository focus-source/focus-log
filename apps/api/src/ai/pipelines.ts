import type { z } from '@hono/zod-openapi';
import { logInfo } from '../lib/logger.js';
import {
  EffectivenessCoachingResponseSchema,
  FocusWindowProposalSchema,
  InterruptionParseAndReentrySchema,
  RestorativeBreakPlanSchema,
} from '../schemas/ai.js';
import {
  type BreakPlanInput,
  type InterruptionEnrichInput,
  type ProposeWindowInput,
  buildBreakPlanDeterministic,
  parseInterruptionDeterministic,
  proposeWindowDeterministic,
} from '../services/heuristics.js';
import type { AiRequestMeta, AppDeps } from '../types.js';
import { callGeminiStructured } from './gemini.js';
import {
  type CoachingRollupInput,
  type CoachingSuggestionItem,
  validateCoachingResponse,
} from './grounding.js';
import {
  F1_RESPONSE_SCHEMA,
  F1_SYSTEM_PROMPT,
  F3_RESPONSE_SCHEMA,
  F3_SYSTEM_PROMPT,
  type F3PromptInput,
  F4_RESPONSE_SCHEMA,
  F4_SYSTEM_PROMPT,
  type F4PromptInput,
  F5_SYSTEM_PROMPT,
  buildF1UserPrompt,
  buildF3UserPrompt,
  buildF4UserPrompt,
  buildF5UserPrompt,
} from './prompts.js';
import { transcribeAudioFromR2 } from './stt.js';

export type FocusWindowProposal = z.infer<typeof FocusWindowProposalSchema>;
export type RestorativeBreakPlan = z.infer<typeof RestorativeBreakPlanSchema>;
export type InterruptionParseAndReentry = z.infer<typeof InterruptionParseAndReentrySchema>;

export async function proposeFocusWindow(
  env: Env,
  input: ProposeWindowInput,
  meta: AiRequestMeta,
  deps: AppDeps = {},
): Promise<{ proposal: FocusWindowProposal; source: 'gemini' | 'heuristic_fallback' }> {
  const aiResult = await callGeminiStructured(
    env,
    {
      workflow: 'F1_propose_window',
      systemPrompt: F1_SYSTEM_PROMPT,
      userPrompt: buildF1UserPrompt(input),
      schema: FocusWindowProposalSchema,
      responseSchema: F1_RESPONSE_SCHEMA,
      meta,
    },
    deps.aiFetch,
  );

  if (aiResult.ok) {
    return { proposal: aiResult.data, source: 'gemini' };
  }

  logInfo('ai_fallback_used', {
    userId: meta.userId,
    requestId: meta.requestId,
    privacyMode: meta.privacyMode,
    workflow: 'F1_propose_window',
    reason: aiResult.reason,
  });

  return {
    proposal: FocusWindowProposalSchema.parse(proposeWindowDeterministic(input)),
    source: 'heuristic_fallback',
  };
}

export async function generateBreakPlan(
  env: Env,
  input: F4PromptInput,
  meta: AiRequestMeta,
  deps: AppDeps = {},
): Promise<{ plan: RestorativeBreakPlan; source: 'gemini' | 'heuristic_fallback' }> {
  const aiResult = await callGeminiStructured(
    env,
    {
      workflow: 'F4_break_plan',
      systemPrompt: F4_SYSTEM_PROMPT,
      userPrompt: buildF4UserPrompt(input),
      schema: RestorativeBreakPlanSchema,
      responseSchema: F4_RESPONSE_SCHEMA,
      meta,
    },
    deps.aiFetch,
  );

  if (aiResult.ok) {
    return { plan: aiResult.data, source: 'gemini' };
  }

  logInfo('ai_fallback_used', {
    userId: meta.userId,
    requestId: meta.requestId,
    privacyMode: meta.privacyMode,
    workflow: 'F4_break_plan',
    reason: aiResult.reason,
  });

  const deterministicInput: BreakPlanInput = {
    cognitive_load: input.cognitive_load,
    actual_focus_sec: input.actual_focus_sec,
    drain_rating: input.drain_rating,
    interruption_count: input.interruption_count,
    proposed_break_sec: input.proposed_break_sec,
    keep_blocklist_active_on_break: input.keep_blocklist_active_on_break,
  };

  return {
    plan: RestorativeBreakPlanSchema.parse(buildBreakPlanDeterministic(deterministicInput)),
    source: 'heuristic_fallback',
  };
}

export interface EnrichInterruptionPipelineInput {
  transcript?: string | null;
  audio_r2_key?: string | null;
  task_title: string;
  session_objective?: string | null;
  cognitive_load: 'deep_creative' | 'analytical' | 'routine_admin';
  remaining_focus_sec: number;
  interruption_elapsed_sec: number;
}

export type EnrichInterruptionPipelineResult =
  | {
      ok: true;
      transcript: string;
      parsed: InterruptionParseAndReentry;
      source: 'gemini' | 'heuristic_fallback';
      sttSource: 'client_transcript' | 'workers_ai_whisper' | 'gemini_audio';
    }
  | {
      ok: false;
      reason: 'transcript_required';
    };

export async function enrichInterruption(
  env: Env,
  input: EnrichInterruptionPipelineInput,
  meta: AiRequestMeta,
  deps: AppDeps = {},
): Promise<EnrichInterruptionPipelineResult> {
  let resolvedTranscript = input.transcript?.trim() ?? '';
  let sttSource: 'client_transcript' | 'workers_ai_whisper' | 'gemini_audio' = 'client_transcript';

  if (!resolvedTranscript && input.audio_r2_key) {
    const transcriber = deps.sttTranscriber ?? transcribeAudioFromR2;
    const sttRes = await transcriber(env, input.audio_r2_key, meta, deps.aiFetch);
    if (sttRes.ok && sttRes.transcript.trim().length > 0) {
      resolvedTranscript = sttRes.transcript.trim();
      sttSource = sttRes.provider;
    }
  }

  if (!resolvedTranscript) {
    return { ok: false, reason: 'transcript_required' };
  }

  const f3Input: F3PromptInput = {
    transcript: resolvedTranscript,
    task_title: input.task_title,
    session_objective: input.session_objective,
    cognitive_load: input.cognitive_load,
    remaining_focus_sec: input.remaining_focus_sec,
    interruption_elapsed_sec: input.interruption_elapsed_sec,
  };

  const aiResult = await callGeminiStructured(
    env,
    {
      workflow: 'F3_enrich_interruption',
      systemPrompt: F3_SYSTEM_PROMPT,
      userPrompt: buildF3UserPrompt(f3Input),
      schema: InterruptionParseAndReentrySchema,
      responseSchema: F3_RESPONSE_SCHEMA,
      meta,
    },
    deps.aiFetch,
  );

  if (aiResult.ok) {
    return {
      ok: true,
      transcript: resolvedTranscript,
      parsed: aiResult.data,
      source: 'gemini',
      sttSource,
    };
  }

  logInfo('ai_fallback_used', {
    userId: meta.userId,
    requestId: meta.requestId,
    privacyMode: meta.privacyMode,
    workflow: 'F3_enrich_interruption',
    reason: aiResult.reason,
  });

  const deterministicInput: InterruptionEnrichInput = {
    transcript: resolvedTranscript,
    task_title: input.task_title,
    session_objective: input.session_objective,
    remaining_focus_sec: input.remaining_focus_sec,
    interruption_elapsed_sec: input.interruption_elapsed_sec,
  };

  return {
    ok: true,
    transcript: resolvedTranscript,
    parsed: InterruptionParseAndReentrySchema.parse(
      parseInterruptionDeterministic(deterministicInput),
    ),
    source: 'heuristic_fallback',
    sttSource,
  };
}

export type GroundedCoachingResult =
  | {
      ok: true;
      summaryHeadline: string;
      validSuggestions: CoachingSuggestionItem[];
      rejectedCount: number;
      rejectionReasons: string[];
    }
  | {
      ok: false;
      reason: string;
    };

export async function generateGroundedCoaching(
  env: Env,
  rollup: CoachingRollupInput,
  meta: AiRequestMeta,
  deps: AppDeps = {},
): Promise<GroundedCoachingResult> {
  if (meta.privacyMode === 'on_device_only') {
    return { ok: false, reason: 'privacy_mode_blocked' };
  }

  const aiResult = await callGeminiStructured(
    env,
    {
      workflow: 'F5_coaching',
      systemPrompt: F5_SYSTEM_PROMPT,
      userPrompt: buildF5UserPrompt(rollup),
      schema: EffectivenessCoachingResponseSchema,
      temperature: 0.15,
      meta,
    },
    deps.aiFetch,
  );

  if (!aiResult.ok) {
    return { ok: false, reason: aiResult.reason };
  }

  const validation = validateCoachingResponse(aiResult.data, rollup);
  logInfo('ai_coaching_grounding_evaluated', {
    userId: meta.userId,
    requestId: meta.requestId,
    privacyMode: meta.privacyMode,
    validCount: validation.validSuggestions.length,
    rejectedCount: validation.rejectedCount,
    rejectionReasons: validation.rejectionReasons,
  });

  return {
    ok: true,
    summaryHeadline: aiResult.data.summary_headline,
    validSuggestions: validation.validSuggestions,
    rejectedCount: validation.rejectedCount,
    rejectionReasons: validation.rejectionReasons,
  };
}
