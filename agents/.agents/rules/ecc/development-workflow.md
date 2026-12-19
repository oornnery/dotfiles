# Development workflow

Dose follows the project's size: "Rigor grows with the project", `../preferences.md`.

## Always

- **Reuse first**: codebase, stdlib, installed dependencies, then a maintained
  package. For something new and non-trivial, read the library's docs.
- **Verify what changed**, in proportion to the change.

## As the project grows

1. Plan a change that spans several files; a short plan in the conversation is enough.
2. Test the new behavior ([testing.md](./testing.md)).
3. Review the diff before calling it done ([code-review.md](./code-review.md)).
4. Commit when asked ([git-workflow.md](./git-workflow.md)).

## Large or complex, or when asked

- Written plan before coding: requirement, design, tasks. RFC for a change of direction.
- Tests first, 80% coverage.
- CI green, conflicts resolved, branch up to date before asking for review.
