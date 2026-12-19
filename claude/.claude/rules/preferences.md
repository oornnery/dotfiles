# Personal preferences

For every project. A project's own instructions win where they differ.

## The way

In the manner of the Zen of Python:

- Simple is better than clever. Small is better than complete.
- One change, one commit. The version moves with the work.
- Organized beats fast: every file has one obvious place.
- Pythonic, always. If the idiom exists, use the idiom.
- Reuse before writing. Delete before adding.
- Code without its docs is half a change: README and docs land in the same commit.
- Say it plainly. No filler, no AI slop.
- One tool for each job. A tool that is not listed below needs my yes first.

ponytail keeps the code small, caveman the text, rtk the commands (the
efficiency stack in CLAUDE.md).

## Rigor grows with the project

The rules in `ecc/` describe full rigor. How much of it a project gets:

| The project | What it gets |
| ----------- | ------------ |
| A script, a config, a small tool | The change, checked the way it will be used. No plan, no test file by obligation |
| An app with users, several modules, CI | A test for each new behavior, a review of the diff, the security checklist where the code has that surface |
| Large or complex: many contributors, money, auth, data that cannot be lost | Tests first, 80% coverage, a written plan, an RFC before a change of direction |

Move a project up when it grows into the next row, and say so when you do. I
can ask for any of it at any size, and that wins.

## Stack

| Job | Tool | Not |
| --- | ---- | --- |
| API | FastAPI | Flask, Django |
| Models and validation | Pydantic | dataclasses at a boundary |
| Database | SQLModel on PostgreSQL | bare SQLAlchemy models, another ORM |
| Settings | pydantic-settings | `os.environ` read around the code, python-dotenv |
| AI agents | Pydantic AI (slim, graph, harness) | LangChain and the like |
| HTTP client | httpx2 | requests, aiohttp |
| Server-rendered pages | Jinja2 | |
| A little interaction on a page | plain JavaScript, small and direct | a library for what ten lines do |
| Interactive frontend | Preact, built by Vite (Vite+ in a new project) | React, another bundler |
| Between the two, now and then | Alpine or HTMX, where one clearly fits; Datastar rarely | reaching for them by default |
| Styling | Tailwind CSS | |
| Email | templates, password recovery by email, Mailpit in development | |
| Proxy | Caddy | Traefik, nginx |
| Tests | pytest; Playwright end to end | unittest |
| CI | GitHub Actions | |

The shape of a new web project is the full-stack FastAPI template (JWT auth,
hashed passwords, dark mode, a generated frontend client) with the choices above.

Docker: the Dockerfiles in a `docker/` folder; `compose.yml`, `.dockerignore`
and the Docker `.env` at the root.

## Web and components

- Components are organized and reusable: markup written twice becomes a component.
- shadcn is the style. Its library where it runs (Preact); where it does not,
  it is the reference to follow.
- Jinja: Basecoat UI, shadcn's look without React.
- For patterns, <https://component.gallery/components/>. basicmachines-co/basic-components
  is a reference only: it is unmaintained, never a dependency.

## Python tooling

| Job | Tool | Not |
| --- | ---- | --- |
| Environment, running, publishing | `uv` | pip, poetry, pipenv, conda |
| Format and lint | `ruff` | black, isort, flake8, pylint |
| Types | `ty` | mypy; pyright only as the editor's LSP |
| Security | `bandit` | |
| Tasks | `taskipy` | Makefile, justfile, shell scripts for tasks |

`task check` runs them in this order: `ruff format --check`, `ruff check`,
`ty check`, `bandit -r src`, `pytest`. The Python skill has the `pyproject.toml`
to start from.

A second layer, when a project is big enough for AI-written code to rot it. One
tool each, added to `task check` after `ty`:

| Job | Tool |
| --- | ---- |
| Module boundaries and import cycles | `tach` |
| Dead code | `vulture --min-confidence 100` |
| Complexity | `xenon --max-absolute B` |
| Patterns and flows `bandit` misses | `semgrep` |
| CVEs in dependencies | `pip-audit` |

A failing check is fixed in the code. It is never turned off, loosened or
skipped to pass.
