# How the plates are carved

Every frame is one fragment shader asking, for each pixel: *is there ink here?*
A real woodcut has no grey — only ink and paper. Tone comes from **how much** of the
surface is carved away, and **which direction** the cuts run. These plates do the same.

- [1 · The one primitive: `lines()`](#1--the-one-primitive-lines)
- [2 · Make the lines follow the form](#2--make-the-lines-follow-the-form)
- [3 · Shade from a fake normal](#3--shade-from-a-fake-normal)
- [4 · Stipple, halftone, cross-hatch](#4--stipple-halftone-cross-hatch)
- [5 · The seamless-loop rule](#5--the-seamless-loop-rule)
- [6 · Painter's order and SDFs](#6--painters-order-and-sdfs)
- [7 · Performance](#7--performance)

---

## 1 · The one primitive: `lines()`

```glsl
float lines(float ph, float c);   // 1 where ink sits
```

- `ph` is a **phase field**: one carved line for every whole unit. `p.y * 200.` is 200
  horizontal lines per frame height.
- `c` is **coverage**, 0..1. At `c = .2` the lines are hairlines; at `c = .9` they almost
  merge into solid ink. Drive it with darkness: `c = 1. - shade`.
- It antialiases itself with `fwidth`, so lines stay crisp at any resolution.

```glsl
col = mix(PAPER, INK, lines(p.y * 200., 1. - shade));
```

That one line *is* the whole look. Everything else is choosing `ph` and `c` well.

## 2 · Make the lines follow the form

The difference between "stripes" and "engraving" is that an engraver's cuts **wrap the
object**. Pick `ph` so its contours run along the surface:

| Surface | Phase field | Used in |
|---|---|---|
| Any SDF shape | `-sdf * 210. + fbm(p*9.) * 2.4` — lines parallel to the outline, with wood-grain wobble | Turtle shell, boulders |
| Ridge / terrace | `(ridge(x) - p.y) * 220.` — lines parallel to the skyline | Dawn hills |
| Water in perspective | `-log(depthBelowHorizon) * 24.` — spacing grows toward you | Every lake |
| Cylinder | `asin(u) * 4.` with `u = -1..1` across — lines bunch at the edges | Lighthouse |
| Leaf | `along * 15. - abs(across) / width * 3.` — chevron veins | Jade leaves |
| Sphere bands | `asin(latitude) * 9. + wobble` | Ringed planet |
| Rings | `length(p - c) * 300.` | Suns, rings, ripples |
| Rock strata | `p.y * 300. + fbm(p * vec2(4., 9.)) * 2.` | Canyon walls |

## 3 · Shade from a fake normal

For any SDF `d(p)`, two extra samples give a gradient; pretend the inside bulges toward you:

```glsl
vec2  g   = vec2(sdf(p + vec2(e,0)) - d, sdf(p + vec2(0,e)) - d) / e;
float dep = clamp(-d / .09, 0., 1.);               // 0 at the edge, 1 deep inside
vec3  n   = normalize(vec3(g * (1. - dep) * 1.4, .2 + dep));
float shade = clamp(dot(n, normalize(vec3(-.55, .6, .55))), 0., 1.);
```

Add light sources as extra terms: `shade += exp(-length(p - lamp) * 7.) * .55;` — nearby
surfaces get thinner lines, which reads as glow without any glow.

## 4 · Stipple, halftone, cross-hatch

| Tool | Call | Best for |
|---|---|---|
| **Stipple** | `mix(INK, PAPER, stip(fc, brightness))` | Night skies, mist, smoke, light cones |
| **Halftone** | `mix(LIGHT, INK, halft(p, 95., coverage))` | Big tonal fields: underwater, haze |
| **Cross-hatch** | `max(lines(dot(p,A)*150., c), lines(dot(p,B)*150., c - .5))` | Cliffs, deep shadow — the second set only appears in the darks |
| **Voronoi seams** | `1. - smoothstep(.04, .11, vor(uv))` | Shell plates, cracked earth, scales |

## 5 · The seamless-loop rule

The loop is 12 s and `T = TAU * t / L` runs 0 → 2π. A motion loops perfectly only if it
returns to the same state at `T = 2π`:

| ✓ Loops | ✗ Jumps |
|---|---|
| `sin(T * 3.)` | `sin(T * 2.5)` |
| `sin(t * TAU / 4.)` (= `sin(3T)`) | `sin(t)` |
| `fract(t / L * 2. + offset)` | `fract(t * .37)` |
| `fbm(p * 8. + vec2(cos(T), sin(T)) * .5)` | `fbm(p * 8. + vec2(0., t))` |
| A train from x = −0.40 to x = +0.86 (off-frame both ends) | A train that wraps while on screen |

Rotations work the same way: 28 sun rays that rotate one ray-width per loop
(`angle * 28. / TAU + t / L`) look like continuous rotation.

## 6 · Painter's order and SDFs

Each plate is a stack of `if (inside) col = …;` blocks from back to front — sky, far
hills, hero, water, near objects, foreground framing. Shapes are signed distances
(`sdE` ellipses, `sdSeg` capsules) joined with `min` (hard) or `smin` (soft, organic),
plus `fbm` on the distance to make edges look cut by hand.

Reflections are the same scene sampled at a mirrored, rippled point:

```glsl
vec2 mirror = vec2(p.x + ripple * .0035, horizon + depth * 1.08);
float inReflection = smoothstep(.004, -.004, turtle(mirror));
```

## 7 · Performance

- Wrap partial layers in bounds: `if (abs(p.x) < .2 && p.y > -.1) { … }`.
- Every `fbm` is 4 noise lookups; budget about six per pixel on average.
- Loops over objects (reeds, fish, petals) stay ≤ 24 and `continue` early when the pixel
  is out of range.
- The gallery caps the canvas at 1080 px wide and DPR 2 — a phone GPU keeps up.
- `npm run check` prints per-scene timings; a sudden jump means a layer lost its bounds.
