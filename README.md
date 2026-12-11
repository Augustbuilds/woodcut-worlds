# Woodcut Worlds

A design by [innocrafted codes](https://codes.innocrafted.com) · [@Augustbuilds](https://x.com/Augustbuilds).

Looping 9:16 woodcut, linocut and halftone animations, carved live in WebGL2 shaders.

## Features

- Five animated woodcut plates in 9:16: The Lantern Turtle, Jade Falls, The Deep Bell, Night Train and Dawn Balloons.
- Every pixel is carved live by a shader on your graphics card. There are no images or video files.
- Each plate loops seamlessly every 12 seconds and stays sharp at any size, from a phone to a 4K print.
- A gallery steps through the plates with a calm fade, and you can pause on any frame.
- Each plate has a **Prompt** button that shows the brief behind it, ready to copy into any AI.
- A link opens a plate directly, for example `#night-train`.
- One command renders a plate to MP4, WebM, GIF, animated WebP or a PNG still at any size.

## How it's made

- **Shaders:** each plate is about 150 lines of WebGL2 fragment shader (GLSL ES 3.00) in `engine/scenes/`, on top of a shared toolkit, `engine/src/common.glsl`, for noise, hatching, stipple, halftone and the paper.
- **Engine:** plain JavaScript in `engine/src/` compiles the scenes, runs the 12-second loop clock and draws the gallery. `npm run build` bundles everything into one HTML file.
- **Rendering:** `engine/tools/render.mjs` opens the page in headless Chromium through Playwright, steps the clock frame by frame and pipes every frame to FFmpeg.
- [docs/techniques.md](engine/docs/techniques.md) explains each carving technique.

## Assets and licences

| Part | Source | Licence |
|---|---|---|
| Plates, engine and tools | Original code | MIT |
| Images, fonts, sounds | None. Everything is generated | — |
| Playwright (only for rendering) | npm | Apache 2.0 |
| FFmpeg (only for rendering) | Installed on your system | LGPL / GPL |

## Controls

| Input | Action |
|---|---|
| → / ← or swipe | Next or previous plate |
| Space | Pause and resume |
| **Prompt** | Show the plate's brief; Esc closes it |
| `#<plate>` in the URL | Open a plate directly, e.g. `#deep-bell` |
| `npm run render -- <plate>` | Render a 1080 × 1920 MP4 (add `--size`, `--fps`, `--loops`, `--format`, `--still`) |

To render any example to a video on your own machine, use [innocrafted-render](https://github.com/Augustbuilds/innocrafted-render): `node render.mjs ../woodcut-worlds --list`.

## Use the skill

Give your coding assistant [SKILL.md](SKILL.md) when starting a scene. To use it in a chat, copy an
example's JSON and replace the title and scene with your idea. Not a coder? The
[style prompts](engine/prompts/style-prompts.md) work in any image or video AI.

## Examples

| Example | JSON prompt | Live source | Preview |
|---|---|---|---|
| The Lantern Turtle | [lantern-turtle.json](examples/lantern-turtle/lantern-turtle.json) | [lantern-turtle.glsl](engine/scenes/lantern-turtle.glsl) | [video](examples/lantern-turtle/preview.mp4) |
| Jade Falls | [jade-falls.json](examples/jade-falls/jade-falls.json) | [jade-falls.glsl](engine/scenes/jade-falls.glsl) | [video](examples/jade-falls/preview.mp4) |
| The Deep Bell | [deep-bell.json](examples/deep-bell/deep-bell.json) | [deep-bell.glsl](engine/scenes/deep-bell.glsl) | [video](examples/deep-bell/preview.mp4) |
| Night Train | [night-train.json](examples/night-train/night-train.json) | [night-train.glsl](engine/scenes/night-train.glsl) | [video](examples/night-train/preview.mp4) |
| Dawn Balloons | [dawn-balloons.json](examples/dawn-balloons/dawn-balloons.json) | [dawn-balloons.glsl](engine/scenes/dawn-balloons.glsl) | [video](examples/dawn-balloons/preview.mp4) |

## The engine

[`engine/`](engine) is the live renderer: a WebGL2 gallery, a shared engraving toolkit, a prompt kit for
writing new scenes with any AI, and a frame-exact exporter for 1080×1920 MP4s.
[Play it live](https://codes.innocrafted.com/play/woodcut-worlds/) or read the [engine guide](engine/README.md).

[MIT licence](LICENSE)
