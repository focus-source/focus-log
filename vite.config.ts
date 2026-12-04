import { defineConfig } from 'vite-plus';

export default defineConfig({
  fmt: {
    singleQuote: true,
    semi: true,
    printWidth: 100,
    ignorePatterns: [
      'docs/**',
      'contracts/**',
      '**/.cloudflare/**',
      '**/dist/**',
      '**/coverage/**',
      'apps/mobile/**',
    ],
  },
  lint: {
    ignorePatterns: [
      'docs/**',
      'contracts/**',
      '**/.cloudflare/**',
      '**/dist/**',
      '**/coverage/**',
      'apps/mobile/**',
    ],
    options: {
      typeAware: true,
      typeCheck: true,
    },
    rules: {
      'typescript/no-floating-promises': 'error',
    },
  },
});
