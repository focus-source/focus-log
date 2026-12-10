import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import { createWebApp } from '../src/worker.js';

describe('SSR Landing Page, SEO Metadata & Flagship UI Gating', () => {
  it('renders semantic HTML5, SEO/OG/Twitter tags, JSON-LD, and waitlist form when Flagship waitlist_enabled is true', async () => {
    const app = createWebApp();
    const res = await app.request(
      'https://focus-log.com/',
      {},
      { ...env, SITE_URL: 'https://focus-log.com', WAITLIST_FLAG_OVERRIDE: 'true' },
    );

    expect(res.status).toBe(200);
    expect(res.headers.get('content-type')).toContain('text/html');
    expect(res.headers.get('set-cookie')).toContain('fl_vid=');

    const html = await res.text();
    expect(html).toContain('<header');
    expect(html).toContain('<main');
    expect(html).toContain('<section');
    expect(html).toContain('<article');
    expect(html).toContain('<footer');

    expect(html).toContain('<title>Focus Log — Adaptive Deep Work');
    expect(html).toContain('<link rel="canonical" href="https://focus-log.com/" />');
    expect(html).toContain('property="og:title"');
    expect(html).toContain('name="twitter:card" content="summary_large_image"');
    expect(html).toContain('application/ld+json');
    expect(html).toContain('SoftwareApplication');

    expect(html).toContain('&lt;300 ms');
    expect(html).toContain('Re-Entry Brief');
    expect(html).toContain('open loops');
    expect(html).toContain('data-testid="waitlist-form-hero"');
    expect(html).toContain('data-testid="waitlist-form-footer"');
    expect(html).toContain('Join Waitlist');
    expect(html).toMatch(/\b5\d{2}\+ builders already queued\./);
  });

  it('hides waitlist forms and shows paused cohort state when Flagship waitlist_enabled is false', async () => {
    const app = createWebApp();
    const res = await app.request(
      'https://focus-log.com/',
      {},
      { ...env, SITE_URL: 'https://focus-log.com', WAITLIST_FLAG_OVERRIDE: 'false' },
    );

    expect(res.status).toBe(200);
    const html = await res.text();
    expect(html).toContain('data-testid="waitlist-paused-hero"');
    expect(html).toContain('data-testid="waitlist-paused-footer"');
    expect(html).not.toContain('data-testid="waitlist-form-hero"');
    expect(html).toContain('See How It Works');
  });

  it('serves /privacy, /terms, /robots.txt, /sitemap.xml, and /api/waitlist/status', async () => {
    const app = createWebApp();

    const privacyRes = await app.request(
      'https://focus-log.com/privacy',
      {},
      { ...env, SITE_URL: 'https://focus-log.com' },
    );
    expect(privacyRes.status).toBe(200);
    expect(await privacyRes.text()).toContain('On-Device Only');

    const termsRes = await app.request(
      'https://focus-log.com/terms',
      {},
      { ...env, SITE_URL: 'https://focus-log.com' },
    );
    expect(termsRes.status).toBe(200);
    expect(await termsRes.text()).toContain('Early Access');

    const robotsRes = await app.request(
      'https://focus-log.com/robots.txt',
      {},
      { ...env, SITE_URL: 'https://focus-log.com' },
    );
    expect(robotsRes.status).toBe(200);
    expect(await robotsRes.text()).toContain('Sitemap: https://focus-log.com/sitemap.xml');

    const sitemapRes = await app.request(
      'https://focus-log.com/sitemap.xml',
      {},
      { ...env, SITE_URL: 'https://focus-log.com' },
    );
    expect(sitemapRes.status).toBe(200);
    expect(await sitemapRes.text()).toContain('<loc>https://focus-log.com/privacy</loc>');

    const statusRes = await app.request(
      'https://focus-log.com/api/waitlist/status',
      {},
      { ...env, WAITLIST_FLAG_OVERRIDE: 'false' },
    );
    expect(statusRes.status).toBe(200);
    const statusBody = (await statusRes.json()) as {
      waitlist_enabled: boolean;
      reason: string;
      waitlist_count: number;
    };
    expect(statusBody.waitlist_enabled).toBe(false);
    expect(statusBody.reason).toBe('OVERRIDE');
    expect(statusBody.waitlist_count).toBeGreaterThanOrEqual(512);
  });

  it('301-redirects www, http, /index.html, and trailing-slash variants to canonical URLs', async () => {
    const app = createWebApp();
    const prodEnv = { ...env, SITE_URL: 'https://focus-log.com' };

    const cases: Array<[string, string]> = [
      ['https://www.focus-log.com/', 'https://focus-log.com/'],
      ['https://www.focus-log.com/privacy?ref=gsc', 'https://focus-log.com/privacy?ref=gsc'],
      ['https://www.focus-log.com/index.html', 'https://focus-log.com/'],
      ['https://focus-log.com/index.html', 'https://focus-log.com/'],
      ['https://focus-log.com/privacy/', 'https://focus-log.com/privacy'],
      ['https://focus-log.com/terms/', 'https://focus-log.com/terms'],
      ['http://focus-log.com/', 'https://focus-log.com/'],
    ];

    for (const [inputUrl, expectedLocation] of cases) {
      const res = await app.request(inputUrl, {}, prodEnv);
      expect(res.status).toBe(301);
      expect(res.headers.get('location')).toBe(expectedLocation);
    }
  });
});
