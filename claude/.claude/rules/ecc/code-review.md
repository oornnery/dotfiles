# Code review

Dose follows the project's size: "Rigor grows with the project", `../preferences.md`.
Small change in a small project: read it over, no agent.

## When

Project with users or CI: after non-trivial code, before a commit to a shared
branch, before merging a PR, on architectural change. Before asking for review:
CI green, no conflicts, branch up to date.

**Security review (`security-reviewer` agent) when the change touches**: auth,
user input, database queries, file system, external API calls, crypto, payments.

## Order

`git diff` → security → quality → run the relevant tests → coverage, where the
project holds a floor.

## Checklist

- Readable, well named. Functions <50 lines, files <800 (or a stated reason), nesting ≤4.
- Errors handled explicitly. No hardcoded secrets. No debug statements.
- Tests for new behavior, at the level the project asks.
- Bug fix at the cause: check the function's other callers; one guard in the
  shared function beats a guard in each caller.

## Catch

- **Security**: hardcoded credentials, SQL built by concatenation, unescaped
  input (XSS), unsanitized paths, missing CSRF, auth bypass.
- **Quality**: large functions and files, deep nesting, missing error handling,
  mutation of shared data, missing tests.
- **Performance**: N+1 queries, no pagination, unbounded queries, missing cache
  on expensive work.

## Severity

| Level    | Means                                             | Action                  |
| -------- | ------------------------------------------------- | ----------------------- |
| CRITICAL | Vulnerability or data loss                        | Block: fix before merge |
| HIGH     | Bug or significant quality issue                  | Should fix before merge |
| MEDIUM   | Maintainability (unexplained file over 800 lines) | Consider                |
| LOW      | Style                                             | Optional                |

Approve with no CRITICAL or HIGH. HIGH only → merge with caution. CRITICAL → block.
