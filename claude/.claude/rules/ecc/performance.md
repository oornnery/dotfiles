# Performance

- **Models**: routing is in `CLAUDE.md` (Subagents, Model routing). Cheap and fast
  for mechanical work, the strongest for orchestration, decisions and review.
- **Context**: keep large refactors, multi-file features and hard debugging out
  of the last 20% of the window. Single-file edits, docs and simple fixes are fine there.
- **Reasoning**: raise effort (`/effort high`) and use plan mode for work that
  needs depth; several critique rounds, or sub-agents with split roles, for analysis.
- **Build fails**: read the error, fix one thing, verify, repeat.
