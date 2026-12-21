# Claude

@~/.agents/CONTRACT.md

## Subagents

`deep` for difficult cross-cutting work, `debugger` for root cause, `fast` for small
bounded edits, `reviewer` and `security` for read-only audits, `verifier` for
PASS/FAIL/BLOCKED evidence, `frontend` for impeccable UI work, `shape` for product
definition. `Explore` and `Plan` are built in — do not duplicate them.

### Model routing

All custom subagent models may be used across projects. Use Opus and Fable to orchestrate
and validate that work meets the request with high quality and accuracy. Default coding and
mechanical work goes to DeepSeek V4.1 Flash 1214; reserve Kimi K3.1 Pro, DeepSeek V4 Pro,
GLM, Qwen, Grok, Gemini, and Jev for the hard parts. Use decision-specialized models for
choices and trade-offs. These models share one OpenCode Go 5-hour limit, and the heavy
ones exhaust it quickly: run at most 2 agents at once, keep briefs short, do small tasks
directly, and ask before falling back to Claude models when the limit is hit. Check the
models available in the current session; availability and names can change.

## Efficiency stack

- **rtk** rewrites shell commands to their token-compressed form through a PreToolUse
  hook. It is transparent. `rtk gain` shows the savings; `rtk proxy <cmd>` runs a
  command unfiltered.
- **ai-memory** (plugin and a local server) captures each session through hooks and
  hands it to the next one, in any agent. Its MCP tools search what earlier sessions
  did; `ai-memory doctor` shows what it captured.
- **caveman** compresses prose. `/caveman` for one session, or the `Caveman` output
  style in `/config` to make it the default. Code, commits and error text stay verbatim.
- **ccusage** (mise) reports the tokens used from the local logs of Claude Code, Codex
  and opencode: `cu`, `cu blocks --live` for the 5-hour window, `dots usage`.
- **ponytail** (plugin) cuts unnecessary *code*: YAGNI, reuse, stdlib first.
- **impeccable** is the UI design and critique playbook set.
- **emil-design-eng** (on trial) covers interaction and animation polish.
- **web-design-guidelines** (on trial) audits UI code against Vercel's rules.
