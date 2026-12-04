import { logError, logInfo } from '../lib/logger.js';
import type { AiFetch, AiRequestMeta, SttResult } from '../types.js';
import {
  DEFAULT_GEMINI_MODEL,
  DEFAULT_GEMINI_TIMEOUT_MS,
  buildGeminiGenerateContentUrl,
  extractGeminiTextAndUsage,
} from './gemini.js';

const MAX_STT_AUDIO_BYTES = 2 * 1024 * 1024;
const WHISPER_MODEL = '@cf/openai/whisper-large-v3-turbo';

export function uint8ArrayToBase64(bytes: Uint8Array): string {
  const chunkSize = 8192;
  let binary = '';
  for (let offset = 0; offset < bytes.byteLength; offset += chunkSize) {
    const slice = bytes.subarray(offset, Math.min(offset + chunkSize, bytes.byteLength));
    let chunkStr = '';
    for (let i = 0; i < slice.length; i += 1) {
      chunkStr += String.fromCharCode(slice[i]!);
    }
    binary += chunkStr;
  }
  return btoa(binary);
}

async function transcribeWithGeminiAudio(
  env: Env,
  base64Audio: string,
  mimeType: string,
  meta: AiRequestMeta,
  aiFetch: AiFetch,
): Promise<string | null> {
  const gatewayUrl = env.AI_GATEWAY_URL?.trim() ?? '';
  const apiKey = env.GEMINI_API_KEY?.trim() ?? '';
  if (!gatewayUrl || !apiKey) {
    return null;
  }

  const endpoint = buildGeminiGenerateContentUrl(gatewayUrl, DEFAULT_GEMINI_MODEL);
  const controller = new AbortController();
  const timer = setTimeout(() => {
    controller.abort();
  }, DEFAULT_GEMINI_TIMEOUT_MS);

  try {
    const res = await aiFetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: JSON.stringify({
        contents: [
          {
            role: 'user',
            parts: [
              {
                text: 'Transcribe this brief voice note verbatim into plain text. Return only the spoken words without commentary.',
              },
              {
                inlineData: {
                  mimeType,
                  data: base64Audio,
                },
              },
            ],
          },
        ],
        generationConfig: {
          temperature: 0,
        },
      }),
      signal: controller.signal,
    });

    if (!res.ok) {
      logError('stt_gemini_audio_failed', new Error(`HTTP ${res.status}`), {
        userId: meta.userId,
        requestId: meta.requestId,
        privacyMode: meta.privacyMode,
        status: res.status,
      });
      return null;
    }

    const payload: unknown = await res.json();
    const { text } = extractGeminiTextAndUsage(payload);
    return text && text.trim().length > 0 ? text.trim() : null;
  } catch (err) {
    logError('stt_gemini_audio_failed', err, {
      userId: meta.userId,
      requestId: meta.requestId,
      privacyMode: meta.privacyMode,
    });
    return null;
  } finally {
    clearTimeout(timer);
  }
}

export async function transcribeAudioFromR2(
  env: Env,
  audioR2Key: string,
  meta: AiRequestMeta,
  aiFetch: AiFetch = fetch,
): Promise<SttResult> {
  if (meta.privacyMode === 'on_device_only') {
    return { ok: false, reason: 'privacy_mode_blocked' };
  }

  const object = await env.AUDIO_BUCKET.get(audioR2Key);
  if (!object) {
    return { ok: false, reason: 'audio_not_found' };
  }
  if (object.size === 0) {
    return { ok: false, reason: 'audio_empty' };
  }
  if (object.size > MAX_STT_AUDIO_BYTES) {
    return { ok: false, reason: 'audio_too_large' };
  }

  const buffer = await object.arrayBuffer();
  const bytes = new Uint8Array(buffer);
  if (bytes.byteLength === 0) {
    return { ok: false, reason: 'audio_empty' };
  }
  if (bytes.byteLength > MAX_STT_AUDIO_BYTES) {
    return { ok: false, reason: 'audio_too_large' };
  }

  const base64Audio = uint8ArrayToBase64(bytes);
  const startedAt = Date.now();

  try {
    const whisperResult = await env.AI.run(WHISPER_MODEL, {
      audio: base64Audio,
      task: 'transcribe',
      vad_filter: true,
    });

    const whisperText = typeof whisperResult?.text === 'string' ? whisperResult.text.trim() : '';
    if (whisperText.length > 0) {
      logInfo('stt_transcription_succeeded', {
        userId: meta.userId,
        requestId: meta.requestId,
        privacyMode: meta.privacyMode,
        provider: 'workers_ai_whisper',
        bytes: bytes.byteLength,
        latencyMs: Date.now() - startedAt,
      });
      return {
        ok: true,
        transcript: whisperText,
        provider: 'workers_ai_whisper',
      };
    }
  } catch (err) {
    logError('stt_whisper_failed', err, {
      userId: meta.userId,
      requestId: meta.requestId,
      privacyMode: meta.privacyMode,
      bytes: bytes.byteLength,
      latencyMs: Date.now() - startedAt,
    });
  }

  const mimeType = object.httpMetadata?.contentType ?? 'audio/mp4';
  const geminiStartedAt = Date.now();
  const geminiTranscript = await transcribeWithGeminiAudio(
    env,
    base64Audio,
    mimeType,
    meta,
    aiFetch,
  );
  if (geminiTranscript) {
    logInfo('stt_transcription_succeeded', {
      userId: meta.userId,
      requestId: meta.requestId,
      privacyMode: meta.privacyMode,
      provider: 'gemini_audio',
      bytes: bytes.byteLength,
      latencyMs: Date.now() - geminiStartedAt,
    });
    return {
      ok: true,
      transcript: geminiTranscript,
      provider: 'gemini_audio',
    };
  }

  return { ok: false, reason: 'stt_failed' };
}
