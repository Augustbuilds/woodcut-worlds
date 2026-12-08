// ─────────────────────────────────────────────────────────────────────────────
//  Template plate  ·  scenes/_template.glsl
//  Copy this file to start a new scene. It already obeys the contract:
//  9:16 frame, 12-second seamless loop, 3–6 inks, everything carved with lines().
//  SPDX-License-Identifier: MIT · © 2026 Innocrafted / Augustbuilds
// ─────────────────────────────────────────────────────────────────────────────

// 1 · Inks. Pick one paper, one or two colours, one ink. Nothing else.
const vec3 PAPER = vec3(.97, .92, .80);
const vec3 HUE   = vec3(.86, .36, .24);
const vec3 INK   = vec3(.08, .06, .05);

const float H = -.12;            // horizon / waterline
const vec2  SUN = vec2(.0, .08);

float ridge(float x) { return H + .05 + .07 * fbm(vec2(x * 3., 1.)); }

void main() {
  vec2 fc = gl_FragCoord.xy;
  vec2 p = (fc - .5 * R) / R.y;
  T = TAU * t / L;

  // 2 · Sky: paper dots on ink, denser near the sun.
  float glow = exp(-length(p - SUN) * 4.);
  vec3 col = mix(INK, PAPER, stip(fc, .08 + .8 * glow));

  // 3 · A sun carved with rings that breathe once per loop (integer multiple of T).
  float sd = length(p - SUN);
  if (sd < .09) col = mix(PAPER, HUE, lines(sd * 240. - sin(T), .3));

  // 4 · A hill whose lines follow its own ridge — the "contour carving" trick.
  float r = ridge(p.x);
  if (p.y < r && p.y > H) {
    float shade = clamp(.5 + (ridge(p.x + .01) - r) * 40., 0., 1.);
    col = mix(HUE, INK, lines((r - p.y) * 220., 1. - shade));
  }

  // 5 · Water: perspective lines, rippled with integer multiples of T.
  if (p.y < H) {
    float w = H - p.y;
    float rip = sin(p.x * 60. + w * 250. - T * 3.);
    float sunPath = exp(-abs(p.x - SUN.x + rip * .01) / (.01 + w * .1));
    col = mix(mix(PAPER, HUE, sunPath), INK, lines(-log(w + .003) * 22. + rip * .12, .45 - sunPath * .35));
  }

  O = vec4(finish(col, fc, p), 1.);
}
