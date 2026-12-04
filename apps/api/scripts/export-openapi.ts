import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { OPENAPI_CONFIG, createApp } from '../src/index.js';

const currentDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(currentDir, '../../..');
const outDir = path.join(repoRoot, 'contracts');
const outFile = path.join(outDir, 'openapi.json');

const app = createApp();
const doc = app.getOpenAPIDocument(OPENAPI_CONFIG);

await mkdir(outDir, { recursive: true });
await writeFile(outFile, `${JSON.stringify(doc, null, 2)}\n`, 'utf8');
console.log(`Exported OpenAPI ${doc.openapi} spec to ${outFile}`);
