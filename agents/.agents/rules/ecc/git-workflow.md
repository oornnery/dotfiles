# Git workflow

Branches, versions and tags: `../preferences.md`.

## Commit message

Repository's own style wins. Otherwise:

```text
<type>: <description>

<optional body>
```

Types: feat, fix, refactor, docs, test, chore, perf, ci. No `Co-Authored-By`.

## Pull request

1. Read the whole commit history, not the last commit: `git diff <base>...HEAD`.
2. Summary of what changed and why; test plan.
3. `git push -u` on a new branch.
