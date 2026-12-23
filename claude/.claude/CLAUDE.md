# Claude

@~/.agents/CONTRACT.md

## Subagents

`deep` for difficult cross-cutting work, `debugger` for root cause, `fast` for small
bounded edits, `reviewer` and `security` for read-only audits, `verifier` for
PASS/FAIL/BLOCKED evidence, `frontend` for impeccable UI work, `shape` for product
definition. `Explore` and `Plan` are built in — do not duplicate them.

### Model routing

Opus and Fable orchestrate: they plan, hand each piece to the cheapest model that does
it well, and check what comes back. Two pools:

| Piece                                           | OpenCode Go, first choice                  | Claude, fallback                                              |
| ----------------------------------------------- | ------------------------------------------ | ------------------------------------------------------------- |
| Mechanical, bounded: docs, renames, small edits | DeepSeek Flash                             | Haiku (`fast`)                                                |
| Default coding, tests, a small diff             | DeepSeek Flash, Qwen                       | Sonnet (`general-purpose` with `model: sonnet`)               |
| Checking a claim or a diff before delivery      | none: Claude checks                        | Sonnet (`verifier`)                                           |
| The hard parts: design, root cause, security    | Kimi, DeepSeek Pro, GLM, Grok, Gemini, Jev | Opus (`deep`, `debugger`, `reviewer`, `security`, `frontend`) |
| Choices and trade-offs                          | The decision models (Gemini, Luna)         | Opus, or the orchestrator itself                              |

The named agents above already run on Claude, so the OpenCode limit never stops them.
OpenCode Go shares one 5-hour limit and the heavy models exhaust it: at most 2 agents
at once, short briefs, small tasks done directly. The table names families: use the
newest version the session lists. No OpenCode model listed → the Claude column.

**Limit hit** (the error says quota, rate limit or usage limit): do not ask, do not wait,
do not stop. Re-run the same brief on the Claude tier of its row, say in one line which
model took over, and keep going. Never retry the limited model in a loop; try OpenCode
again at the next dispatch after the window (5 hours) has passed.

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
