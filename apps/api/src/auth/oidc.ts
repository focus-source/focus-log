import { AppError } from '../lib/errors.js';
import { base64UrlDecode, sha256Hex, timingSafeEqualStrings } from './crypto.js';

export type OidcProvider = 'apple' | 'google';

export interface JwkKey extends JsonWebKey {
  kid?: string;
  use?: string;
  alg?: string;
}

export interface JwksResponse {
  keys: JwkKey[];
}

export type JwksFetcher = (provider: OidcProvider) => Promise<JwksResponse>;

export interface VerifiedOidcClaims {
  provider: OidcProvider;
  subject: string;
  email: string | null;
  emailVerified: boolean;
  name: string | null;
}

interface JwtHeader {
  alg?: string;
  kid?: string;
  typ?: string;
}

interface JwtPayload {
  iss?: string;
  sub?: string;
  aud?: string | string[];
  exp?: number;
  iat?: number;
  nonce?: string;
  email?: string;
  email_verified?: boolean | string;
  name?: string;
}

const PROVIDER_CONFIG: Record<OidcProvider, { jwksUrl: string; issuers: ReadonlyArray<string> }> = {
  apple: {
    jwksUrl: 'https://appleid.apple.com/auth/keys',
    issuers: ['https://appleid.apple.com'],
  },
  google: {
    jwksUrl: 'https://www.googleapis.com/oauth2/v3/certs',
    issuers: ['https://accounts.google.com', 'accounts.google.com'],
  },
};

const decoder = new TextDecoder();

export async function defaultFetchJwks(provider: OidcProvider): Promise<JwksResponse> {
  const { jwksUrl } = PROVIDER_CONFIG[provider];
  const response = await fetch(jwksUrl, {
    cf: { cacheTtl: 3600, cacheEverything: true },
  });
  if (!response.ok) {
    throw new AppError(502, 'OIDC_JWKS_UNAVAILABLE', `Failed to fetch ${provider} JWKS`);
  }
  const body = (await response.json()) as Partial<JwksResponse>;
  if (!Array.isArray(body.keys)) {
    throw new AppError(502, 'OIDC_JWKS_INVALID', `Malformed ${provider} JWKS payload`);
  }
  return { keys: body.keys };
}

function parseAllowedAudiences(raw: string): string[] {
  return raw
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
}

function audienceMatches(aud: string | string[] | undefined, allowed: string[]): boolean {
  if (!aud || allowed.length === 0) {
    return false;
  }
  const values = Array.isArray(aud) ? aud : [aud];
  return values.some((item) => allowed.includes(item));
}

export async function verifyOidcIdToken(params: {
  provider: OidcProvider;
  idToken: string;
  allowedAudiencesRaw: string;
  expectedNonce?: string;
  jwksFetcher?: JwksFetcher;
  nowSec?: number;
}): Promise<VerifiedOidcClaims> {
  const {
    provider,
    idToken,
    allowedAudiencesRaw,
    expectedNonce,
    jwksFetcher = defaultFetchJwks,
    nowSec = Math.floor(Date.now() / 1000),
  } = params;

  const parts = idToken.split('.');
  if (parts.length !== 3) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Malformed OIDC ID token');
  }
  const [headerB64, payloadB64, signatureB64] = parts;
  if (!headerB64 || !payloadB64 || !signatureB64) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Malformed OIDC ID token segments');
  }

  let header: JwtHeader;
  let payload: JwtPayload;
  try {
    header = JSON.parse(decoder.decode(base64UrlDecode(headerB64))) as JwtHeader;
    payload = JSON.parse(decoder.decode(base64UrlDecode(payloadB64))) as JwtPayload;
  } catch {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Unable to decode OIDC ID token');
  }

  if (header.alg !== 'RS256' || !header.kid) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Unsupported OIDC token header');
  }

  const jwks = await jwksFetcher(provider);
  const matchingKey = jwks.keys.find((k) => k.kid === header.kid);
  if (!matchingKey) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'No matching OIDC signing key found');
  }

  const cryptoKey = await crypto.subtle.importKey(
    'jwk',
    matchingKey,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify'],
  );

  const signingInput = new TextEncoder().encode(`${headerB64}.${payloadB64}`);
  const signatureBytes = base64UrlDecode(signatureB64);
  const signatureValid = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5',
    cryptoKey,
    signatureBytes,
    signingInput,
  );
  if (!signatureValid) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'OIDC token signature verification failed');
  }

  const config = PROVIDER_CONFIG[provider];
  if (!payload.iss || !config.issuers.includes(payload.iss)) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Invalid OIDC token issuer');
  }

  const allowedAudiences = parseAllowedAudiences(allowedAudiencesRaw);
  if (!audienceMatches(payload.aud, allowedAudiences)) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'Invalid OIDC token audience');
  }

  if (typeof payload.exp !== 'number' || payload.exp <= nowSec) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'OIDC ID token has expired');
  }

  if (typeof payload.sub !== 'string' || payload.sub.trim().length === 0) {
    throw new AppError(401, 'INVALID_ID_TOKEN', 'OIDC ID token missing subject');
  }

  if (expectedNonce) {
    const tokenNonce = payload.nonce ?? '';
    const hashedExpected = await sha256Hex(expectedNonce);
    const rawMatch = await timingSafeEqualStrings(tokenNonce, expectedNonce);
    const hashMatch = await timingSafeEqualStrings(tokenNonce, hashedExpected);
    if (!rawMatch && !hashMatch) {
      throw new AppError(401, 'INVALID_ID_TOKEN', 'OIDC token nonce mismatch');
    }
  }

  const emailVerified = payload.email_verified === true || payload.email_verified === 'true';

  return {
    provider,
    subject: payload.sub,
    email: typeof payload.email === 'string' ? payload.email : null,
    emailVerified,
    name: typeof payload.name === 'string' ? payload.name : null,
  };
}
