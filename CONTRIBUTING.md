# Contributing

Thanks for wanting to carve a plate. New scenes are the best contribution — fixes to the
engine, tools and docs are very welcome too.

## Set up

```bash
git clone https://github.com/Augustian24/woodcutcrafted.git
cd woodcutcrafted
npm install
npx playwright install chromium   # only needed for check / previews / render
npm run dev                        # http://localhost:5173
```

## Adding a plate

1. Copy [`scenes/_template.glsl`](scenes/_template.glsl) to `scenes/<your-id>.glsl`
   (lowercase, hyphens). Or write it with any AI using the [prompt kit](prompts/README.md).
2. Add an entry to [`src/scenes.json`](src/scenes.json):
   ```json
   { "id": "your-id", "name": "Your Plate", "file": "your-id.glsl",
     "palette": "Two words", "inks": ["#…"], "technique": "One line",
     "description": "One sentence a screen reader can read." }
   ```
3. Run `npm run check` — it must pass.
4. Run `npm run previews` and `npm run render -- your-id --format webp --size 270x480 --fps 12 --out docs/previews`
   so the README and the example page have a still and a moving preview.
5. Add your brief as `prompts/examples/<your-id>.md` (copy an existing one). This is what
   makes the repo useful to the next person.

### The plate contract

Your plate is checked against these in review:

- [ ] **9:16, full frame.** Nothing important outside x ±0.26.
- [ ] **Seamless 12-second loop.** Only integer multiples of `T`, or `fract(t/L*N)` with
      integer `N`; travellers are off-frame when they wrap. Watch the wrap at 11 → 0 s.
- [ ] **3–6 inks**, every tone carved with `lines` / `stip` / `halft`.
- [ ] **Uses the toolkit**; doesn't redefine anything in `common.glsl`.
- [ ] **Fast:** holds 60 fps in the gallery on a laptop. `npm run check` timings in the same
      range as the existing plates.
- [ ] **Original.** No existing characters, logos, mascots or recognisable artworks. You must
      have the right to release it under MIT.
- [ ] **AI disclosure.** If an AI helped, name it in the PR. That's welcome, not penalised.

## Changing the engine or tools

- No runtime dependencies. `src/engine.js` must keep working as a plain ES module and when
  inlined by `npm run build`.
- Keep the render mode deterministic: same scene + same `t` = same pixels.
- Run `npm run check` and `npm run build` before opening the PR.

## Style

- GLSL: plates may be dense (they're art), but name layers with a comment, back to front.
- JS: modern ES modules, no transpiler, 2-space indent (see `.editorconfig`).
- Docs: plain English, short sentences, show code over describing it.

## Commits and PRs

- One plate or one change per PR.
- Conventional-ish titles help: `scene: add harbour-fog`, `engine: pause on space`, `docs: …`.
- Fill in the PR template; attach a screenshot or a short clip of the loop.
