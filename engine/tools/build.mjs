#!/usr/bin/env node
// Bundles the gallery into one self-contained file: dist/index.html
// (no server needed — double-click it, host it anywhere, or deploy to GitHub Pages).
// SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const read = (p) => readFile(root + p, 'utf8');

const manifest = JSON.parse(await read('src/scenes.json'));
const bundle = {
  loopSeconds: manifest.loopSeconds,
  common: await read('src/common.glsl'),
  scenes: await Promise.all(manifest.scenes.map(async (s) => ({ ...s, source: await read(`scenes/${s.file}`) }))),
};

const html = await read('index.html');
const engine = await read('src/engine.js');
const marker = /<!-- woodcut:engine -->\s*<script type="module" src="src\/engine\.js"><\/script>/;
if (!marker.test(html)) throw new Error('index.html is missing the <!-- woodcut:engine --> marker.');

const data = JSON.stringify(bundle).replace(/<\//g, '<\\/');
const out = html.replace(marker, () =>
  `<script>globalThis.__WOODCUT__ = ${data};</script>\n<script type="module">\n${engine.replace(/<\//g, '<\\/')}\n</script>`);

await mkdir(root + 'dist', { recursive: true });
await writeFile(root + 'dist/index.html', out);
console.log(`dist/index.html  ${(out.length / 1024).toFixed(1)} KB  ·  ${bundle.scenes.length} scenes`);
