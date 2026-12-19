# Code review

Dose follows the project's size: "Rigor grows with the project", `../preferences.md`.
Small change in a small project: read it over, no agent.

- **When**, in a project with users or CI: after non-trivial code, before a commit
  to a shared branch, before merging a PR.
- **`security-reviewer` agent** when the change touches auth, user input,
  database queries, file system, external API calls, crypto or payments.
- **Order**: `git diff` → security → quality → the relevant tests.
- **Bug fix at the cause**: check the function's other callers; one guard in the
  shared function beats a guard in each caller.

| Level    | Means                                             | Action                  |
| -------- | ------------------------------------------------- | ----------------------- |
| CRITICAL | Vulnerability or data loss                        | Block: fix before merge |
| HIGH     | Bug or significant quality issue                  | Should fix before merge |
| MEDIUM   | Maintainability (unexplained file over 800 lines) | Consider                |
| LOW      | Style                                             | Optional                |
