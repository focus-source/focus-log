import { bindings, defineConfig, triggers } from 'cf/config';

export default defineConfig({
  worker: {
    name: 'focus-log-api',
    compatibilityDate: '2026-11-27',
    compatibilityFlags: ['nodejs_compat'],
    entrypoint: './src/index.ts',
    env: {
      DB: bindings.d1({ name: 'focus-log-db' }),
      AUDIO_BUCKET: bindings.r2({ name: 'focus-log-audio' }),
      AI: bindings.ai(),
      ENVIRONMENT: bindings.text('development'),
      APPLE_CLIENT_IDS: bindings.text('com.focuslog.app'),
      GOOGLE_CLIENT_IDS: bindings.text('focus-log-google-client-id'),
      AI_GATEWAY_URL: bindings.text(''),
      JWT_SIGNING_SECRET: bindings.secret(),
      GEMINI_API_KEY: bindings.secret(),
    },
    triggers: [
      triggers.scheduled({ schedule: '0 * * * *' }),
      triggers.scheduled({ schedule: '0 3 * * *' }),
    ],
    observability: {
      enabled: true,
      redactQueryString: true,
      logs: {
        enabled: true,
        headSamplingRate: 1,
        invocationLogs: true,
        persist: true,
      },
      traces: {
        enabled: true,
        headSamplingRate: 0.1,
        persist: true,
      },
    },
  },
});
