import type { MiddlewareHandler } from 'hono';
import { errorJson } from '../lib/errors.js';
import type { AppEnv } from '../types.js';
import { verifyAccessJwt } from './crypto.js';

export const requireAuth: MiddlewareHandler<AppEnv> = async (c, next) => {
  const header = c.req.header('Authorization');
  if (!header || !header.startsWith('Bearer ')) {
    return errorJson(c, 401, 'UNAUTHORIZED', 'Missing or invalid Bearer token');
  }

  const token = header.slice('Bearer '.length).trim();
  const payload = await verifyAccessJwt(token, c.env.JWT_SIGNING_SECRET);
  if (!payload) {
    return errorJson(c, 401, 'UNAUTHORIZED', 'Invalid or expired access token');
  }

  c.set('userId', payload.sub);
  await next();
};
