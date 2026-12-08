<p align="center">
  <img src="docs/previews/hero.jpg" alt="Five woodcut-style plates side by side: a lantern turtle island, a jade waterfall, a deep-sea jellyfish, a night train under a ringed planet, and hot air balloons at dawn" width="100%">
</p>

<h1 align="center">Woodcut Worlds</h1>

<p align="center">
  <b>Looping 9:16 woodcut animations, carved live in WebGL2 shaders —<br>and a prompt kit to make your own with any AI.</b>
</p>

<p align="center">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-e8692b"></a>
  <img alt="WebGL2" src="https://img.shields.io/badge/WebGL2-GLSL%20ES%203.00-2154a8">
  <img alt="Zero runtime dependencies" src="https://img.shields.io/badge/runtime%20deps-0-5cb270">
  <a href="https://github.com/Augustian24/woodcutcrafted/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Augustian24/woodcutcrafted/actions/workflows/ci.yml/badge.svg"></a>
  <a href="CONTRIBUTING.md"><img alt="PRs welcome" src="https://img.shields.io/badge/PRs-welcome-7345a8"></a>
</p>

<p align="center">
  <a href="https://augustian24.github.io/woodcutcrafted/"><b>Live gallery</b></a> ·
  <a href="prompts/README.md"><b>Make your own with AI</b></a> ·
  <a href="docs/techniques.md">How it's carved</a> ·
  <a href="https://x.com/Augustbuilds">@Augustbuilds</a>
</p>

---

## The plates

Every frame below is computed live, pixel by pixel. No images, no video files, no libraries —
about 150 lines of GLSL per scene on top of a shared 100-line toolkit. Each one is a perfect
12-second loop at any resolution.

<table>
  <tr>
    <td align="center" width="20%"><a href="prompts/examples/the-lantern-turtle.md"><img src="docs/previews/lantern-turtle.webp" alt="The Lantern Turtle, animated"></a></td>
    <td align="center" width="20%"><a href="prompts/examples/jade-falls.md"><img src="docs/previews/jade-falls.webp" alt="Jade Falls, animated"></a></td>
    <td align="center" width="20%"><a href="prompts/examples/the-deep-bell.md"><img src="docs/previews/deep-bell.webp" alt="The Deep Bell, animated"></a></td>
    <td align="center" width="20%"><a href="prompts/examples/night-train.md"><img src="docs/previews/night-train.webp" alt="Night Train, animated"></a></td>
    <td align="center" width="20%"><a href="prompts/examples/dawn-balloons.md"><img src="docs/previews/dawn-balloons.webp" alt="Dawn Balloons, animated"></a></td>
  </tr>
  <tr>
    <td align="center"><b>The Lantern Turtle</b><br><sub>Contour carving · stipple sky</sub></td>
    <td align="center"><b>Jade Falls</b><br><sub>Cross-hatching · falling streaks</sub></td>
    <td align="center"><b>The Deep Bell</b><br><sub>Halftone · pulsing SDF</sub></td>
    <td align="center"><b>Night Train</b><br><sub>Rock strata · ring engraving</sub></td>
    <td align="center"><b>Dawn Balloons</b><br><sub>Linocut terraces · rays</sub></td>
  </tr>
</table>

Click any plate to see the brief that describes it.

## Use the flavour

Woodcut Worlds is an [innocrafted codes](https://github.com/Augustian24/innocrafted-codes) taste skill.
Give your coding assistant [SKILL.md](SKILL.md) when starting a scene. To use the flavour in a chat, copy an
example's JSON and replace the title and scene with your idea.

| Example | JSON prompt | Live source | Preview |
|---|---|---|---|
| The Lantern Turtle | [lantern-turtle.json](examples/lantern-turtle/lantern-turtle.json) | [lantern-turtle.glsl](scenes/lantern-turtle.glsl) | [loop](docs/previews/lantern-turtle.webp) |
| Jade Falls | [jade-falls.json](examples/jade-falls/jade-falls.json) | [jade-falls.glsl](scenes/jade-falls.glsl) | [loop](docs/previews/jade-falls.webp) |
| The Deep Bell | [deep-bell.json](examples/deep-bell/deep-bell.json) | [deep-bell.glsl](scenes/deep-bell.glsl) | [loop](docs/previews/deep-bell.webp) |
| Night Train | [night-train.json](examples/night-train/night-train.json) | [night-train.glsl](scenes/night-train.glsl) | [loop](docs/previews/night-train.webp) |
| Dawn Balloons | [dawn-balloons.json](examples/dawn-balloons/dawn-balloons.json) | [dawn-balloons.glsl](scenes/dawn-balloons.glsl) | [loop](docs/previews/dawn-balloons.webp) |

## What you can use it for

Everything here is MIT: use it free for personal or commercial work, change it, sell what you make.

| Use | How |
|---|---|
| **Reels, Shorts, TikTok, X posts** | `npm run render -- <scene>` → a 1080×1920 MP4 that loops without a seam |
| **Phone wallpapers & lock screens** | Export a still (`--still 4 --size 1440x2560`) or the MP4 as a live wallpaper |
| **Website backgrounds & landing pages** | Embed the gallery or one plate: ~50 KB of code instead of megabytes of video, sharp on any screen |
| **Music** | Looping visuals behind a track, lyric-video backdrops, lo-fi stream scenes |
| **Posters, prints, covers** | 4K and larger stills for posters, album and book covers, greeting cards, merch |
| **Events & screens** | Vertical displays, stage and VJ backgrounds, exhibition and shop-window loops |
| **Games & apps** | Splash screens, menus, loading and idle screens |
| **Brand content** | Swap the inks for your brand colours and keep the woodcut look |
| **Learning shaders & creative coding** | Short, commented plates and a [techniques guide](docs/techniques.md) — a gentle first project, with or without AI |
| **Your own plates** | Write new scenes with any AI using the [prompt kit](prompts/README.md) |

The only condition: keep the copyright and licence notice in copies of the code. Credit for
the visuals is appreciated, never required.

## No code? Copy a style prompt

Open the [live gallery](https://augustian24.github.io/woodcutcrafted/), tap **Prompt** on any
scene, and paste it into the AI tool you already use — ChatGPT, Gemini, Midjourney, Sora, Veo,
Runway, Kling. Change the subject and colours to make it yours. All five prompts, plus a
fill-in-the-blanks version, are in [**prompts/style-prompts.md**](prompts/style-prompts.md).

## Quick start

```bash
git clone https://github.com/Augustian24/woodcutcrafted.git
cd woodcutcrafted
npm install
npm run dev          # → http://localhost:5173
```

Swipe or use **← →** to change plates, **Space** to pause, **Prompt** to copy a scene's style prompt. Each plate has its own URL
(`/#night-train`). Requires Node 18+ and a browser with WebGL2 (every current browser).

Want one file you can double-click or host anywhere? `npm run build` → `dist/index.html`.

## Make your own — with any AI

You don't need to know GLSL. The [prompt kit](prompts/README.md) gives any model — ChatGPT,
Claude, Gemini, DeepSeek, Llama — the contract it needs to write a plate that compiles,
looks carved and loops seamlessly.

```
 prompts/system-prompt.md  +  src/common.glsl  +  your brief  ──►  any AI  ──►  scenes/your-plate.glsl
```

<table>
  <tr>
    <td width="58%" valign="top">

**A brief, abridged** — [read the full Deep Bell example →](prompts/examples/the-deep-bell.md)

```text
Make a plate called "The Deep Bell".

SUBJECT  Deep ocean at night. A giant jellyfish
         hangs in the upper-middle; a lone diver
         below-left shines a headlamp up at it.
INKS     #e0f2fc · #75ccf2 · #2154a8 · #050d24
TECHNIQUE  Water is a 45° halftone dot screen.
           Everything else is carved with lines().
LAYERS   1 water + god rays  2 surface  3 fish
         4 kelp  5 seabed  6 jellyfish (bell
         pulses 3T, 14 tentacles, 4 oral arms)
         7 diver  8 headlamp cone  9 bubbles
MOTIONS  pulse 3T · fins 6T · bubbles fract×2 …
Finish with finish(). Seamless 12-second loop.
```

  </td>
    <td width="42%" align="center" valign="top">

**The output** — [`scenes/deep-bell.glsl`](scenes/deep-bell.glsl)

<img src="docs/previews/deep-bell.jpg" width="260" alt="Still frame of The Deep Bell">

  </td>
  </tr>
</table>

Then [`prompts/iterate.md`](prompts/iterate.md) has the follow-ups for the usual problems:
compile errors, a loop that jumps, a flat "gradient" look, a muddy hero, a slow shader.

## Export for X, Reels and Shorts

`npm run render` drives headless Chromium frame by frame and pipes the pixels to ffmpeg, so
the output is frame-exact and loops without a seam. Needs [ffmpeg](https://ffmpeg.org/download.html)
on your PATH.

| Command | Output |
|---|---|
| `npm run render -- deep-bell` | `renders/deep-bell.mp4` · 1080×1920 · 30 fps · 12 s |
| `npm run render -- --all` | every plate |
| `npm run render -- night-train --loops 2 --fps 60` | 24 s at 60 fps |
| `npm run render -- jade-falls --format gif --size 360x640 --fps 15` | a GIF |
| `npm run render -- dawn-balloons --still 4 --size 2160x3840` | a 4K poster frame (PNG) |

With a GPU, a 1080×1920 loop takes roughly a minute; most of that is moving pixels to ffmpeg.
On Linux the tools use the SwiftShader software renderer by default so they run in CI and on
servers — it works, just slower (a few minutes per loop). Force it anywhere with `--cpu`.

## Project structure

```
├─ index.html              gallery page (dev)
├─ src/
│  ├─ common.glsl          the engraving toolkit every plate builds on
│  ├─ engine.js            WebGL2 runner: gallery + deterministic render mode
│  └─ scenes.json          the plate manifest + style prompts
├─ scenes/                 one .glsl per plate, plus _template.glsl
├─ SKILL.md                the taste skill: give it to your coding assistant
├─ examples/               one branded JSON prompt per scene
├─ prompts/                style prompts (no code) + code prompt kit — use with any AI
├─ docs/                   techniques guide and previews
├─ tools/
│  ├─ serve.mjs            npm run dev
│  ├─ build.mjs            npm run build   → dist/index.html (single file)
│  ├─ check.mjs            npm run check   → compile + blank-frame test
│  └─ render.mjs           npm run render  → MP4 / WebM / GIF / WebP / PNG
└─ .github/                CI, Pages deploy, traffic archive, issue and PR templates
```

## How it's carved

A woodcut has no grey — only ink and paper. These plates work the same way: one function,
`lines(phase, coverage)`, carves every tone, and the trick is choosing a phase that follows
the form — along a shell, across a cylinder, down a ridge, into the distance on water.
Stipple, halftone and cross-hatching cover the rest. The loop is seamless because every
motion is an integer multiple of one 12-second cycle.

→ The full walkthrough, with code: [**docs/techniques.md**](docs/techniques.md)

## Contributing

New plates are the best contribution. Start from [`scenes/_template.glsl`](scenes/_template.glsl)
or the [prompt kit](prompts/README.md), run `npm run check`, and open a PR — the
[contributing guide](CONTRIBUTING.md) has the plate checklist. AI-assisted work is welcome;
just name the model in your PR.

## Made something with it?

Seeing what people build is the best part. Share it in
[**Show and tell**](https://github.com/Augustian24/woodcutcrafted/discussions/categories/show-and-tell)
or tag [**@Augustbuilds**](https://x.com/Augustbuilds) on X. The best ones get featured here.
If it's in a paper or talk, GitHub's **Cite this repository** button has the details.

## Credits

Made by **Sourabh** — [Innocrafted](https://github.com/Augustian24) ·
[@Augustbuilds](https://x.com/Augustbuilds).
The five plates were written with **Claude Opus 5.5** (Anthropic) in conversation, directed
and reviewed by Sourabh.

## License

[MIT](LICENSE) — use the code, the plates and the prompts in anything, commercial or not.
A credit back to this repo is appreciated, never required.
