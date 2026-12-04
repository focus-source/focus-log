export type WebPageRoute = '/' | '/privacy' | '/terms';

export interface SeoConfig {
  siteUrl: string;
  route: WebPageRoute;
  title: string;
  description: string;
}

const ROUTE_META: Record<WebPageRoute, { title: string; description: string }> = {
  '/': {
    title: 'Focus Log — Adaptive Deep Work & <300 ms Voice Interruption Recovery',
    description:
      'Adapt focus windows and restorative breaks to your cognitive load and energy, capture interruptions in <300 ms by voice, extract open loops, and resume flow with AI Re-Entry Briefs.',
  },
  '/privacy': {
    title: 'Privacy & On-Device Principles — Focus Log',
    description:
      'How Focus Log protects your attention and data with on-device processing options, transparent OS permissions, and auto-expiring voice captures.',
  },
  '/terms': {
    title: 'Terms & Early Access — Focus Log',
    description:
      'Focus Log early access waitlist terms, non-punitive session design principles, and acceptable use.',
  },
};

function escapeAttr(value: string): string {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('"', '&quot;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
}

export function buildSeoHeadTags(siteUrl: string, route: WebPageRoute): string {
  const normalizedSite = siteUrl.replace(/\/+$/, '');
  const canonicalUrl = route === '/' ? `${normalizedSite}/` : `${normalizedSite}${route}`;
  const ogImage = `${normalizedSite}/og-cover.svg`;
  const meta = ROUTE_META[route];

  const jsonLd = {
    '@context': 'https://schema.org',
    '@graph': [
      {
        '@type': 'WebPage',
        '@id': `${canonicalUrl}#webpage`,
        url: canonicalUrl,
        name: meta.title,
        description: meta.description,
        inLanguage: 'en-US',
      },
      {
        '@type': 'SoftwareApplication',
        name: 'Focus Log',
        applicationCategory: 'ProductivityApplication',
        operatingSystem: 'iOS, Android',
        description:
          'AI-assisted mobile focus companion with adaptive focus windows, app blocking, <300 ms voice interruption capture, open-loop extraction, and AI Re-Entry Briefs.',
        url: `${normalizedSite}/`,
        image: ogImage,
        featureList: [
          'Cognitive-load and energy-adaptive focus windows',
          '<300 ms voice interruption logging',
          'Automatic open-loop to-do extraction',
          'AI Re-Entry Briefs for fast flow recovery',
          'Non-screen restorative break coaching with anti-scroll nudges',
          'On-device privacy mode and auto-expiring audio',
        ],
      },
    ],
  };

  const safeJsonLd = JSON.stringify(jsonLd).replaceAll('<', '\\u003c');

  return [
    `<title>${escapeAttr(meta.title)}</title>`,
    `<meta name="description" content="${escapeAttr(meta.description)}" />`,
    `<meta name="robots" content="index, follow" />`,
    `<link rel="canonical" href="${escapeAttr(canonicalUrl)}" />`,
    `<link rel="icon" href="/favicon.svg" type="image/svg+xml" />`,
    `<meta property="og:type" content="website" />`,
    `<meta property="og:site_name" content="Focus Log" />`,
    `<meta property="og:title" content="${escapeAttr(meta.title)}" />`,
    `<meta property="og:description" content="${escapeAttr(meta.description)}" />`,
    `<meta property="og:url" content="${escapeAttr(canonicalUrl)}" />`,
    `<meta property="og:image" content="${escapeAttr(ogImage)}" />`,
    `<meta name="twitter:card" content="summary_large_image" />`,
    `<meta name="twitter:title" content="${escapeAttr(meta.title)}" />`,
    `<meta name="twitter:description" content="${escapeAttr(meta.description)}" />`,
    `<meta name="twitter:image" content="${escapeAttr(ogImage)}" />`,
    `<script type="application/ld+json">${safeJsonLd}</script>`,
  ].join('\n    ');
}
