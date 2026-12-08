/*!
 * Woodcut Worlds — engine.js
 * Runs GLSL "plates" full-frame in WebGL2. Two modes:
 *   gallery (default) — swipe / arrow keys between scenes, #scene-id in the URL
 *   ?render           — no UI, fixed size, deterministic frames for tools/*.mjs
 * SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
 */

const VERT = `#version 300 es
in vec2 a;
void main() { gl_Position = vec4(a, 0., 1.); }`;

const query = new URLSearchParams(location.search);
const canvas = document.querySelector('canvas');
const errorBox = document.getElementById('error');

/** Toolkit, manifest and scene sources: inlined by `npm run build`, fetched in dev. */
async function loadSources() {
  if (globalThis.__WOODCUT__) return globalThis.__WOODCUT__;
  const text = async (path) => {
    const res = await fetch(path);
    if (!res.ok) throw new Error(`Could not load ${path} (${res.status}).`);
    return res.text();
  };
  try {
    const manifest = JSON.parse(await text('src/scenes.json'));
    const common = await text('src/common.glsl');
    const scenes = await Promise.all(
      manifest.scenes.map(async (s) => ({ ...s, source: await text(`scenes/${s.file}`) })),
    );
    return { loopSeconds: manifest.loopSeconds, common, scenes };
  } catch (err) {
    if (location.protocol === 'file:') {
      throw new Error('Browsers block loading shader files from file://.\nRun "npm run dev", or open dist/index.html after "npm run build".');
    }
    throw err;
  }
}

/** A tiny printing press: one full-screen triangle, one program per scene. */
class Press {
  constructor(target, { preserve = false } = {}) {
    const gl = target.getContext('webgl2', { antialias: false, preserveDrawingBuffer: preserve });
    if (!gl) throw new Error('WebGL2 is not available in this browser. Try a recent Chrome, Safari, Edge or Firefox.');
    this.gl = gl;
    this.canvas = target;
    this.programs = new Map();
    this.vert = this.#shader(gl.VERTEX_SHADER, VERT);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    gl.enableVertexAttribArray(0);
    gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
  }

  /** Compile a shader; map error line numbers back to the scene file. */
  #shader(type, source, offset = 0, file = '') {
    const gl = this.gl;
    const shader = gl.createShader(type);
    gl.shaderSource(shader, source);
    gl.compileShader(shader);
    if (gl.getShaderParameter(shader, gl.COMPILE_STATUS)) return shader;
    const log = (gl.getShaderInfoLog(shader) || 'Unknown compile error').replace(/0:(\d+):/g, (_, n) => {
      const line = Number(n) - offset;
      return line > 0 ? `${file}:${line}:` : `src/common.glsl:${n}:`;
    });
    gl.deleteShader(shader);
    throw new Error(log.trim());
  }

  compile(scene, common) {
    const cached = this.programs.get(scene.id);
    if (cached) return cached;
    const gl = this.gl;
    const head = common.trimEnd() + '\n';
    const offset = head.split('\n').length - 1;
    const frag = this.#shader(gl.FRAGMENT_SHADER, head + scene.source, offset, `scenes/${scene.file}`);
    const program = gl.createProgram();
    gl.attachShader(program, this.vert);
    gl.attachShader(program, frag);
    gl.bindAttribLocation(program, 0, 'a');
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program));
    const entry = { program, R: gl.getUniformLocation(program, 'R'), t: gl.getUniformLocation(program, 't') };
    this.programs.set(scene.id, entry);
    return entry;
  }

  draw(entry, seconds) {
    const { gl, canvas: c } = this;
    gl.useProgram(entry.program);
    gl.viewport(0, 0, c.width, c.height);
    gl.uniform2f(entry.R, c.width, c.height);
    gl.uniform1f(entry.t, seconds);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  pixels() {
    const { gl, canvas: c } = this;
    const out = new Uint8Array(c.width * c.height * 4);
    gl.readPixels(0, 0, c.width, c.height, gl.RGBA, gl.UNSIGNED_BYTE, out);
    return out;
  }
}

function showError(message) {
  errorBox.textContent = message;
  errorBox.hidden = false;
}

function toBase64(bytes) {
  let s = '';
  for (let i = 0; i < bytes.length; i += 0x8000) s += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000));
  return btoa(s);
}

/* ── Render mode: used by tools/check.mjs and tools/render.mjs ─────────────── */
function startRenderMode(src) {
  const [w, h] = (query.get('size') || '1080x1920').split('x').map(Number);
  canvas.width = w;
  canvas.height = h;
  document.body.classList.add('render');
  const press = new Press(canvas, { preserve: true });
  const byId = new Map(src.scenes.map((s) => [s.id, s]));
  const need = (id) => {
    const scene = byId.get(id);
    if (!scene) throw new Error(`Unknown scene "${id}"`);
    return scene;
  };
  const draw = (id, seconds) => press.draw(press.compile(need(id), src.common), seconds % src.loopSeconds);

  globalThis.woodcut = {
    loopSeconds: src.loopSeconds,
    size: [w, h],
    scenes: src.scenes.map(({ id, name, hidden = false }) => ({ id, name, hidden })),
    /** Compile only; throws with a mapped error message. */
    compile: (id) => { press.compile(need(id), src.common); return true; },
    /** Draw one frame and return raw RGBA (bottom-up rows) as base64. */
    frame: (id, seconds) => { draw(id, seconds); return toBase64(press.pixels()); },
    /** Draw one frame and return luminance mean / spread, so blank frames can be caught. */
    stats: (id, seconds) => {
      draw(id, seconds);
      const px = press.pixels();
      let sum = 0, sq = 0, n = 0;
      for (let i = 0; i < px.length; i += 4 * 97) {
        const y = 0.2126 * px[i] + 0.7152 * px[i + 1] + 0.0722 * px[i + 2];
        sum += y; sq += y * y; n++;
      }
      const mean = sum / n;
      return { mean, spread: Math.sqrt(Math.max(sq / n - mean * mean, 0)) };
    },
  };
}

/* ── Optional analytics: GoatCounter, cookie-free, off unless configured ───── */
function startAnalytics() {
  const code = document.querySelector('meta[name="woodcut:goatcounter"]')?.content.trim();
  if (!code || location.protocol !== 'https:') return;
  globalThis.goatcounter = { no_onload: true };
  const s = document.createElement('script');
  s.async = true;
  s.src = 'https://gc.zgo.at/count.js';
  s.dataset.goatcounter = `https://${code}.goatcounter.com/count`;
  document.head.append(s);
}

/** Count an event, e.g. a copied prompt. No-op when analytics is off. */
function countEvent(path, title) {
  globalThis.goatcounter?.count?.({ path, title, event: true });
}

/** Count one view of a scene, e.g. "/#night-train", so you can see which plates people open. */
function countScene(scene) {
  const send = () => globalThis.goatcounter?.count?.({ path: `${location.pathname}#${scene.id}`, title: scene.name });
  if (globalThis.goatcounter?.count) send();
  else setTimeout(send, 1500);
}

/* ── Gallery mode ──────────────────────────────────────────────────────────── */
function startGallery(src) {
  const press = new Press(canvas);
  const visible = src.scenes.filter((s) => !s.hidden);
  const ui = document.getElementById('ui');
  const label = document.getElementById('label');
  const dots = document.getElementById('dots');
  dots.innerHTML = visible.map((s) => `<button type="button" aria-label="${s.name}"></button>`).join('');
  [...dots.children].forEach((b, i) => b.addEventListener('click', () => { location.hash = visible[i].id; }));

  let scene = null;
  let entry = null;
  let start = performance.now();
  let pausedAt = null;
  let hideTimer;

  // Controls fade out so screen recordings stay clean; any touch, mouse move or key brings them back.
  // They stay longer on the first visit so new visitors find the Prompt button.
  const graceUntil = performance.now() + 7000;
  const reveal = () => {
    ui.classList.remove('hide');
    clearTimeout(hideTimer);
    const delay = Math.max(2500, graceUntil - performance.now());
    hideTimer = setTimeout(() => { if (sheet.hidden) ui.classList.add('hide'); }, delay);
  };

  // Style-prompt sheet: lets anyone copy a plain-English prompt for their own AI tool.
  const sheet = document.getElementById('sheet');
  const sheetTitle = document.getElementById('sheet-title');
  const sheetText = document.getElementById('sheet-text');
  const copyBtn = document.getElementById('copy');
  const fillSheet = () => {
    sheetTitle.textContent = `${scene.name} — style prompt`;
    sheetText.value = scene.stylePrompt || 'This plate has no style prompt yet.';
    copyBtn.textContent = 'Copy prompt';
  };
  const openSheet = () => { fillSheet(); sheet.hidden = false; copyBtn.focus(); };
  const closeSheet = () => { sheet.hidden = true; document.getElementById('prompt').focus(); reveal(); };
  document.getElementById('prompt').addEventListener('click', openSheet);
  document.getElementById('sheet-close').addEventListener('click', closeSheet);
  sheet.addEventListener('click', (e) => { if (e.target === sheet) closeSheet(); });
  copyBtn.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(sheetText.value);
    } catch {
      sheetText.select();
      document.execCommand('copy');
    }
    copyBtn.textContent = 'Copied ✓';
    countEvent(`copy-prompt/${scene.id}`, `Copied prompt: ${scene.name}`);
  });

  const select = (next) => {
    scene = next;
    start = performance.now();
    pausedAt = null;
    label.textContent = scene.name;
    document.title = `${scene.name} · Woodcut Worlds`;
    [...dots.children].forEach((b, i) => b.setAttribute('aria-current', visible[i] === scene ? 'true' : 'false'));
    countScene(scene);
    if (!sheet.hidden) fillSheet();
    try {
      entry = press.compile(scene, src.common);
      errorBox.hidden = true;
    } catch (err) {
      entry = null;
      showError(`${scene.name}\n\n${err.message}`);
    }
    reveal();
  };

  const fromHash = () => src.scenes.find((s) => s.id === location.hash.slice(1)) || visible[0];
  const step = (d) => {
    const i = Math.max(visible.indexOf(scene), 0);
    location.hash = visible[(i + d + visible.length) % visible.length].id;
  };

  addEventListener('hashchange', () => select(fromHash()));
  document.getElementById('prev').addEventListener('click', () => step(-1));
  document.getElementById('next').addEventListener('click', () => step(1));
  addEventListener('keydown', (e) => {
    if (!sheet.hidden) { if (e.key === 'Escape') closeSheet(); return; }
    if (e.key === 'ArrowRight') step(1);
    else if (e.key === 'ArrowLeft') step(-1);
    else if (e.key === ' ') {
      e.preventDefault();
      if (pausedAt === null) pausedAt = performance.now();
      else { start += performance.now() - pausedAt; pausedAt = null; }
    }
    reveal();
  });
  addEventListener('pointermove', reveal);
  let downX = null;
  canvas.addEventListener('pointerdown', (e) => { downX = e.clientX; reveal(); });
  canvas.addEventListener('pointerup', (e) => {
    if (downX !== null && Math.abs(e.clientX - downX) > 40) step(e.clientX < downX ? 1 : -1);
    downX = null;
  });

  const fit = () => {
    let h = innerHeight;
    let w = (h * 9) / 16;
    if (w > innerWidth) { w = innerWidth; h = (w * 16) / 9; }
    canvas.style.width = `${w}px`;
    canvas.style.height = `${h}px`;
    const dpr = Math.min(devicePixelRatio || 1, 2);
    let W = Math.round(w * dpr);
    let H = Math.round(h * dpr);
    if (W > 1080) { H = Math.round((H * 1080) / W); W = 1080; }
    canvas.width = W;
    canvas.height = H;
  };
  addEventListener('resize', fit);
  fit();
  select(fromHash());

  const tick = (now) => {
    if (entry) press.draw(entry, (((pausedAt ?? now) - start) / 1000) % src.loopSeconds);
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}

loadSources()
  .then((src) => {
    if (query.has('render')) return startRenderMode(src);
    startAnalytics();
    return startGallery(src);
  })
  .catch((err) => {
    showError(err.message);
    globalThis.woodcutError = err.message;
  });
