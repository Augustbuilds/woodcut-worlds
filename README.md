# Woodcut Worlds

An [innocrafted codes](https://github.com/Augustian24/innocrafted-codes) design skill by [@Augustbuilds](https://x.com/Augustbuilds).

Looping 9:16 woodcut, linocut and halftone animations, carved live in WebGL2 shaders.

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
