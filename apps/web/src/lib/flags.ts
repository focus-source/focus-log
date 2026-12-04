import { logError, logInfo } from './logger.js';

export const WAITLIST_FLAG_KEY = 'waitlist_enabled';
export const VISITOR_COOKIE_NAME = 'fl_vid';

const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export interface FlagEvaluationResult {
  enabled: boolean;
  reason: string;
  errorCode?: string;
}

export function resolveVisitorTargetingKey(cookieHeader: string | undefined): {
  targetingKey: string;
  isNew: boolean;
} {
  if (cookieHeader) {
    const parts = cookieHeader.split(';');
    for (const part of parts) {
      const [rawKey, ...rest] = part.trim().split('=');
      if (rawKey === VISITOR_COOKIE_NAME) {
        const candidate = decodeURIComponent(rest.join('=').trim());
        if (UUID_REGEX.test(candidate)) {
          return { targetingKey: candidate, isNew: false };
        }
      }
    }
  }
  return { targetingKey: crypto.randomUUID(), isNew: true };
}

export async function evaluateWaitlistFlag(
  env: Env,
  context: { targetingKey: string },
): Promise<FlagEvaluationResult> {
  const rawDefault: string | undefined = env.WAITLIST_FLAG_DEFAULT;
  const defaultEnabled = rawDefault !== 'false';
  const rawOverride: string | undefined = env.WAITLIST_FLAG_OVERRIDE;
  const override = rawOverride?.trim().toLowerCase();

  if (override === 'true' || override === 'false') {
    const enabled = override === 'true';
    logInfo('flag_evaluated', {
      key: WAITLIST_FLAG_KEY,
      value: enabled,
      reason: 'OVERRIDE',
    });
    return { enabled, reason: 'OVERRIDE' };
  }

  if (!env.FLAGS) {
    logInfo('flag_evaluated', {
      key: WAITLIST_FLAG_KEY,
      value: defaultEnabled,
      reason: 'BINDING_UNAVAILABLE',
    });
    return { enabled: defaultEnabled, reason: 'BINDING_UNAVAILABLE' };
  }

  try {
    const details = await env.FLAGS.getBooleanDetails(WAITLIST_FLAG_KEY, defaultEnabled, {
      targetingKey: context.targetingKey,
      environment: env.ENVIRONMENT ?? 'development',
    });
    const reason = details.reason ?? 'FLAGSHIP';
    logInfo('flag_evaluated', {
      key: WAITLIST_FLAG_KEY,
      value: details.value,
      reason,
      ...(details.errorCode ? { errorCode: details.errorCode } : {}),
    });
    return {
      enabled: details.value,
      reason,
      ...(details.errorCode ? { errorCode: details.errorCode } : {}),
    };
  } catch (err) {
    logError('flag_evaluation_failed', err, { key: WAITLIST_FLAG_KEY });
    return { enabled: defaultEnabled, reason: 'ERROR_FALLBACK' };
  }
}
