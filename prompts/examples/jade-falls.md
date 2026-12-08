# Example — *Jade Falls*

<p align="center"><img src="../../docs/previews/jade-falls.webp" width="300" alt="Jade Falls: a cross-hatched waterfall at night with a deer and fireflies"></p>

**Output:** [`scenes/jade-falls.glsl`](../../scenes/jade-falls.glsl) · **Render:** `npm run render -- jade-falls`

Send after the [system prompt](../system-prompt.md) + `common.glsl`.

````text
Make a plate called "Jade Falls".

SUBJECT
A jungle waterfall at night, seen from the plunge pool. Cliffs on both sides, a full moon in
the gap above the falls, a stag standing on a boulder watching, fireflies over the water,
big leaves framing the bottom corners. Green only.

INKS
paper #e6f2cc · jade #5cb270 · deep green #174a2e · ink #09120d · firefly lime #dbfa94

TECHNIQUE
Cross-hatching on the cliffs: one set of diagonal lines for mid-tones, a second crossing set
added only in the shadows. Falling water as vertical carved lines whose coverage is driven by
sine streaks moving down. Stipple for the sky and the mist.

LAYERS, back to front
1. Sky: lime stipple on ink, brightest around a moon at (0, .435) carved in horizontal lines.
2. A dark cave wall behind the falls (cross-hatched, mostly ink).
3. Waterfall from a lip at y = .27 down to the pool at y = -.16, widening as it falls.
   One vertical line per column (lines(p.x*170., c)); each column gets a random phase and
   streak = sin(y*55 + 16T + a) + sin(y*130 + 31T + b), so bright pulses race downward.
   Darker at the edges, a carved lip at the top.
4. Side cliffs with ragged fbm edges, cross-hatched by a fake normal from fbm, hanging vines,
   jungle canopy along their tops (stipple, scalloped silhouette).
5. Plunge pool: perspective lines, the waterfall's reflection, expanding rings at the impact
   point (sin(radius*130 - 10T)).
6. Two boulders carved in contour lines. A stag on the left boulder: body, neck, head, four
   legs, antlers, all SDF capsules; head bobs with sin(2T); lime rim light on the side facing
   the falls.
7. Mist at the base: fbm sampled on a circle (cos T, sin T) so it churns and loops, drawn as
   paper stipple.
8. Seven large leaves from the bottom corners, swaying with sin(T + i), chevron vein carving,
   one half of each leaf in shadow, ink midrib and outline.
9. Sixteen fireflies on Lissajous paths (integer multiples of T), blinking with pow(sin, 3).

Finish with finish(). Seamless 12-second loop.
````
