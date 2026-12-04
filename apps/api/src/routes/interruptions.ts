import { OpenAPIHono, createRoute, z } from '@hono/zod-openapi';
import { enrichInterruption } from '../ai/pipelines.js';
import { generateId } from '../auth/crypto.js';
import { requireAuth } from '../auth/middleware.js';
import { errorJson } from '../lib/errors.js';
import { logInfo } from '../lib/logger.js';
import {
  type DbFocusWindowRow,
  type DbInterruptionLogRow,
  type DbOpenLoopRow,
  type DbUserRhythmProfileRow,
  mapInterruptionLogRow,
  mapOpenLoopRow,
} from '../lib/mappers.js';
import { EnrichInterruptionRequestSchema } from '../schemas/ai.js';
import { ApiErrorSchema } from '../schemas/entities.js';
import { AudioUploadResponseSchema, EnrichInterruptionResponseSchema } from '../schemas/reports.js';
import type { AppDeps, AppEnv } from '../types.js';

const MAX_AUDIO_BYTES = 2 * 1024 * 1024;

const ALLOWED_AUDIO_MIME_EXT: Record<string, string> = {
  'audio/mp4': 'm4a',
  'audio/m4a': 'm4a',
  'audio/x-m4a': 'm4a',
  'audio/aac': 'aac',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/webm': 'webm',
  'audio/ogg': 'ogg',
  'audio/mpeg': 'mp3',
  'application/octet-stream': 'bin',
};

const IdParamSchema = z.object({
  id: z.string().min(1),
});

async function readBoundedStream(
  stream: ReadableStream<Uint8Array> | null,
  maxBytes: number,
): Promise<{ ok: true; data: Uint8Array } | { ok: false; reason: 'too_large' | 'empty' }> {
  if (!stream) {
    return { ok: false, reason: 'empty' };
  }

  const reader = stream.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;

  while (true) {
    const { done, value } = await reader.read();
    if (done) {
      break;
    }
    if (!value || value.byteLength === 0) {
      continue;
    }
    total += value.byteLength;
    if (total > maxBytes) {
      await reader.cancel();
      return { ok: false, reason: 'too_large' };
    }
    chunks.push(value);
  }

  if (total === 0) {
    return { ok: false, reason: 'empty' };
  }

  const combined = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    combined.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return { ok: true, data: combined };
}

const uploadAudioRoute = createRoute({
  method: 'put',
  path: '/v1/interruptions/{id}/audio',
  tags: ['Interruptions'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
    body: {
      required: true,
      content: {
        'audio/mp4': { schema: z.string().openapi({ format: 'binary' }) },
        'audio/wav': { schema: z.string().openapi({ format: 'binary' }) },
        'audio/webm': { schema: z.string().openapi({ format: 'binary' }) },
        'application/octet-stream': { schema: z.string().openapi({ format: 'binary' }) },
      },
    },
  },
  responses: {
    200: {
      description: 'Audio uploaded to R2 for interruption log',
      content: { 'application/json': { schema: AudioUploadResponseSchema } },
    },
    400: {
      description: 'Unsupported media type or empty audio body',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    403: {
      description: 'Blocked by privacy_mode = on_device_only',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Interruption log not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    413: {
      description: 'Audio exceeds maximum allowed size (2 MiB)',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

const enrichInterruptionRoute = createRoute({
  method: 'post',
  path: '/v1/interruptions/{id}/enrich',
  tags: ['Interruptions'],
  security: [{ BearerAuth: [] }],
  request: {
    params: IdParamSchema,
    body: {
      required: true,
      content: { 'application/json': { schema: EnrichInterruptionRequestSchema } },
    },
  },
  responses: {
    200: {
      description: 'Parsed interruption summary, open loops, and re-entry brief',
      content: { 'application/json': { schema: EnrichInterruptionResponseSchema } },
    },
    400: {
      description: 'Transcript missing',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    401: {
      description: 'Unauthorized',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    403: {
      description: 'Blocked by privacy_mode = on_device_only',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
    404: {
      description: 'Interruption log not found',
      content: { 'application/json': { schema: ApiErrorSchema } },
    },
  },
});

export function registerInterruptionRoutes(app: OpenAPIHono<AppEnv>, deps: AppDeps = {}): void {
  app.use('/v1/interruptions/*', requireAuth);

  app.openapi(uploadAudioRoute, async (c) => {
    const userId = c.get('userId');
    const { id } = c.req.valid('param');

    const profileRow = await c.env.DB.prepare(
      'SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?',
    )
      .bind(userId)
      .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>();

    if (profileRow?.privacy_mode === 'on_device_only') {
      return errorJson(
        c,
        403,
        'PRIVACY_MODE_BLOCKED',
        'Cloud audio upload is disabled when privacy_mode is on_device_only',
      );
    }

    const intr = await c.env.DB.prepare(
      'SELECT id FROM interruption_logs WHERE id = ? AND user_id = ? AND deleted_at IS NULL',
    )
      .bind(id, userId)
      .first<{ id: string }>();

    if (!intr) {
      return errorJson(c, 404, 'INTERRUPTION_NOT_FOUND', 'Interruption log not found');
    }

    const rawContentType = c.req.header('content-type') ?? 'application/octet-stream';
    const baseMime = rawContentType.split(';')[0]?.trim().toLowerCase() ?? '';
    const ext = ALLOWED_AUDIO_MIME_EXT[baseMime];
    if (!ext) {
      return errorJson(
        c,
        400,
        'UNSUPPORTED_MEDIA_TYPE',
        `Unsupported audio MIME type: ${baseMime}`,
      );
    }

    const contentLengthHeader = c.req.header('content-length');
    if (contentLengthHeader) {
      const declaredBytes = Number(contentLengthHeader);
      if (Number.isFinite(declaredBytes) && declaredBytes > MAX_AUDIO_BYTES) {
        return errorJson(c, 413, 'PAYLOAD_TOO_LARGE', 'Audio payload exceeds 2 MiB limit');
      }
    }

    const readResult = await readBoundedStream(c.req.raw.body, MAX_AUDIO_BYTES);
    if (!readResult.ok) {
      if (readResult.reason === 'too_large') {
        return errorJson(c, 413, 'PAYLOAD_TOO_LARGE', 'Audio payload exceeds 2 MiB limit');
      }
      return errorJson(c, 400, 'EMPTY_AUDIO_BODY', 'Audio body must not be empty');
    }

    const r2Key = `audio/${userId}/${id}.${ext}`;
    await c.env.AUDIO_BUCKET.put(r2Key, readResult.data, {
      httpMetadata: { contentType: baseMime },
    });

    const nowIso = new Date().toISOString();
    await c.env.DB.prepare(
      `UPDATE interruption_logs
       SET audio_r2_key = ?, updated_at = ?
       WHERE id = ? AND user_id = ?`,
    )
      .bind(r2Key, nowIso, id, userId)
      .run();

    logInfo('interruption_audio_uploaded', {
      userId,
      privacyMode: profileRow?.privacy_mode,
      interruptionId: id,
      bytesWritten: readResult.data.byteLength,
    });

    return c.json(
      {
        interruption_log_id: id,
        audio_r2_key: r2Key,
        bytes_written: readResult.data.byteLength,
        content_type: baseMime,
      },
      200,
    );
  });

  app.openapi(enrichInterruptionRoute, async (c) => {
    const userId = c.get('userId');
    const requestId = c.get('requestId');
    const { id } = c.req.valid('param');
    const body = c.req.valid('json');

    const profileRow = await c.env.DB.prepare(
      'SELECT privacy_mode FROM user_rhythm_profiles WHERE user_id = ?',
    )
      .bind(userId)
      .first<Pick<DbUserRhythmProfileRow, 'privacy_mode'>>();

    if (profileRow?.privacy_mode === 'on_device_only') {
      return errorJson(
        c,
        403,
        'PRIVACY_MODE_BLOCKED',
        'Cloud interruption enrichment is disabled when privacy_mode is on_device_only',
      );
    }

    const intrRow = await c.env.DB.prepare(
      'SELECT * FROM interruption_logs WHERE id = ? AND user_id = ? AND deleted_at IS NULL',
    )
      .bind(id, userId)
      .first<DbInterruptionLogRow>();

    if (!intrRow) {
      return errorJson(c, 404, 'INTERRUPTION_NOT_FOUND', 'Interruption log not found');
    }

    const windowRow = await c.env.DB.prepare(
      'SELECT * FROM focus_windows WHERE id = ? AND user_id = ?',
    )
      .bind(intrRow.focus_window_id, userId)
      .first<DbFocusWindowRow>();

    const enrichResult = await enrichInterruption(
      c.env,
      {
        transcript: body.transcript ?? intrRow.transcript,
        audio_r2_key: intrRow.audio_r2_key,
        task_title: windowRow?.task_title ?? 'Focus session',
        session_objective: windowRow?.ai_suggested_objective ?? windowRow?.task_title ?? null,
        cognitive_load: windowRow?.cognitive_load ?? 'analytical',
        remaining_focus_sec: body.remaining_focus_sec,
        interruption_elapsed_sec: body.interruption_elapsed_sec,
      },
      {
        userId,
        requestId,
        privacyMode: profileRow?.privacy_mode,
      },
      deps,
    );

    if (!enrichResult.ok) {
      return errorJson(
        c,
        400,
        'TRANSCRIPT_REQUIRED',
        'A transcript is required when cloud audio transcription is unavailable',
      );
    }

    const { transcript, parsed, source, sttSource } = enrichResult;
    const nowIso = new Date().toISOString();

    await c.env.DB.prepare(
      `UPDATE interruption_logs
       SET transcript = ?,
           ai_category = ?,
           ai_summary = ?,
           ai_extracted_todos_json = ?,
           ai_reentry_brief = ?,
           updated_at = ?
       WHERE id = ? AND user_id = ?`,
    )
      .bind(
        transcript,
        parsed.ai_category,
        parsed.ai_summary,
        JSON.stringify(parsed.ai_extracted_todos),
        parsed.ai_reentry_brief,
        nowIso,
        id,
        userId,
      )
      .run();

    const existingLoops = await c.env.DB.prepare(
      'SELECT * FROM open_loops WHERE interruption_log_id = ? AND user_id = ? AND deleted_at IS NULL',
    )
      .bind(id, userId)
      .all<DbOpenLoopRow>();

    const existingTitles = new Set(existingLoops.results.map((l) => l.title.toLowerCase()));
    for (const todo of parsed.ai_extracted_todos) {
      if (existingTitles.has(todo.title.toLowerCase())) {
        continue;
      }
      await c.env.DB.prepare(
        `INSERT INTO open_loops (
           id, user_id, interruption_log_id, focus_window_id, title, due_hint,
           status, scheduled_window_id, created_at, updated_at, deleted_at
         ) VALUES (?, ?, ?, ?, ?, ?, 'open', NULL, ?, ?, NULL)`,
      )
        .bind(
          generateId('loop'),
          userId,
          id,
          intrRow.focus_window_id,
          todo.title,
          todo.due_hint,
          nowIso,
          nowIso,
        )
        .run();
      existingTitles.add(todo.title.toLowerCase());
    }

    const [updatedIntr, updatedLoops] = await Promise.all([
      c.env.DB.prepare('SELECT * FROM interruption_logs WHERE id = ?')
        .bind(id)
        .first<DbInterruptionLogRow>(),
      c.env.DB.prepare(
        'SELECT * FROM open_loops WHERE interruption_log_id = ? AND user_id = ? AND deleted_at IS NULL ORDER BY created_at ASC',
      )
        .bind(id, userId)
        .all<DbOpenLoopRow>(),
    ]);

    logInfo('interruption_enriched', {
      userId,
      requestId,
      privacyMode: profileRow?.privacy_mode,
      interruptionId: id,
      source,
      sttSource,
      transcript,
      ai_category: parsed.ai_category,
      todosExtracted: parsed.ai_extracted_todos.length,
    });

    return c.json(
      {
        interruption_log: mapInterruptionLogRow(updatedIntr!),
        open_loops: updatedLoops.results.map(mapOpenLoopRow),
      },
      200,
    );
  });
}
