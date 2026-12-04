import { bindings, defineConfig, triggers } from 'cf/config';

export default defineConfig(({ mode }) => {
  const isStaging = mode === 'staging';
  const isProduction = mode === 'production';

  const workerName = isStaging ? 'focus-log-api-staging' : 'focus-log-api';
  const dbName = isStaging ? 'focus-log-db-staging' : 'focus-log-db';
  const audioBucketName = isStaging ? 'focus-log-audio-staging' : 'focus-log-audio';
  const environmentName = isStaging ? 'staging' : isProduction ? 'production' : 'development';
  const traceSampleRate = isStaging ? 1 : 0.1;

  return {
    worker: {
      name: workerName,
      compatibilityDate: '2026-11-27',
      compatibilityFlags: ['nodejs_compat'],
      entrypoint: './src/index.ts',
      env: {
        DB: bindings.d1({ name: dbName }),
        AUDIO_BUCKET: bindings.r2({ name: audioBucketName }),
        AI: bindings.ai(),
        ENVIRONMENT: bindings.text(environmentName),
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
          headSamplingRate: traceSampleRate,
          persist: true,
        },
      },
    },
  };
});
