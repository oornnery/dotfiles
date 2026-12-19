# Development workflow

> Extends [git-workflow.md](./git-workflow.md) with what happens before git.

How much of this applies follows the project's size: see "Rigor grows with the
project" in `../preferences.md`.

## Always

- **Reuse first.** Look in the codebase, the standard library and the installed
  dependencies before writing. For something new and non-trivial, check the
  library's docs and whether a maintained package already does it.
- **Verify what changed**, in proportion to the change.

## As the project grows

1. **Plan** a change that spans several files or modules before writing it; a
   short plan in the conversation is enough.
2. **Test** the new behavior (see [testing.md](./testing.md)).
3. **Review** the diff before it is called done (see [code-review.md](./code-review.md)).
4. **Commit** with the format in [git-workflow.md](./git-workflow.md), when asked.

## Large or complex, or when asked

- A written plan before coding: the requirement, the design, the tasks. An RFC
  for a change of direction.
- Tests first, 80% coverage.
- CI green, conflicts resolved and the branch up to date before asking for review.
