import type { WebPageRoute } from './seo.js';

export interface InitialAppState {
  route: WebPageRoute;
  siteUrl: string;
  waitlistEnabled: boolean;
  flagReason: string;
  waitlistCount: number;
}
