---
name: slide-video
description: Make explainer, countdown, news or tutorial videos as animated slides in HTML with HyperFrames and GSAP, each project with its own theme, in 16:9 for YouTube or 9:16 for TikTok, Reels and X. Use when the user wants to create a video, short, reel or motion graphic for content, or to restyle or render one.
---

# Slide video

These videos are animated slides: real material (photos, screenshots, screen and terminal
recordings, data) plus kinetic type, counters and depth, with narration and word-by-word
captions. No flat SVG characters, no generated faces. AI writes the script, libraries make
the picture.

HyperFrames does the rendering; its own skills (`/hyperframes`, `/hyperframes-cli`,
`/media-use`) hold the framework rules. Read `/hyperframes` before editing a composition.
This skill holds the house conventions.

## Start a project

```bash
scripts/new.sh <name> [landscape|portrait]
```

Projects go to `$CONTENT_DIR` (default `~/content`), never into this skill. A project starts
as a working 10 s example (photo with parallax, kinetic title, two counters). Rewrite it;
do not start from a blank page.

For both formats, make two projects from the same script; layouts differ, the theme is
shared by copying `theme.css`.

## Theme per project

`theme.css` in the project holds every look decision: colors, fonts, grain, glow.
`index.html` only uses the variable names. To restyle, edit `theme.css`; to reuse a look,
copy it from another project. Keep one accent color, used only for the key fact.

## Building blocks in the template

| Block | How |
| --- | --- |
| Depth (2.5D) | Layers moving at different speeds: far, hero image, near, text |
| Kinetic title | One `<span class="w">` per word, staggered in with blur |
| Counter | `counter(tl, element, to, at, duration, decimals, step)`, pt-BR format |
| Photo with dark background | `mix-blend-mode: screen` drops the black |
| Ending | Fade a black layer on top; fading the scene breaks screen blend |
| Stars, particles | Seeded `rng()`, never `Math.random()`: renders must be identical |

Other blocks to build as needed: terminal typing, network diagram with animated links,
rank card (`#15` + repo screenshot), gauge, numbered list, chapter tag. Search the
HyperFrames registry (`/hyperframes-registry`) before hand-building one.

## Material

- Repo data: `gh api repos/OWNER/REPO`. Screenshots and screen recordings: Playwright.
- Pages as text for the script: the `firecrawl` MCP or `defuddle`.
- Photos: public domain or Pexels; keep the source URL in `assets/SOURCES.md`.
- Music and sound effects: `/media-use`.

## Voice and captions

Run inside the project:

```bash
scripts/voice.sh "Texto da narração." [pm_alex|pf_dora] [speed]   # local TTS (Kokoro, pt-BR)
scripts/voice.sh --recorded                                         # own recording at assets/voice.wav
```

It writes `assets/voice.wav`, transcribes it (whisper `small`, pt) into
`assets/transcript.json`, and puts both into `index.html`: the narration `<audio>` and the
word timings. The first run creates a venv for Kokoro in `~/.local/share/slide-video/venv`.

- Write numbers in the TTS text as words ("três vírgula oito"); whisper turns them back
  into digits in the captions. Check caption words against the script.
- Sync slides to speech with `at("word", fallback)`: the time that word is said, or the
  fallback without narration. The template uses it for the title and both counters.
- Captions break at punctuation or every 5 words (3 in portrait) and light each word as
  it is said. Portrait captions sit below the text and above the platforms' bottom UI.
- Without narration the transcript stays `[]`: no captions, fallback times.
- Ideas: `content-outliers` shows what is working in the niche.

## Check, look, render

```bash
npm run check                               # must pass; read the warnings
npx hyperframes snapshot --at 0,2,5,8       # look at the frames before rendering
../path/to/skill/scripts/export.sh          # check + render + copy to Windows Downloads
```

Frame 0 is the thumbnail on social players: something must be on screen at 0 s. In
portrait, `check` reports TikTok, Reels and Shorts safe zones; keep text inside them.
