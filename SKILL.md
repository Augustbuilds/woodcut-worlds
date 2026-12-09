---
name: woodcut-worlds
description: Make looping 9:16 woodcut, linocut and halftone animations with carved lines, a small ink palette and a seamless 12-second loop.
---

# Woodcut Worlds

Carve every tone. Choose three to six inks: one paper, one ink and one to four colours. Build each surface from lines that follow its form: along a shell, across a cylinder, down a ridge, into the distance on water. Use stipple for skies and mist, a halftone dot screen for large fields of tone, and cross-hatching only in the deepest shadows.

Give the frame one hero in the middle third, a horizon or waterline in the lower half, framing shapes in the bottom corners and something small and alive for scale. Let one light source tell the story: the lines thin out near it and its reflection breaks across the water. Keep every motion calm. For a seamless loop, each movement repeats a whole number of times in 12 seconds, and anything that travels leaves the frame before it wraps.

To build the live, code-carved version, give your coding assistant [prompts/system-prompt.md](engine/prompts/system-prompt.md) and [src/common.glsl](engine/src/common.glsl), then a brief like those in [prompts/examples](engine/prompts/examples).

## Before you ship

- Every tone is carved — lines, stipple or dots — with no smooth gradients.
- There are no more than six inks, including the paper.
- The loop is seamless at 12 seconds: every motion repeats a whole number of times, and nothing pops at the wrap.
- The hero sits in the middle third, and one light source tells the story.

## Prompts

Deliver each scene prompt as branded JSON with brand, author, flavour, title and prompt fields. Keep the flavour set to "Woodcut Worlds" and give each new example its own title. See [The Deep Bell](examples/deep-bell/deep-bell.json) for the drawing, palette and motion fields.
