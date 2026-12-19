# OpenCode

Setup guide: [docs/07-ai.md](../../../docs/07-ai.md) in the dotfiles repository.

Modes: Tab or leader+a. Each agent file names its model:

| Agent                                         | Model               |
| --------------------------------------------- | ------------------- |
| build (default), verifier                     | DeepSeek V4.1 Flash |
| fast, explore                                 | Qwen3.8 Flash       |
| plan, reviewer, shape                         | GLM 5.3             |
| deep, debugger, frontend, security-reviewer   | Qwen3.8 Max         |

Commands are shortcuts to these modes, not separate agents. Frontend work uses
the shared impeccable skill.

Rules: `opencode.jsonc` loads the files Claude loads (`~/.claude/rules/`), so
the preferences and the coding rules are written once.

Configuration: opencode.jsonc, cli.json (keys and interface plugins), agents/,
commands/. Runtime data and
authentication are not distributed by Stow.
