#!/usr/bin/env node
// Renders scenes to seamless video loops, frame-exact, at any size.
// Needs ffmpeg on your PATH (brew install ffmpeg · winget install ffmpeg · apt install ffmpeg).
//
//   npm run render -- deep-bell                      → renders/deep-bell.mp4 (1080×1920, 30 fps, 12 s)
//   npm run render -- --all                          → every scene
//   npm run render -- night-train --loops 2 --fps 60
//   npm run render -- jade-falls --format gif --size 360x640 --fps 15
//   npm run render -- dawn-balloons --still 4        → renders/dawn-balloons.png (frame at 4 s)
//
// Options: --size WxH  --fps N  --loops N  --format mp4|webm|gif|webp  --out DIR  --cpu
// SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
import { spawn, spawnSync } from 'node:child_process';
import { mkdir } from 'node:fs/promises';
import { resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { openPress, parseSize } from './press.mjs';

const { values: opt, positionals: ids } = parseArgs({
  allowPositionals: true,
  options: {
    all: { type: 'boolean', default: false },
    size: { type: 'string', default: '1080x1920' },
    fps: { type: 'string', default: '30' },
    loops: { type: 'string', default: '1' },
    format: { type: 'string', default: 'mp4' },
    out: { type: 'string', default: 'renders' },
    still: { type: 'string' },
    cpu: { type: 'boolean' },
  },
});

const ENCODE = {
  mp4: ['-vf', 'vflip', '-c:v', 'libx264', '-preset', 'slow', '-crf', '18', '-pix_fmt', 'yuv420p', '-movflags', '+faststart'],
  webm: ['-vf', 'vflip', '-c:v', 'libvpx-vp9', '-b:v', '0', '-crf', '28', '-row-mt', '1'],
  gif: ['-filter_complex', 'vflip,split[a][b];[a]palettegen=max_colors=96:stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=3', '-loop', '0'],
  webp: ['-vf', 'vflip', '-c:v', 'libwebp_anim', '-lossless', '0', '-q:v', '60', '-compression_level', '6', '-loop', '0'],
  png: ['-vf', 'vflip', '-frames:v', '1'],
};

const format = opt.still !== undefined ? 'png' : opt.format;
if (!ENCODE[format]) fail(`Unknown --format "${opt.format}". Use mp4, webm, gif or webp.`);
if (spawnSync('ffmpeg', ['-version']).error) fail('ffmpeg was not found. Install it (brew install ffmpeg / winget install ffmpeg / apt install ffmpeg) and try again.');
if (!opt.all && !ids.length) fail('Name a scene (e.g. "npm run render -- deep-bell") or pass --all.');

const size = parseSize(opt.size);
const fps = Number(opt.fps);
const loops = Number(opt.loops);
const press = await openPress({ size, cpu: opt.cpu });
const L = press.woodcut.loopSeconds;
const known = press.woodcut.scenes;
const targets = opt.all ? known.filter((s) => !s.hidden) : ids.map((id) => known.find((s) => s.id === id) || fail(`Unknown scene "${id}". Known: ${known.map((s) => s.id).join(', ')}`));

await mkdir(opt.out, { recursive: true });
console.log(`Renderer: ${press.gpu}`);

for (const scene of targets) {
  const file = resolve(opt.out, `${scene.id}.${format}`);
  const frames = format === 'png' ? 1 : Math.round(L * loops * fps);
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba', '-s', `${size[0]}x${size[1]}`, '-r', String(fps), '-i', '-', ...ENCODE[format], file], { stdio: ['pipe', 'inherit', 'inherit'] });
  const done = new Promise((ok, no) => ff.on('close', (code) => (code === 0 ? ok() : no(new Error(`ffmpeg exited with ${code}`)))));
  const t0 = Date.now();
  for (let i = 0; i < frames; i++) {
    const seconds = format === 'png' ? Number(opt.still) : i / fps;
    const b64 = await press.page.evaluate(([id, s]) => woodcut.frame(id, s), [scene.id, seconds]);
    if (!ff.stdin.write(Buffer.from(b64, 'base64'))) await new Promise((r) => ff.stdin.once('drain', r));
    if (process.stdout.isTTY) process.stdout.write(`\r  ${scene.name}  ${i + 1}/${frames}`);
  }
  ff.stdin.end();
  await done;
  console.log(`\r  ✓ ${scene.name.padEnd(22)} → ${file}  (${((Date.now() - t0) / 1000).toFixed(1)} s)`);
}
await press.close();

function fail(msg) { console.error(`\n  ${msg}\n`); process.exit(1); }
