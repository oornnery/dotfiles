# agents

How I work, written once. Claude and opencode both read it; `claude/` and
`opencode/` hold only each tool's own configuration. Linked into `~/.agents/`.

## Structure

```text
agents/.agents/
├── CONTRACT.md          scope, verification, reporting, git safety
├── rules/
│   ├── preferences.md   the way, rigor by project size, versions, stack, tools
│   └── ecc/             code-review, coding-style, development-workflow,
│                        git-workflow, security, testing
└── skills/              one folder each, one SKILL.md

claude/.claude/          CLAUDE.md, settings, hooks, agents/, links to the above
opencode/.config/opencode/   opencode.jsonc, cli.json, agents/, commands/
```

## Who reads what

| Piece         | Claude                                 | opencode                        |
| ------------- | -------------------------------------- | ------------------------------- |
| `CONTRACT.md` | imported by `CLAUDE.md`                | `instructions`, opencode.jsonc  |
| `rules/`      | links in `~/.claude/rules/`            | `instructions`, opencode.jsonc  |
| `skills/`     | links in `~/.claude/skills/`           | through `~/.claude/skills/`     |

## Skills

Each opens only when its subject comes up, and holds what is mine, not general
knowledge.

| Skill               | Holds                                                                           |
| ------------------- | ------------------------------------------------------------------------------- |
| `python`            | Starting `pyproject.toml`, `task check`, CI (lint, test, publish), library, API |
| `web`               | What to reach for, components, shadcn style, `DESIGN.md` and tokens             |
| `docker`            | `docker/`, `compose.yml`, `.dockerignore`, `.env`, Caddy, the image workflow    |
| `labs`              | The test labs in `vms/`: which one, how to start, share and stop it             |
| `record`            | `docs/log.md`, `docs/rfc/`, issues and a board for the pending items            |
| `no-ai-slop`        | Editing a draft into plain writing                                              |
| `voice`             | How I speak and write: phrasing, words, what I reject                           |
| `backlog`           | `/backlog`: every pending item, one after another: commit, push, CI, next       |
| `safe-commit`       | A reviewed commit, without pushing                                              |
| `tests`             | Tests for a behavior, with the repository's setup                               |
| `docs`              | Documentation from verified code                                                |
| `project-bootstrap` | A project foundation from a brief                                               |

## Agents

Defined per tool (`claude/.claude/agents/`, `opencode/.config/opencode/agents/`),
because the model is the tool's. Same names and roles in both:

| Agent      | For                                             | Edits |
| ---------- | ----------------------------------------------- | ----- |
| `fast`     | Small bounded edits, docs, mechanical changes   | yes   |
| `deep`     | Difficult, cross-cutting work and migrations    | yes   |
| `debugger` | Root cause of a failure; the fix when asked     | yes   |
| `frontend` | UI with the impeccable playbooks                | yes   |
| `shape`    | Product scope, requirements, briefs             | docs  |
| `reviewer` | Review of the diff, callers and tests           | no    |
| `security` | Reachable attack paths                          | no    |
| `verifier` | PASS, FAIL or BLOCKED, with evidence            | no    |

opencode adds `build` (daily work), `plan` and `explore`. The strongest model
plans and checks; the cheapest that does the piece well does it
(`rules/preferences.md`).

## Adding

New file here → `stow --restow agents`. Claude must see it → a link in
`claude/.claude/rules/` or `claude/.claude/skills/`, and one in `~/.claude/`.

More: [docs/07-ai.md](../docs/07-ai.md).
