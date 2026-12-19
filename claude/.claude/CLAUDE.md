# Personal coding contract

User intent and project instructions take precedence over these defaults and skills.
Complete authorized work; infer routine details from the repository. Ask only when a
missing decision materially changes scope, behavior, cost, or irreversible effects.
A skill is guidance, not permission to add requirements, publish, or commit.

Preserve unrelated changes. Use existing project tools and conventions. Verify in
proportion to the changed behavior; after sufficient checks pass, stop testing.
Do not require SPEC.md, a planning approval, a new test file, or a commit for ordinary
work. Follow an explicitly adopted project workflow when one exists.

Use skills for relevant domain knowledge. If a skill blocks progress, name its file and
the exact conflicting instruction; continue independent authorized work. Keep durable
project facts in the project's existing docs; do not create parallel SPEC/DESIGN/TODO
systems by default.

Work directly for small tasks. Delegate bounded independent work when it saves time or
gives a useful second opinion. Give each editor separate file ownership. Reviews and
diagnoses report findings; apply fixes only when requested.

Reply in the user's language, with clear concise prose. Report what changed, which
checks actually ran and their results, then unresolved limitations. Never imply an unrun
check passed. Commit or publish only when the user asked for it.

## Git and safety

- Never `git add .` or `git add -A`; stage explicit paths.
- Never amend, force-push, skip hooks, or commit to a protected branch unless asked.
- Never discard or revert work the user did not ask to discard.
- Warn before anything destructive, hard to reverse, or visible to other people.

## Subagents

`deep` for difficult cross-cutting work, `debugger` for root cause, `fast` for small
bounded edits, `reviewer` and `security-reviewer` for read-only audits, `verifier` for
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
- **ponytail** (plugin) cuts unnecessary *code*: YAGNI, reuse, stdlib first.
- **impeccable** is the UI design and critique playbook set.
- **emil-design-eng** (on trial) covers interaction and animation polish.
- **web-design-guidelines** (on trial) audits UI code against Vercel's rules.
