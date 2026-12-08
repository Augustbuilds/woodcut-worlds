# Example — *The Lantern Turtle*

<p align="center"><img src="../../docs/previews/lantern-turtle.webp" width="300" alt="The Lantern Turtle: a stone turtle island with a lighthouse, beam sweeping a stippled sky"></p>

**Output:** [`scenes/lantern-turtle.glsl`](../../scenes/lantern-turtle.glsl) · **Render:** `npm run render -- lantern-turtle`

Send after the [system prompt](../system-prompt.md) + `common.glsl`.

````text
Make a plate called "The Lantern Turtle".

SUBJECT
Night on a still lake. A colossal stone turtle rests in the water like an island; a striped
lighthouse stands on its shell and its beam sweeps the sky. A lone figure in a canoe with a
lantern on a pole drifts in the foreground. Reeds frame the bottom corners.

INKS
paper #f5deb0 · orange #e8692b · rust #942e12 · ink #160e0a · glow #fff2c7

TECHNIQUE
Contour carving: on the shell and head, the engraving lines follow the turtle's own signed
distance field (ph = -sdf*210. + fbm(p*9.)*2.4), so the lines wrap the form like wood grain.
The sky is stipple on ink. The water is perspective lines.

LAYERS, back to front
1. Sky: stipple density = horizon glow + moon halo + lamp halo + beam. Twinkling stars
   (sin of integer multiples of T, random per cell), a crescent moon carved in horizontal lines.
2. Two lighthouse beams, opposite each other, rotating once per loop (angle = T). Their
   visible length is |cos(angle)|; a flash when the beam faces the viewer.
3. Low distant hills on the horizon (y = -.10).
4. The turtle: shell = rocky half-ellipse (.20 × .215) with fbm-roughened edge, smooth-unioned
   with a neck and head on the right. Fake normal from the SDF gradient, light from the upper
   left plus warm light from the lamp. Shell plates from vor() seams. An eye with a glint.
5. Lighthouse on top: tapered tower with orange/paper bands, cylinder hatching asin(u)*4.,
   a lit window, gallery, glowing lamp room with mullions, conical roof.
6. Water: lines with ph = -log(depth)*24. + ripple; mirrored, rippled reflection of the turtle
   and tower in orange; a soft column of lamp light; a moon glitter path.
7. Canoe at (-.13, -.275), bobbing and rocking with 2T: dark hull with an orange top edge,
   hooded seated figure with an orange rim light, a pole with a hanging lantern that flickers
   (sum of sin 7T and 11T) and lights the water around it and below it.
8. Reeds: 24 blades from the bottom corners, swaying with sin(T + i), lit on one side,
   carved lengthwise; some with plume seed heads.

Finish with finish(). Seamless 12-second loop.
````
