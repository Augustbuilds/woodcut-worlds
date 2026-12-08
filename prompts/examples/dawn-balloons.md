# Example — *Dawn Balloons*

<p align="center"><img src="../../docs/previews/dawn-balloons.webp" width="300" alt="Dawn Balloons: hot air balloons rising over terraced teal hills at sunrise"></p>

**Output:** [`scenes/dawn-balloons.glsl`](../../scenes/dawn-balloons.glsl) · **Render:** `npm run render -- dawn-balloons`

Send after the [system prompt](../system-prompt.md) + `common.glsl`.

````text
Make a plate called "Dawn Balloons".

SUBJECT
Sunrise over terraced hills. Hot air balloons drift upward at different distances, a small
pagoda on a far hill, a V of birds crossing, clouds sliding past, and a flowering branch in
the top-right corner dropping petals. Bright and hopeful — the opposite of the night plates.

INKS
paper #fcf2de · coral #f27061 · peach #fcc499 · teal #178085 · deep teal #083d47 · ink #121a1f

TECHNIQUE
Linocut terraces: each hill's lines follow its own ridge line (ph = (ridge(x) - p.y)*k),
so every hill reads as stepped rice terraces. The sun is concentric rings with 28 radiating
rays that rotate exactly one ray-step per loop.

LAYERS, back to front
1. Sky: paper → peach → coral upward, fine horizontal coral lines thickening toward the top,
   radiating rays (angle*28/TAU + t/L), sun disk at (-.03, -.05) in rings with a coral edge.
2. Three cloud bands, each a row of scalloped linocut clouds that repeat every .56 and drift
   exactly one repeat per loop (alternate directions), carved with horizontal lines.
3. Seven birds in a V flying right → left, off-frame at both ends, wings flapping sin(12T + i).
4. Four hill layers from far (peach-teal, pale) to near (deep teal, dark). Slope-based shade
   from the ridge derivative. A three-tier pagoda silhouette on layer 2.
5. Six balloons, each assigned to a depth layer so the far ones sit behind nearer hills:
   rising y = -.70 + 1.45*fract(t/L + offset) (off-frame when they wrap), gentle sway with T.
   Envelope = circle smooth-unioned with a taper; vertical gores as atan-based stripes
   converging at the throat, alternating two inks; a dark band; ropes, basket, a burner flame
   that flickers. Distant balloons are hazed toward peach.
6. A blossom branch from the top-right corner, swaying slightly, ten five-petal flowers
   (r < s*(.55+.45*|cos 2.5a|)) with coral centres.
7. Twelve petals falling from the flowers, spinning, one fall per loop each.

Finish with finish(). Seamless 12-second loop.
````
