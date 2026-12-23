---
name: python
description: My Python baseline - the pyproject.toml a project starts from (uv, ruff, ty, bandit, pip-audit, pytest, rumdl, taskipy), the task check order, the GitHub Actions workflows (lint, test, publish), and how I build a library or an API. Use when starting or configuring a Python project, its CI, a library release, or a FastAPI service.
---

Existing project decisions win. Tools and what they replace: `rules/preferences.md`.

## Baseline

The full version. Cut it to the project before using it; ask when unsure:

| Project                         | Keeps                                                                           |
| ------------------------------- | ------------------------------------------------------------------------------- |
| POC, MVP, validating an idea    | `[project]`, ruff, ty. No build system, no wheel, no tests unless I ask         |
| Script or app that is only run  | The above plus bandit and taskipy. No `[build-system]`, no wheel                |
| Installed package, CLI, library | All of it: `[build-system]` and the wheel target exist to build and publish     |

A tool stays only when its target exists: no Markdown beyond a README → no
rumdl (dev group, `[tool.rumdl]`, the lint task); no `src/` to scan → no bandit; no dependencies → no pip-audit;
nothing to run in sequence → no taskipy.

Tests come in when the idea is validated and the project grows
(`rules/preferences.md`, "Rigor grows with the project"). Without tests, drop
pytest, `[tool.pytest.ini_options]`, `PT` and the `test` task from `check`.

Set the name, then `uv sync` and `uv run task check`.

```toml
[project]
name = "myapp"
version = "0.0.1"
description = ""
readme = "README.md"
requires-python = ">=3.12"
dependencies = []

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["src/myapp"]

[dependency-groups]
dev = [
    "bandit>=1.8",
    "pip-audit>=2.7",
    "pytest>=8.0",
    "pytest-cov>=6.0",
    "ruff>=0.11",
    "rumdl>=0.4",
    "taskipy>=1.14",
    "ty>=0.0.26",
]

[tool.ruff]
line-length = 100
src = ["src", "tests"]

[tool.ruff.lint]
select = [
    "E", "W", "F",  # pycodestyle, pyflakes
    "I",            # import order
    "UP",           # modern syntax
    "B", "SIM",     # likely bugs, needless branches
    "RUF", "C4",    # ruff's own, comprehensions
    "N",            # naming
    "PT",           # pytest style
    "TC", "TID",    # typing-only imports, tidy imports
    "PTH",          # pathlib over os.path
    "PERF",         # small performance wins
    "LOG", "G",     # logging
    "S",            # security, with bandit
    "C90",          # complexity (mccabe)
]

[tool.ruff.lint.mccabe]
max-complexity = 10

[tool.ruff.lint.per-file-ignores]
"tests/**/*.py" = ["S101"]    # assert is what a test is for
"**/__init__.py" = ["F401"]   # re-exports

[tool.ruff.format]
quote-style = "single"
docstring-code-format = true

[tool.ty.rules]
all = "error"

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = ["--strict-markers", "--tb=short"]

[tool.coverage.run]
source = ["src"]
branch = true

[tool.rumdl]
disable = ["MD013", "MD033"]   # line length, inline HTML

[tool.rumdl.MD060]
enabled = true
style = "aligned"              # table columns padded to line up

[tool.taskipy.tasks]
fmt = "ruff format . && ruff check . --fix && rumdl fmt ."
lint = "ruff format --check . && ruff check . && rumdl check ."
type = "ty check"
sec = "bandit -q -r src && pip-audit"
test = "pytest"
check = "task lint && task type && task sec && task test"
```

`task fmt` rewrites. `task check` only reports: lint (ruff, rumdl) → types (ty) →
security (bandit, pip-audit for CVEs in dependencies) → tests (pytest). Failing check → fix the code, never loosen it.

## CI

GitHub Actions, public repos. One file per job; the file name, the workflow
`name:` and the check the PR shows are the same word, fixed across projects:

| File          | Runs on  | Does                                                        |
| ------------- | -------- | ----------------------------------------------------------- |
| `lint.yml`    | push, PR | `task lint`, `task type`, `task sec`. Linux only            |
| `test.yml`    | push, PR | `task test`. A library: Python versions × Linux and Windows |
| `publish.yml` | tag `v*` | `uv build`, then PyPI (library only)                        |
| `image.yml`   | tag `v*` | The Docker image to ghcr.io (app only: `docker` skill)      |

`lint` and `test` are the required checks on `master`. (`task check` locally
runs all of them, tests included.) Triggers: `push` to
`master` and `dev`, `pull_request` to `master`. Third-party actions by major tag
(`@v7`), or the full one where there is no major (`setup-uv`); `permissions: contents: read` on top, wider only on the job that needs it.
A private repo gets none of this unless asked.

`.github/workflows/lint.yml`:

```yaml
name: lint
on:
  push:
    branches: [master, dev]
  pull_request:
    branches: [master]
permissions:
  contents: read
jobs:
  lint:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v7
      - uses: astral-sh/setup-uv@v10.4.2
      - run: uv sync --locked
      - name: Format and lint
        run: uv run task lint
      - name: Types
        run: uv run task type
      - name: Security
        run: uv run task sec
```

`.github/workflows/test.yml` (an app: drop the matrix, keep `ubuntu-latest`):

```yaml
name: test
on:
  push:
    branches: [master, dev]
  pull_request:
    branches: [master]
permissions:
  contents: read
jobs:
  test:
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, windows-latest]
        python: ["3.12", "3.13", "3.14", "3.15"]   # `requires-python` up to the newest stable
    runs-on: ${{ matrix.os }}
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v7
      - uses: astral-sh/setup-uv@v10.4.2
      - run: uv sync --locked --python ${{ matrix.python }}
      - run: uv run task test
```

`.github/workflows/publish.yml`: trusted publishing, no token stored. Register the
project at pypi.org (Publishing → GitHub, workflow `publish.yml`, environment
`pypi`) once.

```yaml
name: publish
on:
  push:
    tags: ["v*"]
permissions:
  contents: read
jobs:
  publish:
    runs-on: ubuntu-latest
    environment: pypi
    permissions:
      id-token: write          # trusted publishing
    steps:
      - uses: actions/checkout@v7
      - uses: astral-sh/setup-uv@v10.4.2
      - run: uv build
      - uses: pypa/gh-action-pypi-publish@release/v1
```

The tag must equal `version` in `pyproject.toml` (`vX.Y.Z`): bump, commit, then tag.

## Library

- Public API small and explicit: what `__init__.py` exports is the contract; the
  rest is private (`_module`).
- Version and tag: `rules/preferences.md` (from `0.0.1`, tag `vX.Y.Z`).
- Public repo: CI as above, with the matrix and `publish.yml` from the tag.
- `py.typed`, a README that shows the first use, a changelog entry per release.

## API

- FastAPI, SQLModel on PostgreSQL, pydantic-settings.
- Validate at the edge: request and response models at the route, nothing
  unvalidated past it.
- Logic out of the routes: route → service → storage. Routes parse, call, answer.
- Settings in one `Settings` class, read once; no `os.environ` around the code.
- Explicit transactions; schema changes by Alembic migration, never by hand.
- Server owns authorization; check it in the service, not only in the route.
