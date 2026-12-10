import { bindings, defineConfig } from 'cf/config';

export default defineConfig(({ mode }) => {
  const isStaging = mode === 'staging';
  const isProduction = mode === 'production';

  const workerName = isStaging ? 'focus-log-web-staging' : 'focus-log-web';
  const dbName = isStaging ? 'focus-log-web-db-staging' : 'focus-log-web-db';
  const environmentName = isStaging ? 'staging' : isProduction ? 'production' : 'development';
  const siteUrl = isStaging
    ? 'https://staging.focus-log.com'
    : isProduction
      ? 'https://focus-log.com'
      : 'http://localhost:5173';
  const flagshipAppId = process.env.CLOUDFLARE_FLAGSHIP_APP_ID?.trim();

  return {
    worker: {
      name: workerName,
      ...(isProduction ? { domains: ['focus-log.com', 'www.focus-log.com'] } : {}),
      compatibilityDate: '2026-11-27',
      compatibilityFlags: ['nodejs_compat'],
      entrypoint: './src/worker.tsx',
      assets: {
        htmlHandling: 'none',
        notFoundHandling: 'none',
        runWorkerFirst: [
          '/',
          '/index.html',
          '/privacy',
          '/privacy/',
          '/terms',
          '/terms/',
          '/api/*',
          '/robots.txt',
          '/sitemap.xml',
        ],
      },
      env: {
        ASSETS: bindings.assets(),
        FLAGS: bindings.flagship(flagshipAppId ? { id: flagshipAppId } : undefined),
        WAITLIST_DB: bindings.d1({ name: dbName }),
        ENVIRONMENT: bindings.text(environmentName),
        SITE_URL: bindings.text(siteUrl),
        WAITLIST_FLAG_DEFAULT: bindings.text('true'),
        WAITLIST_FLAG_OVERRIDE: bindings.text(''),
        WAITLIST_WEBHOOK_URL: bindings.text(''),
        RATE_LIMIT_SALT: bindings.text('focus-log-waitlist-rate-salt'),
        WAITLIST_RATE_LIMIT_MAX: bindings.text(isProduction ? '15' : isStaging ? '30' : '100'),
      },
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
          headSamplingRate: isStaging ? 1 : 0.1,
          persist: true,
        },
      },
    },
  };
});
