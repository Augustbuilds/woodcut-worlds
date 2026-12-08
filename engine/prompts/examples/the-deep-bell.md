# Example — *The Deep Bell*

A complete, detailed brief and the plate it describes. Use it as the pattern for your own:
**subject → inks → technique → layers back to front → motions → finish.**

<p align="center">
  <img src="../../docs/previews/deep-bell.webp" width="300" alt="The Deep Bell: a pulsing jellyfish in halftone blue water, a diver's headlamp, rising bubbles">
</p>

| | |
|---|---|
| **Output** | [`scenes/deep-bell.glsl`](../../scenes/deep-bell.glsl) — 123 lines |
| **See it live** | `npm run dev` → open `#deep-bell` |
| **Export the video** | `npm run render -- deep-bell` → `renders/deep-bell.mp4` (1080×1920, 30 fps, 12 s seamless loop) |

---

## How to use it

1. New chat with any AI. Paste the [system prompt](../system-prompt.md), then all of [`src/common.glsl`](../../src/common.glsl).
2. Paste the brief below.
3. Save the reply as `scenes/my-bell.glsl`, add it to [`src/scenes.json`](../../src/scenes.json), run `npm run dev`.
4. Iterate with the [follow-up prompts](../iterate.md).

## The brief

````text
Make a plate called "The Deep Bell".

SUBJECT
Deep ocean at night. A giant jellyfish hangs in the upper-middle of the frame, a lone diver
below-left shines a headlamp up at it. Calm, vast, a little eerie. The jellyfish is the light
source of the whole picture.

INKS (nothing else; pure white allowed only for the brightest glows)
paper #e0f2fc · cyan #75ccf2 · blue #2154a8 · navy ink #050d24

TECHNIQUE
The water is a 45° halftone dot screen: halft(p, 95., c). Everything else is carved with lines().

LAYERS, back to front
1. Water. Halftone coverage .12 at the top → .95 at the seabed (smoothstep on p.y).
   Two families of slanted god rays from the surface thin the dots: pow(.5+.5*sin(slant*38.),6.)
   and pow(.5+.5*sin(slant*17.),8.) with slant = p.x + p.y*.35. They sway with sin(T).
   Rays fade out below y = -.4.
2. Surface band at y > .44: wavy edge from sin(x*30 + 2T) and sin(x*71 - 3T), filled with
   fine horizontal lines, navy edge line.
3. Fish school: 14 small fish crossing right → left near y = .31. Position x = .45 - .95*(t/L)
   plus a per-fish offset, so the school enters and leaves the frame inside one loop.
   Each fish is an ellipse (.011 × .0045) plus a triangle tail, lighter navy, body wiggle sin(T*20).
4. Kelp: 6 strands from the seabed, heights .25–.5, swaying with sin(s*5 - T + i). Blade width
   pulses along the length (abs(sin(s*38))). Carve them with diagonal lines, navy edges.
   Keep them clear of the diver.
5. Seabed: an fbm ridge near y = -.40 rising toward the right, carved in tight contour lines.
6. The jellyfish. Centre (.03, .12), bobbing .015*sin(3T - 1.2).
   - Bell: a half-ellipse .165 × .13 that PULSES with sin(3T): on the beat it gets 7% wider and
     8% flatter. Scalloped rim: abs(sin(x/width*16)). Carve meridian ribs that converge below the
     bell and concentric rings; base colour paper → cyan toward the edge; navy outline.
   - Inside: a glowing four-lobed organ, rose curve r = .38*(.55+.45*|cos 2a|), white with
     ring lines and a blue outline.
   - Bioluminescent lights travelling around the margin: pow(max(sin(angle*18 - 4T),0),8).
   - 14 hair-thin tentacles hanging up to .6 below the rim, waving with s*sin(s*12 - 3T + i),
     fading out toward the tips. Paper core, navy edge.
   - 4 frilly oral arms: wide ribbons with ruffled edges, width*(1 + .35*sin(s*80 - 3T)),
     carved across their width.
   - The water around the bell glows: subtract exp(-length(q/size)*1.6)*.5 from the halftone
     coverage, a little brighter on each pulse.
7. Diver, lower-left around (-.16, -.27), bobbing sin(2T). A silhouette built from capsules:
   torso, head, air tank, two legs with fins kicking in opposite phase (sin(6T)), one arm
   reaching toward the jellyfish. Navy, with a cyan rim light on the upper edge, a white glint
   at the mask.
8. Headlamp: a cone from the diver's head aimed at the jellyfish. Inside it the halftone thins
   and the dots lighten toward paper.
9. Bubbles: 10 rings rising from the head, 2 cycles per loop (fract(t/L*2 + i*.1)), wobbling
   sideways, growing as they rise, each with a tiny white highlight. They must leave the top
   of the frame before they wrap.

MOTIONS (all integer multiples of T)
pulse 3T · bob 3T · tentacles 3T/6T · rim lights 4T · god rays 1T · kelp 1T/2T ·
diver 2T, fins 6T · bubbles fract×2 · fish linear, off-frame at the wrap.

Finish with finish(). It must loop perfectly at 12 seconds.
````

## The output

The plate this brief describes ships in this repo as [`scenes/deep-bell.glsl`](../../scenes/deep-bell.glsl).
A still from the middle of the loop:

<p align="center"><img src="../../docs/previews/deep-bell.jpg" width="360" alt="Still frame of The Deep Bell"></p>

A few lines from it, so you can see how the brief turns into code:

```glsl
// 6 · the bell pulses with an integer multiple of T, so the loop is seamless
float pulse = sin(T*3.);
vec2  bs = vec2(.165*(1. + .07*pulse), .13*(1. - .08*pulse));

// 1 · halftone water: depth darkens, rays / glow / headlamp lighten
float c = mix(.12, .95, depth) - ray*.45 - glowJ - beam*.6;
vec3 col = mix(mix(CY, PAPER, .35 + beam*.4), NV, halft(p, 95., c));
```

## Honest notes

- The plate in this repo was made with **Claude Opus 5.5** over a short, iterative chat that
  started from the request *"blue themed"*. This brief is the detailed spec of that result,
  written afterwards so you can reproduce the method.
- Different models, and the same model on different days, will give you a different
  jellyfish from the same brief. Expect one or two rounds of fixes (compile errors, a loop
  that jumps, a muddy layer). [`iterate.md`](../iterate.md) has the follow-ups that work.
