// Shared helper for the CLI tools: serve the repo, open it in headless Chromium
// in render mode, and hand back the page with window.woodcut ready.
// SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
import { serve } from './serve.mjs';

export function parseSize(value = '1080x1920') {
  const m = /^(\d+)x(\d+)$/.exec(value);
  if (!m) throw new Error(`--size must look like 1080x1920, got "${value}"`);
  return [Number(m[1]), Number(m[2])];
}

/**
 * @param {{ size: [number, number], cpu?: boolean }} opts
 * cpu: force the SwiftShader software renderer (default on Linux, where CI has no GPU).
 */
export async function openPress({ size, cpu = process.platform === 'linux' }) {
  let chromium;
  try {
    ({ chromium } = await import('playwright'));
  } catch {
    throw new Error('Playwright is missing. Run "npm install" then "npx playwright install chromium".');
  }
  const args = ['--ignore-gpu-blocklist', '--enable-unsafe-swiftshader'];
  if (cpu) args.push('--use-gl=angle', '--use-angle=swiftshader');

  const server = await serve();
  const browser = await chromium.launch({ args });
  const [w, h] = size;
  const page = await browser.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: 1 });
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  await page.goto(`${server.url}/index.html?render&size=${w}x${h}`);
  await page.waitForFunction(() => globalThis.woodcut || globalThis.woodcutError, null, { timeout: 30_000 });
  const fatal = await page.evaluate(() => globalThis.woodcutError);
  if (fatal || errors.length) throw new Error(fatal || errors.join('\n'));

  const gpu = await page.evaluate(() => {
    const gl = document.querySelector('canvas').getContext('webgl2');
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    return ext ? gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
  });

  return {
    page,
    gpu,
    woodcut: await page.evaluate(() => ({ loopSeconds: woodcut.loopSeconds, scenes: woodcut.scenes })),
    async close() { await browser.close(); await server.close(); },
  };
}
