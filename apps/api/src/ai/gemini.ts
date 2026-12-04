import type { z } from '@hono/zod-openapi';
import { logError, logInfo } from '../lib/logger.js';
import type { AiFetch, AiRequestMeta } from '../types.js';
import type { GeminiSchema } from './prompts.js';

export const DEFAULT_GEMINI_MODEL = 'gemini-2.5-flash';
export const DEFAULT_GEMINI_TIMEOUT_MS = 12_000;

export interface GeminiStructuredOptions<T extends z.ZodTypeAny> {
  workflow: 'F1_propose_window' | 'F3_enrich_interruption' | 'F4_break_plan' | 'F5_coaching';
  systemPrompt: string;
  userPrompt: string;
  schema: T;
  responseSchema?: GeminiSchema;
  model?: string;
  temperature?: number;
  timeoutMs?: number;
  meta: AiRequestMeta;
}

export type GeminiStructuredResult<T> =
  | {
      ok: true;
      data: T;
      model: string;
      latencyMs: number;
    }
  | {
      ok: false;
      reason: string;
      latencyMs: number;
      status?: number;
    };

interface GeminiUsageMetadata {
  promptTokenCount?: number;
  candidatesTokenCount?: number;
  totalTokenCount?: number;
}

interface GeminiGenerateContentResponse {
  candidates?: Array<{
    content?: {
      parts?: Array<{
        text?: string;
      }>;
    };
  }>;
  usageMetadata?: GeminiUsageMetadata;
}

export function buildGeminiGenerateContentUrl(gatewayBaseUrl: string, model: string): string {
  const trimmed = gatewayBaseUrl.trim().replace(/\/+$/, '');
  return `${trimmed}/v1beta/models/${encodeURIComponent(model)}:generateContent`;
}

export function stripJsonCodeFences(rawText: string): string {
  const trimmed = rawText.trim();
  const fenceMatch = trimmed.match(/^```(?:json)?\s*([\s\S]*?)\s*```$/i);
  if (fenceMatch && fenceMatch[1] !== undefined) {
    return fenceMatch[1].trim();
  }
  return trimmed;
}

export function extractGeminiTextAndUsage(payload: unknown): {
  text: string | null;
  usage: { promptTokens?: number; candidateTokens?: number; totalTokens?: number };
} {
  if (!payload || typeof payload !== 'object') {
    return { text: null, usage: {} };
  }
  const typed = payload as GeminiGenerateContentResponse;
  const parts = typed.candidates?.[0]?.content?.parts;
  const textParts = Array.isArray(parts)
    ? parts.map((p) => (typeof p?.text === 'string' ? p.text : '')).filter((t) => t.length > 0)
    : [];
  const text = textParts.length > 0 ? textParts.join('\n') : null;
  const usage = {
    promptTokens: typed.usageMetadata?.promptTokenCount,
    candidateTokens: typed.usageMetadata?.candidatesTokenCount,
    totalTokens: typed.usageMetadata?.totalTokenCount,
  };
  return { text, usage };
}

export async function callGeminiStructured<T extends z.ZodTypeAny>(
  env: Env,
  options: GeminiStructuredOptions<T>,
  aiFetch: AiFetch = fetch,
): Promise<GeminiStructuredResult<z.infer<T>>> {
  const gatewayUrl = env.AI_GATEWAY_URL?.trim() ?? '';
  if (!gatewayUrl) {
    return { ok: false, reason: 'gateway_not_configured', latencyMs: 0 };
  }

  const apiKey = env.GEMINI_API_KEY?.trim() ?? '';
  if (!apiKey) {
    return { ok: false, reason: 'missing_api_key', latencyMs: 0 };
  }

  const model = options.model ?? DEFAULT_GEMINI_MODEL;
  const timeoutMs = options.timeoutMs ?? DEFAULT_GEMINI_TIMEOUT_MS;
  const endpoint = buildGeminiGenerateContentUrl(gatewayUrl, model);
  const startedAt = Date.now();
  const controller = new AbortController();
  const timer = setTimeout(() => {
    controller.abort();
  }, timeoutMs);

  try {
    const generationConfig: Record<string, unknown> = {
      temperature: options.temperature ?? 0.2,
      responseMimeType: 'application/json',
    };
    if (options.responseSchema) {
      generationConfig.responseSchema = options.responseSchema;
    }

    const res = await aiFetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: JSON.stringify({
        systemInstruction: {
          parts: [{ text: options.systemPrompt }],
        },
        contents: [
          {
            role: 'user',
            parts: [{ text: options.userPrompt }],
          },
        ],
        generationConfig,
      }),
      signal: controller.signal,
    });

    const latencyMs = Date.now() - startedAt;

    if (!res.ok) {
      logError('ai_gemini_call_failed', new Error(`HTTP ${res.status}`), {
        userId: options.meta.userId,
        requestId: options.meta.requestId,
        privacyMode: options.meta.privacyMode,
        workflow: options.workflow,
        model,
        status: res.status,
        latencyMs,
        reason: 'http_error',
      });
      return { ok: false, reason: 'http_error', status: res.status, latencyMs };
    }

    const rawBody: unknown = await res.json();
    const { text, usage } = extractGeminiTextAndUsage(rawBody);
    if (!text) {
      logError('ai_gemini_call_failed', new Error('Empty candidate text'), {
        userId: options.meta.userId,
        requestId: options.meta.requestId,
        privacyMode: options.meta.privacyMode,
        workflow: options.workflow,
        model,
        latencyMs,
        reason: 'empty_response',
      });
      return { ok: false, reason: 'empty_response', latencyMs };
    }

    let parsedJson: unknown;
    try {
      parsedJson = JSON.parse(stripJsonCodeFences(text));
    } catch (parseErr) {
      logError('ai_gemini_call_failed', parseErr, {
        userId: options.meta.userId,
        requestId: options.meta.requestId,
        privacyMode: options.meta.privacyMode,
        workflow: options.workflow,
        model,
        latencyMs,
        reason: 'invalid_json',
      });
      return { ok: false, reason: 'invalid_json', latencyMs };
    }

    const validated = options.schema.safeParse(parsedJson);
    if (!validated.success) {
      logError('ai_gemini_call_failed', new Error('Zod validation failed'), {
        userId: options.meta.userId,
        requestId: options.meta.requestId,
        privacyMode: options.meta.privacyMode,
        workflow: options.workflow,
        model,
        latencyMs,
        reason: 'schema_validation_failed',
        issueCount: validated.error.issues.length,
      });
      return { ok: false, reason: 'schema_validation_failed', latencyMs };
    }

    logInfo('ai_gemini_call_succeeded', {
      userId: options.meta.userId,
      requestId: options.meta.requestId,
      privacyMode: options.meta.privacyMode,
      workflow: options.workflow,
      model,
      latencyMs,
      promptTokens: usage.promptTokens,
      candidateTokens: usage.candidateTokens,
      totalTokens: usage.totalTokens,
    });

    return {
      ok: true,
      data: validated.data,
      model,
      latencyMs,
    };
  } catch (err) {
    const latencyMs = Date.now() - startedAt;
    const isAbort = err instanceof Error && err.name === 'AbortError';
    const reason = isAbort ? 'timeout' : 'network_error';
    logError('ai_gemini_call_failed', err, {
      userId: options.meta.userId,
      requestId: options.meta.requestId,
      privacyMode: options.meta.privacyMode,
      workflow: options.workflow,
      model,
      latencyMs,
      reason,
    });
    return { ok: false, reason, latencyMs };
  } finally {
    clearTimeout(timer);
  }
}
