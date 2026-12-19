---
name: python
description: Modern Python implementation, debugging, typing, packaging, asyncio, testing, and uv guidance. Use for Python source, pyproject.toml, pytest, Ruff, ty, libraries, CLIs, or services.
---

# Python engineering

Read project contract, `pyproject.toml`, active lockfile, Python version, nearest code
and tests, then CI. Existing project decisions override these defaults.

## Reference map

- Core implementation and data modeling: `references/modern.md`
- Type design and type-checking: `references/typing.md`
- Async/concurrency/cancellation: `references/asyncio.md`
- pytest and regression strategy: `references/testing.md`
- Packaging, uv, scripts, and releases: `references/packaging.md`
- A new project's `pyproject.toml` (uv, ruff, ty, bandit, pytest, taskipy with
  `task check`): `references/baseline.md`

## Rules

- Prefer stdlib and installed packages.
- Type public boundaries and non-obvious structures.
- Validate external data before domain logic.
- Keep exceptions specific and preserve cause when translating.
- Use context managers for files, locks, transactions, clients, and resources.
- Keep async code non-blocking and cancellation-safe.
- Avoid mutable defaults, import side effects, hidden globals, broad exception
  swallowing, and speculative abstractions.
- Match configured formatter, linter, type checker, tests, and supported Python.
- New non-trivial behavior gets a focused regression test.

## Verification

Use the project's commands for the affected behavior. Packaging changes need an
artifact/import check; typing changes need the configured checker. Ordinary edits
do not require running every tool or the full suite after focused checks suffice.
