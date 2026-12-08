#!/usr/bin/env node
// Compiles every scene in a real browser, catches blank frames, and
// (with --previews) writes a still of each to docs/previews/<id>.jpg.
//
//   npm run check                 # compile + sanity-check all scenes
//   npm run previews              # same, and refresh the README stills
//   npm run check -- deep-bell    # just one scene
// SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
import { mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { openPress } from './press.mjs';

const argv = process.argv.slice(2);
const previews = argv.includes('--previews');
const only = argv.filter((a) => !a.startsWith('--'));
const root = fileURLToPath(new URL('..', import.meta.url));

const size = previews ? [540, 960] : [270, 480];
const press = await openPress({ size, cpu: argv.includes('--cpu') || undefined });
console.log(`Renderer: ${press.gpu}\n`);

const scenes = press.woodcut.scenes.filter((s) => !only.length || only.includes(s.id));
if (!scenes.length) { console.error(`No scene matches: ${only.join(', ')}`); process.exit(1); }
if (previews) await mkdir(root + 'docs/previews', { recursive: true });

let failed = 0;
for (const { id, name } of scenes) {
  const t0 = Date.now();
  try {
    await press.page.evaluate((sid) => woodcut.compile(sid), id);
    const L = press.woodcut.loopSeconds;
    for (const at of [0, L / 3, (2 * L) / 3]) {
      const s = await press.page.evaluate(([sid, sec]) => woodcut.stats(sid, sec), [id, at]);
      if (s.spread < 4) throw new Error(`frame at ${at.toFixed(1)}s looks blank (luma spread ${s.spread.toFixed(2)})`);
    }
    if (previews) {
      await press.page.evaluate(([sid, sec]) => woodcut.stats(sid, sec), [id, 2]);
      await press.page.locator('canvas').screenshot({ path: `${root}docs/previews/${id}.jpg`, type: 'jpeg', quality: 88 });
    }
    console.log(`  ✓ ${name.padEnd(22)} ${String(Date.now() - t0).padStart(5)} ms`);
  } catch (err) {
    failed++;
    const msg = String(err.message)
      .replace(/^page\.evaluate: (Error: )?/, '')
      .split('\n').filter((l) => !/^\s+at /.test(l)).join('\n');
    console.log(`  ✗ ${name}\n${msg.replace(/^/gm, '      ')}`);
  }
}
await press.close();
console.log(failed ? `\n${failed} scene(s) failed.` : `\nAll ${scenes.length} scenes compile and draw.`);
process.exit(failed ? 1 : 0);
