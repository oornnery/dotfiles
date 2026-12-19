# agents

How I work, written once. Claude and opencode both read it; `claude/` and
`opencode/` hold only each tool's own configuration. Linked into `~/.agents/`.

| Path                  | What it is                                                                           |
| --------------------- | ------------------------------------------------------------------------------------ |
| `.agents/CONTRACT.md` | Scope, verification, reporting, git safety                                           |
| `.agents/rules/`      | `preferences.md` (stack, tools, the way) and `ecc/` (rigor)                          |
| `.agents/skills/`     | python, web, docker, record, no-ai-slop, safe-commit, tests, docs, project-bootstrap |

Who reads what:

- Claude: `CLAUDE.md` imports `CONTRACT.md`; `~/.claude/rules/` and
  `~/.claude/skills/` link here.
- opencode: `instructions` in `opencode.jsonc` names `CONTRACT.md` and `rules/`;
  the skills come through `~/.claude/skills/`.

A skill opens only when its subject comes up and holds only what is mine, not
general knowledge. New file here → `stow --restow agents`, and a link in
`claude/.claude/` when Claude must see it.

More: [docs/07-ai.md](../docs/07-ai.md).
