# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [1.1.0] — 2026-12-09

### Added
- Packaged as an innocrafted codes taste skill: `SKILL.md` and `examples/<scene>/<scene>.json` branded prompts, matching Pencil Films, Impossible Instruments and Pocket Breaker.

## [1.0.0] — 2026-12-07

### Added
- Five plates: *The Lantern Turtle*, *Jade Falls*, *The Deep Bell*, *Night Train*, *Dawn Balloons*.
- `src/common.glsl` — the engraving toolkit (`lines`, `stip`, `halft`, `vor`, SDF helpers, `finish`).
- `src/engine.js` — WebGL2 gallery with hash routing, swipe and keyboard controls, plus a deterministic render mode.
- `scenes/_template.glsl` — a working starter plate.
- Tools: `npm run dev`, `build` (single-file `dist/index.html`), `check` (compile + blank-frame test), `previews`, `render` (MP4 / WebM / GIF / WebP / PNG via ffmpeg).
- Prompt kit for any AI: system prompt, five scene briefs (one fully detailed), follow-up prompts.
- CI that compiles every plate in headless Chromium, and a GitHub Pages deploy.
- No-code style prompts for every scene: a **Prompt** button in the gallery copies them, and `prompts/style-prompts.md` collects them with a fill-in-the-blanks template.
- Usage insight: optional cookie-free GoatCounter counts of scene views and copied prompts on the live gallery, a workflow that archives GitHub traffic (views, clones, referrers, stars) beyond GitHub's 14-day window, and `CITATION.cff`.
