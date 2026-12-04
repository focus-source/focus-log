import { env } from 'cloudflare:workers';
import { describe, expect, it } from 'vite-plus/test';
import { base64UrlEncode } from '../src/auth/crypto.js';
import type { JwkKey, OidcProvider } from '../src/auth/oidc.js';
import { createApp } from '../src/index.js';

interface TestKeyMaterial {
  privateKey: CryptoKey;
  publicJwk: JwkKey;
}

const encoder = new TextEncoder();

async function createRsaKeyMaterial(kid: string): Promise<TestKeyMaterial> {
  const pair = (await crypto.subtle.generateKey(
    {
      name: 'RSASSA-PKCS1-v1_5',
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]),
      hash: 'SHA-256',
    },
    true,
    ['sign', 'verify'],
  )) as CryptoKeyPair;

  const publicJwk = (await crypto.subtle.exportKey('jwk', pair.publicKey)) as JwkKey;
  publicJwk.kid = kid;
  publicJwk.alg = 'RS256';
  publicJwk.use = 'sig';

  return { privateKey: pair.privateKey, publicJwk };
}

async function signRs256Jwt(
  privateKey: CryptoKey,
  kid: string,
  claims: Record<string, unknown>,
): Promise<string> {
  const header = base64UrlEncode(encoder.encode(JSON.stringify({ alg: 'RS256', kid, typ: 'JWT' })));
  const body = base64UrlEncode(encoder.encode(JSON.stringify(claims)));
  const input = `${header}.${body}`;
  const sig = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', privateKey, encoder.encode(input));
  return `${input}.${base64UrlEncode(new Uint8Array(sig))}`;
}

describe('Auth, OIDC JWKS, Account Linking (QA-01), Rotation & Account Deletion (QA-18)', () => {
  it('exchanges Google token, links Apple Private Relay identity, rotates refresh tokens, and deletes account + R2 audio', async () => {
    const googleKeys = await createRsaKeyMaterial('google-kid-1');
    const appleKeys = await createRsaKeyMaterial('apple-kid-1');

    const app = createApp({
      jwksFetcher: async (provider: OidcProvider) => ({
        keys: [provider === 'google' ? googleKeys.publicJwk : appleKeys.publicJwk],
      }),
    });

    const nowSec = Math.floor(Date.now() / 1000);
    const googleIdToken = await signRs256Jwt(googleKeys.privateKey, 'google-kid-1', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'google-sub-qa01',
      email: 'alex.worker@gmail.com',
      email_verified: true,
      name: 'Alex Maker',
      exp: nowSec + 3600,
    });

    const exchangeRes = await app.request(
      'https://example.com/v1/auth/exchange',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          provider: 'google',
          id_token: googleIdToken,
          device_id: 'pixel-9',
        }),
      },
      env,
    );
    expect(exchangeRes.status).toBe(200);
    const session = (await exchangeRes.json()) as {
      access_token: string;
      refresh_token: string;
      user: { id: string; email: string; display_name: string };
      rhythm_profile: { privacy_mode: string; audio_retention_days: number };
      identities: Array<{ provider: string; provider_subject: string }>;
    };

    expect(session.user.email).toBe('alex.worker@gmail.com');
    expect(session.rhythm_profile.privacy_mode).toBe('on_device_preferred');
    expect(session.rhythm_profile.audio_retention_days).toBe(7);
    expect(session.identities).toHaveLength(1);

    // QA-01: Link Apple identity with Private Relay email to same user
    const appleIdToken = await signRs256Jwt(appleKeys.privateKey, 'apple-kid-1', {
      iss: 'https://appleid.apple.com',
      aud: 'com.focuslog.test',
      sub: 'apple-sub-qa01',
      email: 'relay99@privaterelay.appleid.com',
      email_verified: true,
      nonce: 'client-nonce-123',
      exp: nowSec + 3600,
    });

    const linkRes = await app.request(
      'https://example.com/v1/auth/link',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${session.access_token}`,
        },
        body: JSON.stringify({
          provider: 'apple',
          id_token: appleIdToken,
          nonce: 'client-nonce-123',
        }),
      },
      env,
    );
    expect(linkRes.status).toBe(200);
    const linkedBody = (await linkRes.json()) as {
      linked: boolean;
      identities: Array<{ provider: string; provider_subject: string }>;
    };
    expect(linkedBody.linked).toBe(true);
    expect(linkedBody.identities.map((i) => i.provider)).toEqual(['google', 'apple']);

    // Re-exchanging via Apple resolves to the exact same internal user_id
    const appleExchangeRes = await app.request(
      'https://example.com/v1/auth/exchange',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          provider: 'apple',
          id_token: appleIdToken,
          nonce: 'client-nonce-123',
        }),
      },
      env,
    );
    expect(appleExchangeRes.status).toBe(200);
    const appleSession = (await appleExchangeRes.json()) as { user: { id: string } };
    expect(appleSession.user.id).toBe(session.user.id);

    // Refresh token rotation & reuse detection
    const refreshRes = await app.request(
      'https://example.com/v1/auth/refresh',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refresh_token: session.refresh_token }),
      },
      env,
    );
    expect(refreshRes.status).toBe(200);
    const rotated = (await refreshRes.json()) as {
      access_token: string;
      refresh_token: string;
    };
    expect(rotated.refresh_token).not.toBe(session.refresh_token);

    // Reusing old refresh token must fail with 401 and revoke the rotated family
    const reuseRes = await app.request(
      'https://example.com/v1/auth/refresh',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refresh_token: session.refresh_token }),
      },
      env,
    );
    expect(reuseRes.status).toBe(401);

    const revokedAfterReuseRes = await app.request(
      'https://example.com/v1/auth/refresh',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refresh_token: rotated.refresh_token }),
      },
      env,
    );
    expect(revokedAfterReuseRes.status).toBe(401);

    // Sync a window + interruption and upload audio so QA-18 verifies full purge
    const nowIso = new Date().toISOString();
    const syncRes = await app.request(
      'https://example.com/v1/sync/batch',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${rotated.access_token}`,
        },
        body: JSON.stringify({
          focus_windows: [
            {
              id: 'fw_del_1',
              task_title: 'Deep architecture notes',
              cognitive_load: 'deep_creative',
              energy_level: 'high',
              suggested_focus_sec: 2700,
              suggested_break_sec: 600,
              actual_focus_sec: 1200,
              started_at: nowIso,
              updated_at: nowIso,
            },
          ],
          interruption_logs: [
            {
              id: 'int_del_1',
              focus_window_id: 'fw_del_1',
              duration_sec: 45,
              resumed_session: true,
              created_at: nowIso,
              updated_at: nowIso,
            },
          ],
        }),
      },
      env,
    );
    expect(syncRes.status).toBe(200);

    const uploadRes = await app.request(
      'https://example.com/v1/interruptions/int_del_1/audio',
      {
        method: 'PUT',
        headers: {
          'Content-Type': 'audio/mp4',
          Authorization: `Bearer ${rotated.access_token}`,
        },
        body: new Uint8Array([1, 2, 3, 4, 5]),
      },
      env,
    );
    expect(uploadRes.status).toBe(200);
    const { audio_r2_key } = (await uploadRes.json()) as { audio_r2_key: string };
    expect(await env.AUDIO_BUCKET.get(audio_r2_key)).not.toBeNull();

    // QA-18: Delete account & verify D1 cascade + R2 purge
    const deleteRes = await app.request(
      'https://example.com/v1/me',
      {
        method: 'DELETE',
        headers: { Authorization: `Bearer ${rotated.access_token}` },
      },
      env,
    );
    expect(deleteRes.status).toBe(200);
    const deleteJson = (await deleteRes.json()) as {
      deleted: boolean;
      purged_audio_objects: number;
    };
    expect(deleteJson).toEqual({ deleted: true, purged_audio_objects: 1 });

    expect(await env.AUDIO_BUCKET.get(audio_r2_key)).toBeNull();
    const remainingUser = await env.DB.prepare('SELECT id FROM users WHERE id = ?')
      .bind(session.user.id)
      .first();
    const remainingWindows = await env.DB.prepare('SELECT id FROM focus_windows WHERE user_id = ?')
      .bind(session.user.id)
      .all();
    expect(remainingUser).toBeNull();
    expect(remainingWindows.results).toHaveLength(0);
  });

  it('rejects invalid OIDC claims and prevents linking an identity owned by another user', async () => {
    const googleKeys = await createRsaKeyMaterial('google-kid-2');
    const app = createApp({
      jwksFetcher: async () => ({ keys: [googleKeys.publicJwk] }),
    });

    const nowSec = Math.floor(Date.now() / 1000);
    const expiredToken = await signRs256Jwt(googleKeys.privateKey, 'google-kid-2', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'sub-expired',
      exp: nowSec - 60,
    });
    const badRes = await app.request(
      'https://example.com/v1/auth/exchange',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ provider: 'google', id_token: expiredToken }),
      },
      env,
    );
    expect(badRes.status).toBe(401);

    const user1Token = await signRs256Jwt(googleKeys.privateKey, 'google-kid-2', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'sub-user-1',
      exp: nowSec + 3600,
    });
    const user2Token = await signRs256Jwt(googleKeys.privateKey, 'google-kid-2', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'sub-user-2',
      exp: nowSec + 3600,
    });

    const ex1 = (await (
      await app.request(
        'https://example.com/v1/auth/exchange',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ provider: 'google', id_token: user1Token }),
        },
        env,
      )
    ).json()) as { access_token: string };

    const conflictLink = await app.request(
      'https://example.com/v1/auth/link',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${ex1.access_token}`,
        },
        body: JSON.stringify({ provider: 'google', id_token: user2Token }),
      },
      env,
    );
    // user2 hasn't been created yet so linking succeeds first, then creating a 3rd user cannot steal it
    expect(conflictLink.status).toBe(200);

    const user3Token = await signRs256Jwt(googleKeys.privateKey, 'google-kid-2', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'sub-user-3',
      exp: nowSec + 3600,
    });
    const ex3 = (await (
      await app.request(
        'https://example.com/v1/auth/exchange',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ provider: 'google', id_token: user3Token }),
        },
        env,
      )
    ).json()) as { access_token: string };

    const stealRes = await app.request(
      'https://example.com/v1/auth/link',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${ex3.access_token}`,
        },
        body: JSON.stringify({ provider: 'google', id_token: user2Token }),
      },
      env,
    );
    expect(stealRes.status).toBe(409);
  });

  it('revokes refresh token on POST /v1/auth/logout', async () => {
    const googleKeys = await createRsaKeyMaterial('google-kid-logout');
    const app = createApp({
      jwksFetcher: async () => ({ keys: [googleKeys.publicJwk] }),
    });

    const nowSec = Math.floor(Date.now() / 1000);
    const token = await signRs256Jwt(googleKeys.privateKey, 'google-kid-logout', {
      iss: 'https://accounts.google.com',
      aud: 'google-client-test.apps.googleusercontent.com',
      sub: 'sub-logout-user',
      exp: nowSec + 3600,
    });

    const exchangeRes = await app.request(
      'https://example.com/v1/auth/exchange',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ provider: 'google', id_token: token }),
      },
      env,
    );
    expect(exchangeRes.status).toBe(200);
    const session = (await exchangeRes.json()) as {
      access_token: string;
      refresh_token: string;
    };

    const logoutRes = await app.request(
      'https://example.com/v1/auth/logout',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${session.access_token}`,
        },
        body: JSON.stringify({ refresh_token: session.refresh_token }),
      },
      env,
    );
    expect(logoutRes.status).toBe(200);
    expect(await logoutRes.json()).toEqual({ revoked: true });

    const refreshAfterLogout = await app.request(
      'https://example.com/v1/auth/refresh',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refresh_token: session.refresh_token }),
      },
      env,
    );
    expect(refreshAfterLogout.status).toBe(401);
  });
});
