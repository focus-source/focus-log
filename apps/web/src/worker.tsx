import { Hono, type Context } from 'hono';
import { renderToString } from 'react-dom/server';
import { AppRoot } from './components/LandingPage.js';
import type { InitialAppState } from './lib/app-state.js';
import {
  VISITOR_COOKIE_NAME,
  evaluateWaitlistFlag,
  resolveVisitorTargetingKey,
} from './lib/flags.js';
import { logError } from './lib/logger.js';
import { buildSeoHeadTags, type WebPageRoute } from './lib/seo.js';
import {
  WaitlistSubmitSchema,
  getWaitlistCount,
  submitWaitlistSignup,
  toDisplayedWaitlistCount,
} from './lib/waitlist.js';

const FALLBACK_HTML_SHELL = `<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <!--ssr-head-->
  </head>
  <body>
    <div id="root"><!--ssr-html--></div>
    <script id="__FOCUSLOG_STATE__" type="application/json"><!--ssr-state--></script>
  </body>
</html>`;

async function loadHtmlTemplate(env: Env, requestUrl: string): Promise<string> {
  if (!env.ASSETS) {
    return FALLBACK_HTML_SHELL;
  }
  try {
    const assetUrl = new URL('/index.html', requestUrl);
    const res = await env.ASSETS.fetch(new Request(assetUrl.toString()));
    if (res.ok) {
      return await res.text();
    }
  } catch {
    // Fallback shell used in isolated Worker tests where client assets are omitted.
  }
  return FALLBACK_HTML_SHELL;
}

function getSafeSiteUrl(env: Env, requestUrl: string): string {
  const configured = env.SITE_URL?.trim();
  if (configured && configured.length > 0) {
    return configured.replace(/\/+$/, '');
  }
  return new URL(requestUrl).origin;
}

function resolveCanonicalRedirectUrl(requestUrl: string, siteUrl: string): string | null {
  const req = new URL(requestUrl);
  let canonical: URL;
  try {
    canonical = new URL(siteUrl);
  } catch {
    return null;
  }

  const reqHost = req.hostname.toLowerCase();
  const canonicalHost = canonical.hostname.toLowerCase();
  const isWwwVariant = reqHost === `www.${canonicalHost}`;
  const isInsecureSameHost =
    canonical.protocol === 'https:' && req.protocol === 'http:' && reqHost === canonicalHost;

  let normalizedPath = req.pathname;
  if (normalizedPath === '/index.html') {
    normalizedPath = '/';
  } else if (
    normalizedPath.length > 1 &&
    normalizedPath.endsWith('/') &&
    !normalizedPath.startsWith('/api/')
  ) {
    normalizedPath = normalizedPath.replace(/\/+$/, '');
  }

  const pathChanged = normalizedPath !== req.pathname;
  if (!isWwwVariant && !isInsecureSameHost && !pathChanged) {
    return null;
  }

  const targetOrigin = isWwwVariant || isInsecureSameHost ? canonical.origin : req.origin;
  return `${targetOrigin}${normalizedPath}${req.search}`;
}

function appendVisitorCookie(
  c: Context<{ Bindings: Env }>,
  targetingKey: string,
  isNew: boolean,
): void {
  if (!isNew) {
    return;
  }
  c.header(
    'Set-Cookie',
    `${VISITOR_COOKIE_NAME}=${encodeURIComponent(targetingKey)}; Path=/; HttpOnly; SameSite=Lax; Max-Age=2592000`,
    { append: true },
  );
}

async function renderSsrPage(
  c: Context<{ Bindings: Env }>,
  route: WebPageRoute,
): Promise<Response> {
  const { targetingKey, isNew } = resolveVisitorTargetingKey(c.req.header('Cookie'));
  const [flag, actualWaitlistCount, template] = await Promise.all([
    evaluateWaitlistFlag(c.env, { targetingKey }),
    getWaitlistCount(c.env.WAITLIST_DB),
    loadHtmlTemplate(c.env, c.req.url),
  ]);

  const siteUrl = getSafeSiteUrl(c.env, c.req.url);
  const initialState: InitialAppState = {
    route,
    siteUrl,
    waitlistEnabled: flag.enabled,
    flagReason: flag.reason,
    waitlistCount: toDisplayedWaitlistCount(actualWaitlistCount),
  };

  const seoHead = buildSeoHeadTags(siteUrl, route);
  const appHtml = renderToString(<AppRoot initialState={initialState} />);
  const serializedState = JSON.stringify(initialState).replaceAll('<', '\\u003c');

  const html = template
    .replace('<!--ssr-head-->', seoHead)
    .replace('<!--ssr-html-->', appHtml)
    .replace('<!--ssr-state-->', serializedState);

  appendVisitorCookie(c, targetingKey, isNew);
  c.header('Cache-Control', 'private, no-cache');
  return c.html(html, 200);
}

export function createWebApp(): Hono<{ Bindings: Env }> {
  const app = new Hono<{ Bindings: Env }>();

  app.onError((err, c) => {
    logError('unhandled_web_error', err, { path: c.req.path, method: c.req.method });
    return c.json(
      { error: { code: 'INTERNAL_SERVER_ERROR', message: 'An unexpected error occurred.' } },
      500,
    );
  });

  app.use('*', async (c, next) => {
    if (c.req.method === 'GET' || c.req.method === 'HEAD') {
      const siteUrl = getSafeSiteUrl(c.env, c.req.url);
      const redirectTo = resolveCanonicalRedirectUrl(c.req.url, siteUrl);
      if (redirectTo) {
        return c.redirect(redirectTo, 301);
      }
    }
    await next();
  });

  app.get('/', (c) => renderSsrPage(c, '/'));
  app.get('/privacy', (c) => renderSsrPage(c, '/privacy'));
  app.get('/terms', (c) => renderSsrPage(c, '/terms'));

  app.get('/robots.txt', (c) => {
    const siteUrl = getSafeSiteUrl(c.env, c.req.url);
    return c.text(
      `User-agent: *\nAllow: /\nDisallow: /api/\n\nSitemap: ${siteUrl}/sitemap.xml\n`,
      200,
    );
  });

  app.get('/sitemap.xml', (c) => {
    const siteUrl = getSafeSiteUrl(c.env, c.req.url);
    const urls = ['/', '/privacy', '/terms']
      .map(
        (path) =>
          `  <url><loc>${siteUrl}${path}</loc><changefreq>weekly</changefreq><priority>${path === '/' ? '1.0' : '0.4'}</priority></url>`,
      )
      .join('\n');

    return c.body(
      `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`,
      200,
      { 'Content-Type': 'application/xml; charset=utf-8' },
    );
  });

  app.get('/api/waitlist/status', async (c) => {
    const { targetingKey, isNew } = resolveVisitorTargetingKey(c.req.header('Cookie'));
    const [flag, actualWaitlistCount] = await Promise.all([
      evaluateWaitlistFlag(c.env, { targetingKey }),
      getWaitlistCount(c.env.WAITLIST_DB),
    ]);
    appendVisitorCookie(c, targetingKey, isNew);
    return c.json({
      waitlist_enabled: flag.enabled,
      reason: flag.reason,
      waitlist_count: toDisplayedWaitlistCount(actualWaitlistCount),
    });
  });

  app.post('/api/waitlist', async (c) => {
    const { targetingKey, isNew } = resolveVisitorTargetingKey(c.req.header('Cookie'));
    appendVisitorCookie(c, targetingKey, isNew);

    const flag = await evaluateWaitlistFlag(c.env, { targetingKey });
    if (!flag.enabled) {
      return c.json(
        {
          error: {
            code: 'WAITLIST_DISABLED',
            message: 'The early access waitlist is currently paused.',
          },
        },
        503,
      );
    }

    let rawBody: unknown;
    try {
      rawBody = await c.req.json();
    } catch {
      return c.json(
        { error: { code: 'INVALID_JSON', message: 'Request body must be valid JSON.' } },
        400,
      );
    }

    const parsed = WaitlistSubmitSchema.safeParse(rawBody);
    if (!parsed.success) {
      return c.json(
        {
          error: {
            code: 'VALIDATION_ERROR',
            message: parsed.error.issues[0]?.message ?? 'Invalid waitlist signup input.',
          },
        },
        400,
      );
    }

    const clientIp =
      c.req.header('CF-Connecting-IP') ??
      c.req.header('X-Forwarded-For')?.split(',')[0]?.trim() ??
      '127.0.0.1';

    let waitUntil: ((promise: Promise<unknown>) => void) | undefined;
    try {
      const execCtx = c.executionCtx;
      waitUntil = (promise: Promise<unknown>) => execCtx.waitUntil(promise);
    } catch {
      waitUntil = undefined;
    }

    const rawRateMax: string | undefined = c.env.WAITLIST_RATE_LIMIT_MAX;
    const parsedRateMax = Number.parseInt(rawRateMax ?? '', 10);
    const maxRateLimitAttempts =
      Number.isFinite(parsedRateMax) && parsedRateMax > 0 ? parsedRateMax : undefined;

    const outcome = await submitWaitlistSignup({
      db: c.env.WAITLIST_DB,
      input: parsed.data,
      clientIp,
      rateLimitSalt: c.env.RATE_LIMIT_SALT ?? 'focus-log-waitlist-rate-salt',
      maxRateLimitAttempts,
      webhookUrl: c.env.WAITLIST_WEBHOOK_URL,
      waitUntil,
    });

    if (outcome.kind === 'honeypot_ignored') {
      return c.json(
        {
          status: 'joined',
          referralCode: outcome.referralCode,
          platform: outcome.platform,
        },
        200,
      );
    }

    if (outcome.kind === 'too_fast') {
      return c.json(
        {
          error: {
            code: 'SUBMISSION_TOO_FAST',
            message: outcome.message,
          },
        },
        400,
      );
    }

    if (outcome.kind === 'rate_limited') {
      c.header('Retry-After', String(outcome.retryAfterSec));
      return c.json(
        {
          error: {
            code: 'RATE_LIMITED',
            message: 'Too many signup attempts. Please try again shortly.',
          },
        },
        429,
      );
    }

    if (outcome.kind === 'already_joined') {
      return c.json(
        {
          status: 'already_joined',
          referralCode: outcome.referralCode,
          platform: outcome.platform,
        },
        200,
      );
    }

    return c.json(
      {
        status: 'joined',
        referralCode: outcome.referralCode,
        platform: outcome.platform,
        waitlistPosition: outcome.waitlistPosition,
      },
      201,
    );
  });

  return app;
}

const app = createWebApp();
export default app;
