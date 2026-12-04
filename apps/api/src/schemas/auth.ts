import { z } from '@hono/zod-openapi';
import {
  AuthIdentitySchema,
  PeakFocusWindowSchema,
  PreferredBlockDurationSchema,
  UserRhythmProfileSchema,
  UserSchema,
} from './entities.js';
import { PrivacyModeSchema } from './enums.js';

export const OidcProviderSchema = z.enum(['apple', 'google']).openapi('OidcProvider');

export const AuthExchangeRequestSchema = z
  .object({
    provider: OidcProviderSchema,
    id_token: z.string().min(10),
    nonce: z.string().min(1).optional(),
    display_name: z.string().min(1).max(120).optional(),
    device_id: z.string().min(1).max(120).optional(),
  })
  .openapi('AuthExchangeRequest');

export const AuthSessionResponseSchema = z
  .object({
    access_token: z.string(),
    token_type: z.literal('Bearer'),
    expires_in: z.number().int().positive(),
    refresh_token: z.string(),
    user: UserSchema,
    rhythm_profile: UserRhythmProfileSchema,
    identities: z.array(AuthIdentitySchema),
  })
  .openapi('AuthSessionResponse');

export const AuthLinkRequestSchema = z
  .object({
    provider: OidcProviderSchema,
    id_token: z.string().min(10),
    nonce: z.string().min(1).optional(),
  })
  .openapi('AuthLinkRequest');

export const AuthLinkResponseSchema = z
  .object({
    linked: z.boolean(),
    identities: z.array(AuthIdentitySchema),
  })
  .openapi('AuthLinkResponse');

export const AuthRefreshRequestSchema = z
  .object({
    refresh_token: z.string().min(16),
    device_id: z.string().min(1).max(120).optional(),
  })
  .openapi('AuthRefreshRequest');

export const AuthRefreshResponseSchema = z
  .object({
    access_token: z.string(),
    token_type: z.literal('Bearer'),
    expires_in: z.number().int().positive(),
    refresh_token: z.string(),
  })
  .openapi('AuthRefreshResponse');

export const AuthLogoutRequestSchema = z
  .object({
    refresh_token: z.string().min(16),
  })
  .openapi('AuthLogoutRequest');

export const AuthLogoutResponseSchema = z
  .object({
    revoked: z.boolean(),
  })
  .openapi('AuthLogoutResponse');

export const MeResponseSchema = z
  .object({
    user: UserSchema,
    rhythm_profile: UserRhythmProfileSchema,
    identities: z.array(AuthIdentitySchema),
  })
  .openapi('MeResponse');

export const PatchRhythmProfileRequestSchema = z
  .object({
    privacy_mode: PrivacyModeSchema.optional(),
    audio_retention_days: z.number().int().min(1).max(90).optional(),
    default_blocklist_id: z.string().nullable().optional(),
    peak_focus_windows: z.array(PeakFocusWindowSchema).optional(),
    high_interruption_hours: z.array(z.number().int().min(0).max(23)).optional(),
    preferred_block_by_load: z.record(z.string(), PreferredBlockDurationSchema).optional(),
  })
  .openapi('PatchRhythmProfileRequest');

export const DeleteMeResponseSchema = z
  .object({
    deleted: z.literal(true),
    purged_audio_objects: z.number().int().min(0),
  })
  .openapi('DeleteMeResponse');
