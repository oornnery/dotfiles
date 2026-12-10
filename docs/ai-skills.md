# Claude skills: what is installed, what is on trial

Claude is now the only agent used here, so its setup should be complete. This page
records what is already in, what was added on trial, what was skipped and why, and
what is saved for later. Remove anything that does not earn its place.

Stars do not mean safe. Every skill below was read before it was copied: they are
plain Markdown, with no scripts and no network calls.

## Claude as the daily driver

Perplexity, Grok, Scira, ChatGPT and NotebookLM were cancelled. What replaces each:

| Was | Now | Notes |
| --- | --- | --- |
| Perplexity, Scira | Web search in Claude, Research mode in claude.ai | Built in, cites sources |
| Grok (X, what is trending) | `last30days` skill ([mvanhorn/last30days-skill](https://github.com/mvanhorn/last30days-skill)) | Reddit, X and the web for the last 30 days |
| NotebookLM | claude.ai Projects for uploaded sources; Claude Code inside a Markdown notes folder for long-term notes | The notes folder is already the habit: zk, nb, basalt |
| ChatGPT | claude.ai, desktop and mobile apps | Same account, same projects |
| Labs | Claude Code and artifacts | Already in use |

Added on 2026-11-21, as plugins in both `~/.claude/settings.json` and
`ai/claude/.claude/settings.json` (Claude Code installs them on the next start):

| Plugin | Repo | First run |
| --- | --- | --- |
| `last30days` | mvanhorn/last30days-skill | `/last30days`: Reddit, HN, GitHub work with no key; the wizard asks for optional keys and may install extra CLIs, read what it installs |
| `obsidian` | kepano/obsidian-skills | Markdown, Bases, Canvas, Obsidian CLI and `defuddle` (web page to clean Markdown) |
| `claude-hud` | jarrodwatts/claude-hud | `/hud` points the status line at it; needs Node 22.18+ |

Already synced from the claude.ai account (`~/.claude/skills/synced/`): `deep-research`,
`skill-creator`, `pdf`, `docx`, `pptx`, `xlsx`, `docs`. Do not vendor copies of these.

## Own skills, reviewed

Live skills are symlinks in `~/.claude/skills/` pointing into this repo. Remove one with
`rm ~/.claude/skills/<name>`.

| Skill | Verdict |
| --- | --- |
| python, python-cli, python-library, python-web, typescript-web | Linked: short, specific to my stack (uv, FastAPI, HTMX, Datastar) |
| security, safe-commit, tests | Linked: small checklists, still right |
| no-ai-slop | Replaced by upstream [petergyang/no-ai-slop](https://github.com/petergyang/no-ai-slop) and linked |
| impeccable | Local copy removed; now the upstream plugin `impeccable@impeccable` |
| emil-design-eng, web-design-guidelines | Linked: UI |
| archify | Linked: diagrams for docs and content |

Python, TypeScript, security, safe-commit and tests need a rewrite: see TODO.md.

## Added on 2026-11-21 (second round)

| Name | How | What it does |
| --- | --- | --- |
| `accessibility-engineering` | skill, from addyosmani/agent-skills | WCAG 2.2 AA audit with axe-core and pa11y (pinned `npx`), then fixes |
| `shadcn` | skill, from shadcn-ui/ui | shadcn/ui components, registries, presets, theming |
| `remotion-best-practices` | skill, from remotion-dev/skills | Video in React with Remotion |
| `hyperframes` | plugin, heygen-com/hyperframes | Video from HTML, with music, sfx, stock and TTS |
| `gsap-skills` | plugin, greensock/gsap-skills | GSAP web animation |
| ECC common rules | `ai/claude/.claude/rules/ecc/`, linked to `~/.claude/rules/ecc` | Always-loaded standards, about 2,400 words |

ECC rules: `agents.md` and `hooks.md` were left out because they point at ECC agents and
hooks that are not installed. The rest conflicts in places with ponytail and the local
style: "immutability CRITICAL", "80% coverage", repository pattern, references to
`tdd-guide`. Review them together with the own skills; remove the link if they get in the way.

## MCP

Live (`~/.claude/settings.json`): cavemem, context7 (current library docs, no key),
playwright (headless browser tests, scriptable), cloudflare (deploys).
From the app: Claude in Chrome (your real logged-in browser), computer use, Figma,
Claude Docs, horizon.

Not wired, and why:

- github: `gh` already does it, with less context.
- chrome-devtools: Claude in Chrome and playwright cover it.

Also live since 2026-11-21: [Firecrawl Local](https://github.com/firecrawl/firecrawl/tree/main/apps/local)
(in `packages/cargo.txt`; MCP added by hand, not with `firecrawl-local init`, which edits every agent config),
one Rust binary (`cargo install firecrawl-local`) that scrapes, crawls and maps sites on
this machine and runs as an MCP server (`firecrawl-local mcp`, needs Node 22+). Search
and pages that block local fetches go to Firecrawl Cloud. defuddle already covers single
pages; Firecrawl adds whole-site crawl and map.

Later, for content: ElevenLabs MCP (voice, sfx; needs a key) and comfyui-mcp. No search MCP
is needed: web search and `deep-research` are built in.
| docs | Not linked: clashes with the synced `docs` skill; rename it to link |
| debug, deep, fast, implement, plan, verify, frontend, shape, project-bootstrap | Not linked: one-line wrappers around agents; plan mode, `/verify`, ponytail and caveman's `investigate-first` cover them |
| project-state | Not linked: cavemem and cavekit's `SPEC.md` do this |
| caveman* copies | Not linked: the caveman plugin ships them |
| archify | Maybe: diagrams for docs and content; large, link when needed |

MCP servers in `ai/claude/.claude/mcp/servers.json`: cavemem, context7, github,
playwright, chrome-devtools, cloudflare. Keep context7 and github. playwright,
chrome-devtools and Claude in Chrome all drive a browser: keep one or two, not three.
No new MCP is needed for research; search is built in.

## Already installed

| Name | Kind | Purpose |
| --- | --- | --- |
| caveman | plugin + skills | Short answers, fewer output tokens |
| ponytail | plugin | Smallest change that solves the task |
| cavekit (`ck`) | plugin | Spec-driven loop over one `SPEC.md` |
| cavemem | MCP + hooks | Durable memory across sessions |
| impeccable | skill | UI design, critique and polish playbooks |
| no-ai-slop | skill | Edits prose that sounds like AI (text, not UI) |
| archify | skill | Architecture diagrams as HTML |
| rtk | hook | Compresses shell output (see below) |

## On trial (added to `ai/claude/.claude/skills/`)

| Skill | Source | Why |
| --- | --- | --- |
| `emil-design-eng` | [emilkowalski/skills](https://github.com/emilkowalski/skills) | Interaction and animation details: easing, press states, transitions. Impeccable is weak here. |
| `web-design-guidelines` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Audit of UI code against Vercel's rules, output as `file:line`. Pinned rules file, no network. |

Both are linked live (see "Own skills, reviewed"). Remove one: delete the link and its folder.

## Skipped for now: UI slop list

Impeccable already covers this ground, and the advice was "install 2 or 3, not all 10".

| Skill | Verdict |
| --- | --- |
| Impeccable | Have it |
| Anthropic frontend-design | Skip: overlaps impeccable |
| Taste Skill | Skip: same goal as impeccable, pick one |
| Hallmark | Skip: same goal as impeccable |
| UI UX Pro Max | Skip: large, overlaps; try only if impeccable falls short |
| Make Interfaces Feel Better | Skip: Emil covers it |
| Stageshow (benjitaylor/skills) | Not checked |
| Anti UI Slop (uizze.com) | Not checked: a website, not a repo |

## Evaluated, not installed: ECC (affaan-m/ECC)

A full harness: 72 agents, 328 skills, 99 command shims, hooks, memory, rules and a
security scanner. MIT, active. Install is a plugin: `/plugin marketplace add
https://github.com/affaan-m/ECC`, then `/plugin install ecc@ecc`.

Why not now: it overlaps what is already here (cavekit for the spec loop, cavemem for
memory, ponytail for lean code, the local agents for review and debug), and hundreds of
skills and hooks cost context on every session. Two harnesses fighting over hooks is the
usual failure.

If tried: install it alone for a day, run `/skill-doctor`, and keep only what fires. The
rule packs are the cheapest useful part (`rules/common` plus one language, copied to
`~/.claude/rules/ecc/`). Read hooks before enabling them.

## Another UI list (ui-skills.com directory)

Mostly repeats what is above. Not checked in the repos; only the overlap was judged.

| Skill | Verdict |
| --- | --- |
| emil-design-eng | Have it |
| adapt | Have it: an impeccable command |
| frontend-design | Skip: overlaps impeccable |
| better-interface | Skip: same as Make Interfaces Feel Better |
| apple-design | Maybe: lives in the Emil repo, add if Apple-style UI is wanted |
| accessibility (addyosmani) | Maybe: the one real gap, since impeccable only touches it |
| shadcn | Only in projects that use shadcn/ui |
| beautiful-shadows, design-review, interaction-design | Skip: narrow or overlapping |

## "22 skills" list (Charlie Hills)

Repos not checked; only overlap with the current setup was judged.

| Skill | Verdict |
| --- | --- |
| caveman, ponytail, impeccable, emil | Have them |
| codex | Skip: Claude is the only agent now |
| humanizer | Skip: no-ai-slop does this |
| ui-ux-pro-max, taste-skill | Skip: see UI slop list |
| agent-browser | Skip: Claude in Chrome already drives the browser |
| find-skills | Skip: `/skill-doctor` and this page are enough |
| superpowers, gstack | Skip: whole workflows that collide with cavekit and the local agents |
| skill-creator | Try: official, makes new skills; part of anthropics/skills |
| claude-hud | Try: live status line, cheap |
| last30days | Try: research from recent web posts |
| gsap | Only for web animation projects |
| hyperframes, remotion | Content later, see the section above |
| graphify, marketingskills, i-have-adhd, social-media-skills | Not needed now |

## rtk: install

Installed 1.2.1 at `~/.cargo/bin/rtk` (checksum verified). The hook is in
`ai/claude/.claude/settings.json` and expects that path. Live since `rtk init -g` on
2026-11-21, telemetry off. The crate named `rtk` on crates.io is a different tool, so use the
release binary from [rtk-ai/rtk](https://github.com/rtk-ai/rtk/releases):

```bash
curl -fsSL -o /tmp/rtk.tar.gz \
  https://github.com/rtk-ai/rtk/releases/latest/download/rtk-x86_64-unknown-linux-musl.tar.gz
tar -xzf /tmp/rtk.tar.gz -C ~/.cargo/bin rtk
rtk gain   # works only with the right rtk
```

## Saved for later: content creation

Not for the dotfiles. Keep as a list for when video and motion work starts.

- Video: Remotion skills, HyperFrames (HTML to video), claude-animated-shorts.
- Storyboard: cinematic director, drama-skills, seedance storyboard.
- VFX and shaders: pixelfx, shader-skills, webgpu skill, comfyui-mcp.
- Sound: ElevenLabs skills, AI music skills.
- Libraries: anime.js, Three.js, PixiJS, p5.js, matter-js, D3, Tone.js, FFmpeg, Blender, OBS.

Evaluated, not installed: `youtube-outliers` (aiagentwithdhruv/skills, 23 stars). It
needs a paid Apify token, its own `ANTHROPIC_API_KEY` (billed apart from the plan,
pinned to an old model) and Google Sheets OAuth that writes `token.json` in the current
folder. `last30days` already reads YouTube. The useful idea, outlier score = views divided
by the channel average, became an own skill instead:
`ai/claude/.claude/skills/content-outliers/` (linked live; named for all platforms,
YouTube first, TikTok, Instagram and X later). Score = views / median of the
channel's last 30 videos, on `yt-dlp` only, no keys. Example:
`python3 scripts/outliers.py "claude code" --days 30 --min-score 2` (about 20 s for 10 results).

## Own skill: slide-video

`ai/claude/.claude/skills/slide-video/` (linked live). Explainer and countdown videos as
animated HTML slides, rendered with HyperFrames + GSAP. Chosen over Remotion because the
slides are plain HTML (no React) and the license is Apache-2.0.

- `scripts/new.sh <name> [landscape|portrait]` creates a project in `~/content/<name>`
  (or `$CONTENT_DIR`) from a working 10 s template.
- Each project has its own `theme.css`; the template only uses its variables.
- `scripts/export.sh`, run inside a project: check, render, and copy the MP4 to the Windows
  Downloads folder (the app cannot open files under WSL's `/tmp`).
- Tested on 2026-11-23: both orientations pass `check`, portrait inside the TikTok, Reels
  and Shorts safe zones; render takes about a minute for 10 s.

- `scripts/voice.sh "text" [voice]` (or `--recorded`): local pt-BR TTS with Kokoro
  (`pm_alex`, `pf_dora`) through `hyperframes tts`, whisper word timings through
  `hyperframes transcribe`, karaoke captions, and slides synced to words with `at()`.
  Kokoro lives in a venv at `~/.local/share/slide-video/venv`, made on first run with `uv`.

Still missing: music and sound effects (HyperFrames' `/media-use`), and blocks for
terminal, diagram and rank card.

## Saved for later: other

- Obsidian: kepano/obsidian-skills, kepano/defuddle (page to clean Markdown).
- Reverse engineering: skipped on purpose. Only use it on software you own or have
  permission to analyze.
- Big skill collections to browse: Superpowers, Addy Osmani Skills, Awesome Claude Skills.

## Built-in commands worth using

Start with `/context`, then `/verify`, then `/ultrareview`.

| Group | Commands |
| --- | --- |
| Context | `/btw`, `/fork`, `/background`, `/context`, `/skill-doctor` |
| Setup | `/advisor`, `/effort`, `/import`, `/fewer-permission-prompts`, `/insights` |
| Ship | `/verify`, `/code-review`, `/ultrareview`, `/autofix-pr`, `/teleport` |

`/skill-doctor` shows what each skill costs in context: run it after adding skills.

## Idea: model and effort per agent

A screenshot of someone's agent roster: heavy planning and debugging on the strongest
model at `xhigh`, routine backend and devops work at `high`. Not applied. The agents in
`ai/claude/.claude/agents/` already set `model` and `effort` in their frontmatter, so
tuning them is a one-line edit each, once real usage shows where it matters.
