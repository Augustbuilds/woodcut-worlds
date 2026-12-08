#version 300 es
// ─────────────────────────────────────────────────────────────────────────────
//  Woodcut Worlds · common.glsl — the engraving toolkit
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
//
//  Every scene ("plate") is this file + one file from /scenes, compiled as a
//  single WebGL2 fragment shader that paints the whole 9:16 frame.
//
//  Contract every plate can rely on:
//    R  — canvas size in pixels (uniform vec2)
//    t  — seconds into the loop, 0 ≤ t < L (uniform float)
//    T  — the same moment as an angle, 0 ≤ T < 2π (set it first in main)
//    O  — the output colour
//  Coordinates: p = (gl_FragCoord.xy - .5*R) / R.y  →  x ≈ ±0.28, y = ±0.5
// ─────────────────────────────────────────────────────────────────────────────
precision highp float;

uniform vec2 R;
uniform float t;
out vec4 O;

#define TAU 6.28318530718
#define PI  3.14159265

const float L = 12.;   // loop length in seconds — keep in sync with scenes.json
float T;               // = TAU * t / L. Only use integer multiples of T for a seamless loop.

// ── Randomness ──────────────────────────────────────────────────────────────
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float h11(float x) { return fract(sin(x * 127.1) * 43758.5453); }

// Value noise and 4-octave fractal noise, range ≈ 0..1
float vn(vec2 p) {
  vec2 i = floor(p), f = fract(p);
  f = f * f * (3. - 2. * f);
  return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x),
             mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
  float s = 0., a = .5;
  for (int i = 0; i < 4; i++) { s += a * vn(p); p = p * 2.03 + 17.1; a *= .5; }
  return s;
}

// ── Print primitives ────────────────────────────────────────────────────────
// lines(): THE engraving primitive.
//   ph — a "phase" field; one carved line per whole unit of ph.
//        p.y*200. gives horizontal lines, -sdf*200. gives lines that follow a shape.
//   c  — ink coverage 0..1 (0 = bare paper, 1 = solid ink). Drive it with shade.
//   Returns 1 where ink sits, antialiased via fwidth.
float lines(float ph, float c) {
  c = clamp(c, 0., 1.15);
  float d = abs(fract(ph) - .5);
  float w = fwidth(ph) * .8;
  return (1. - smoothstep(c * .5 - w, c * .5 + w, d)) * smoothstep(0., .06, c);
}

// stip(): stipple. Returns 1 (a paper dot) with probability `dens` on a fixed grain.
float stip(vec2 fc, float dens) {
  float cell = max(1., R.y / 700.);
  return step(h21(floor(fc / cell)), dens);
}

// halft(): 45° halftone dot screen. f = dots per unit, c = ink coverage 0..1.
float halft(vec2 p, float f, float c);

// ── Shapes (signed distance: < 0 inside) ────────────────────────────────────
float sdE(vec2 p, vec2 r) { return (length(p / r) - 1.) * min(r.x, r.y); }              // ellipse (approx.)
float sdSeg(vec2 p, vec2 a, vec2 b) {                                                    // segment
  vec2 pa = p - a, ba = b - a;
  float h = clamp(dot(pa, ba) / dot(ba, ba), 0., 1.);
  return length(pa - ba * h);
}
float smin(float a, float b, float k) {                                                  // smooth union
  float h = clamp(.5 + .5 * (b - a) / k, 0., 1.);
  return mix(b, a, h) - k * h * (1. - h);
}
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }

// Voronoi edge distance (F2 - F1): small near cell borders — plates, cracks, scales.
float vor(vec2 x) {
  vec2 i = floor(x), f = fract(x);
  float d1 = 8., d2 = 8.;
  for (int j = -1; j <= 1; j++)
    for (int k = -1; k <= 1; k++) {
      vec2 b = vec2(k, j);
      vec2 r = b + vec2(h21(i + b), h21(i + b + 7.3)) * .8 + .1 - f;
      float d = dot(r, r);
      if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
    }
  return sqrt(d2) - sqrt(d1);
}

float halft(vec2 p, float f, float c) {
  vec2 q = rot(.785) * p * f;
  float r = length(fract(q) - .5);
  float rad = sqrt(clamp(c, 0., 1.)) * .72;
  float w = fwidth(r);
  return 1. - smoothstep(rad - w, rad + w, r);
}

// ── Finish ──────────────────────────────────────────────────────────────────
// Paper grain + soft vignette. Call last: O = vec4(finish(col, fc, p), 1.);
vec3 finish(vec3 col, vec2 fc, vec2 p) {
  col *= .93 + .07 * vn(fc * .55);
  return col * (1. - .28 * smoothstep(.3, .75, length(p * vec2(1.5, 1.))));
}

// ─────────────────────────── scene code follows ─────────────────────────────
