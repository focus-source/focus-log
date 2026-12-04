import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cloudflareTest, readD1Migrations } from '@cloudflare/vitest-plugin';
import { defineConfig } from 'vite-plus';

export default defineConfig(async () => {
  const currentDir = path.dirname(fileURLToPath(import.meta.url));
  const migrations = await readD1Migrations(path.join(currentDir, 'migrations'));

  return {
    plugins: [
      cloudflareTest({
        config: true,
        remoteBindings: false,
        miniflare: {
          bindings: {
            TEST_MIGRATIONS: migrations,
            JWT_SIGNING_SECRET: 'test-only-jwt-signing-secret-must-be-at-least-32-bytes',
            GEMINI_API_KEY: 'test-only-gemini-key',
            APPLE_CLIENT_IDS: 'com.focuslog.test',
            GOOGLE_CLIENT_IDS: 'google-client-test.apps.googleusercontent.com',
          },
        },
      }),
    ],
    test: {
      include: ['test/**/*.test.ts'],
      setupFiles: ['./test/apply-migrations.ts'],
      coverage: {
        enabled: true,
        provider: 'v8',
        reporter: ['text', 'lcov'],
        include: ['src/**/*.ts'],
        exclude: ['src/types.ts'],
      },
    },
  };
});
