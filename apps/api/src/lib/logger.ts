export type PrivacyModeLevel = 'on_device_only' | 'on_device_preferred' | 'cloud_assisted';

export interface LogContext {
  requestId?: string;
  userId?: string;
  privacyMode?: PrivacyModeLevel;
  [key: string]: unknown;
}

const SENSITIVE_KEYS = new Set([
  'transcript',
  'raw_task_input',
  'task_title',
  'reentry_anchor',
  'ai_summary',
  'ai_reentry_brief',
  'session_objective',
  'title',
  'description',
  'prompt',
  'user_prompt',
  'system_prompt',
  'raw_response',
  'raw_text',
  'token',
  'id_token',
  'refresh_token',
  'access_token',
  'authorization',
  'secret',
  'api_key',
]);

const SAFE_TELEMETRY_KEYS = new Set(['prompttokens', 'candidatetokens', 'totaltokens']);

function redactForPrivacy(
  payload: Record<string, unknown>,
  privacyMode?: PrivacyModeLevel,
): Record<string, unknown> {
  const strict = privacyMode === 'on_device_only' || privacyMode === 'on_device_preferred';
  const cleaned: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(payload)) {
    const lower = key.toLowerCase();
    if (
      !SAFE_TELEMETRY_KEYS.has(lower) &&
      (lower.includes('token') ||
        lower.includes('secret') ||
        lower.includes('password') ||
        lower.includes('authorization') ||
        lower.includes('api_key') ||
        lower.includes('x-goog-api-key') ||
        lower.includes('apikey'))
    ) {
      cleaned[key] = '[REDACTED]';
      continue;
    }
    if (strict && SENSITIVE_KEYS.has(lower)) {
      cleaned[key] = '[OMITTED_BY_PRIVACY_MODE]';
      continue;
    }
    cleaned[key] = value;
  }
  return cleaned;
}

export function logInfo(message: string, context: LogContext = {}): void {
  const { privacyMode, ...rest } = context;
  console.log(
    JSON.stringify({
      level: 'info',
      message,
      timestamp: new Date().toISOString(),
      ...(privacyMode ? { privacyMode } : {}),
      ...redactForPrivacy(rest, privacyMode),
    }),
  );
}

export function logError(message: string, error: unknown, context: LogContext = {}): void {
  const { privacyMode, ...rest } = context;
  const errorMessage = error instanceof Error ? error.message : String(error);
  console.error(
    JSON.stringify({
      level: 'error',
      message,
      error: errorMessage,
      timestamp: new Date().toISOString(),
      ...(privacyMode ? { privacyMode } : {}),
      ...redactForPrivacy(rest, privacyMode),
    }),
  );
}
