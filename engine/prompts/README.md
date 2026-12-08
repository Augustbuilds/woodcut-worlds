# Make your own plate — with any AI

> **Not a coder?** You don't need this page. Use the [style prompts](style-prompts.md) with
> any image or video AI. This page is for making the live, code-built version.

You don't need to know GLSL. You need a clear brief and four minutes.

```
 system-prompt.md  +  src/common.glsl  +  your brief   ──►  any AI  ──►  scenes/your-plate.glsl
```

## 1 · Set up the conversation

Open a new chat with any model that writes code — ChatGPT, Claude, Gemini, Grok, DeepSeek,
Qwen, Llama, Mistral. Paste [`system-prompt.md`](system-prompt.md), then the whole of
[`src/common.glsl`](../src/common.glsl). That's the contract: what the toolkit gives the
model, what it must never redefine, and how to make the loop seamless.

## 2 · Write a brief

A good brief has six parts. The [Deep Bell example](examples/the-deep-bell.md) shows every
one of them in full, next to the plate it produced.

| Part | What to write | Example |
|---|---|---|
| **Subject** | The hero, the setting, the mood, something small and alive | *A giant jellyfish; a lone diver shines a lamp at it* |
| **Inks** | 3–6 hex colours: paper, ink, 1–4 colours | `#e0f2fc #75ccf2 #2154a8 #050d24` |
| **Technique** | The carving that defines the look | *Halftone water; everything else carved lines* |
| **Layers** | Back to front, with rough positions (x ±0.28, y ±0.5) | *1. water 2. surface 3. fish … 9. bubbles* |
| **Motions** | Each with its integer multiple of T | *pulse 3T · fins 6T · bubbles fract×2* |
| **Finish** | Always the same line | *Finish with finish(). Seamless 12-second loop.* |

## 3 · Run it

```bash
# save the reply as scenes/my-plate.glsl, then add to src/scenes.json:
#   { "id": "my-plate", "name": "My Plate", "file": "my-plate.glsl", "palette": "…", "technique": "…" }
npm run dev           # open http://localhost:5173/#my-plate
npm run check         # compiles every plate, catches blank frames
```

Compile errors point at **your file's line numbers** (`scenes/my-plate.glsl:42`), so you can
paste them straight back to the model.

## 4 · Iterate, then export

Use [`iterate.md`](iterate.md) — one targeted follow-up per problem. When it's right:

```bash
npm run render -- my-plate     # renders/my-plate.mp4 · 1080×1920 · 30 fps · seamless 12 s
```

## Examples

| Plate | Brief | Technique |
|---|---|---|
| [The Deep Bell](examples/the-deep-bell.md) | **Full detailed example**, with output | Halftone · god rays · pulsing SDF |
| [The Lantern Turtle](examples/the-lantern-turtle.md) | Brief + output | Contour carving · stipple sky |
| [Jade Falls](examples/jade-falls.md) | Brief + output | Cross-hatching · falling streaks |
| [Night Train](examples/night-train.md) | Brief + output | Rock strata · ring engraving |
| [Dawn Balloons](examples/dawn-balloons.md) | Brief + output | Linocut terraces · radiating sun |

## Ground rules

- **Original work only.** No existing characters, logos or copies of someone's artwork —
  it's the right thing to do, and you can't MIT-license what isn't yours.
- **Say which AI helped** when you open a pull request. It's not a judgement, just provenance.
- **Small models** (≤ 8B) do better when you send the brief one layer at a time:
  *"Write layers 1–3 only"*, then *"Now add layers 4–6 to this plate."*
