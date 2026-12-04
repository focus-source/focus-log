import type { JwksFetcher } from './auth/oidc.js';
import type { PrivacyModeLevel } from './lib/logger.js';

export type AiFetch = typeof fetch;

export interface AiRequestMeta {
  userId: string;
  requestId?: string;
  privacyMode?: PrivacyModeLevel;
}

export type SttResult =
  | { ok: true; transcript: string; provider: 'workers_ai_whisper' | 'gemini_audio' }
  | { ok: false; reason: string };

export type SttTranscriber = (
  env: Env,
  audioR2Key: string,
  meta: AiRequestMeta,
  aiFetch?: AiFetch,
) => Promise<SttResult>;

export interface AppDeps {
  jwksFetcher?: JwksFetcher;
  aiFetch?: AiFetch;
  sttTranscriber?: SttTranscriber;
}

export interface AppEnv {
  Bindings: Env;
  Variables: {
    userId: string;
    requestId: string;
  };
}
