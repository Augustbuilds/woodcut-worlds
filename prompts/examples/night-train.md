# Example — *Night Train*

<p align="center"><img src="../../docs/previews/night-train.webp" width="300" alt="Night Train: a steam train crossing a desert viaduct under a ringed planet"></p>

**Output:** [`scenes/night-train.glsl`](../../scenes/night-train.glsl) · **Render:** `npm run render -- night-train`

Send after the [system prompt](../system-prompt.md) + `common.glsl`.

````text
Make a plate called "Night Train".

SUBJECT
A desert canyon on another world. A steam train with glowing windows crosses a tall arched
stone viaduct from left to right, smoke trailing. A huge ringed planet hangs in the violet
sky. Saguaro cacti stand on a rocky ledge in the foreground. A shooting star once per loop.

INKS
paper #fae8bd · gold #faba45 · violet #7345a8 · plum #381c57 · ink #120a1a

TECHNIQUE
Rock strata: every rock surface is carved in near-horizontal lines wobbled by fbm, like
sedimentary layers. The planet's bands are latitude lines on a shaded sphere; the rings are
fine concentric lines in an ellipse, with a dark gap.

LAYERS, back to front
1. Sky: gold-tinted stipple on ink, glowing around the planet and the horizon; twinkling
   stars; a shooting star that streaks across between 30% and 38% of the loop.
2. Rings behind the planet (back half), the planet (sphere shading from the upper right,
   banded with asin(latitude)*9 + wobble), rings in front (front half).
3. Two layers of flat-topped mesas (smoothstep on fbm) carved in strata.
4. The canyon: plum interior, a river at the bottom with gold glints reflecting the planet,
   canyon walls left and right with ragged fbm edges.
5. Viaduct spanning the canyon at deck height y = -.058: five tall arches, brick courses
   (horizontal lines plus offset vertical joints), lit gold near the passing train.
6. Train: head x = mix(-.40, .86, t/L) so it is off-frame at both ends of the loop.
   Engine (boiler bands, cab with lit window, chimney, cowcatcher, headlamp, 3 spoked wheels
   turning with distance travelled) + 5 carriages with gold windows, some with passenger
   silhouettes, violet roof highlights, couplers, wheels.
7. Headlight: a gold stipple cone ahead of the engine.
8. Smoke: 10 puffs emitted continuously (age = (i + fract(3t))/10), trailing behind and
   rising, growing, fading — drawn as stipple with fbm-ragged edges.
9. Foreground ledge carved in contour lines, two saguaros with vertical rib lines and a
   violet rim light on the side facing the planet.

Finish with finish(). Seamless 12-second loop.
````
