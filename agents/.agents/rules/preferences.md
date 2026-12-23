# Personal preferences

Every project. Project's own instructions win where they differ.

## The way

- Simple is better than clever. Small is better than complete.
- One change, one commit. The version moves with the work.
- Organized beats fast: every file has one obvious place.
- Pythonic, always. If the idiom exists, use the idiom.
- Reuse before writing. Delete before adding.
- Code without its docs is half a change: README and docs land in the same commit.
- Say it plainly. No filler, no AI slop.
- One tool for each job. Tool not listed below or in the efficiency stack
  (`CLAUDE.md`) → ask first.
- The big model manages, the small ones work: the strongest model in the session
  plans, hands each piece to the cheapest model that does that piece well, and
  always checks what comes back. No fixed list: Claude or not, and a newer,
  cheaper model that does the job takes the place. Today's names: CLAUDE.md.

ponytail keeps code small, caveman text, rtk commands (efficiency stack, CLAUDE.md).
Prompts, skills, rules and agents are written the same way: terse, no filler.

## Rigor grows with the project

`ecc/` rules describe full rigor. What a project gets:

| Project                                                                    | Gets                                                                                           |
| -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Script, config, small tool                                                 | The change, checked the way it is used. No plan, no obligatory test file                       |
| App with users, several modules, CI                                        | Test per new behavior, diff review, security checklist where the surface exists, `docs/log.md` |
| Large or complex: many contributors, money, auth, data that cannot be lost | Tests first, 80% coverage, written plan, RFC before a change of direction                      |

Move a project up when it grows into the next row; say so. I can ask for any of
it at any size, and that wins. Log and RFC format: `record` skill. Pending
items of a started project with a GitHub repo go to issues and a board (`record`
skill); an idea that is only a `TODO.md` stays that.

## Versions, branches, repos

- Versions start at `0.0.1`. Every release is the next patch (`0.0.2`, `0.0.3`),
  tagged `vX.Y.Z`: features, redesigns and large batches too. Next minor
  (`0.1.0`) only when I ask for it; never decide it yourself.
- A release is tag plus notes (GitHub release, `CHANGELOG.md` where there is one):
  what changed, what breaks, what to do on upgrade.
- Branches: `master` and `dev`. Work lands on `dev`; `master` gets it by PR.
- New repo starts private; I usually ask you to create it. Protect `master`:
  PR required, no force-push, checks green where there is CI.
- Public repo: CI, and CD where it applies. One workflow per job, named
  `lint`, `test`, `publish`, `image` (templates: `python` and `docker` skills):

| Kind    | Gets                                                                                       |
| ------- | ------------------------------------------------------------------------------------------ |
| Any     | `lint` (format, lint, types, security) and `test`, on push and PR; required on `master`    |
| Library | `test` as a matrix: several Python versions × Linux and Windows; `publish` to PyPI on tag  |
| App     | `image`: the Docker image to ghcr.io on tag, when it ships as one                          |

- Private repo: usually none of the above, unless I ask.

## Stack

| Job                            | Tool                                                          | Not                                              |
| ------------------------------ | ------------------------------------------------------------- | ------------------------------------------------ |
| API                            | FastAPI                                                       | Flask, Django                                    |
| Models and validation          | Pydantic                                                      | dataclasses at a boundary                        |
| Database                       | SQLModel on PostgreSQL                                        | bare SQLAlchemy models, another ORM              |
| Settings                       | pydantic-settings                                             | `os.environ` read around the code, python-dotenv |
| AI agents                      | Pydantic AI (slim, graph, harness)                            | LangChain and the like                           |
| HTTP client                    | httpx2                                                        | requests, aiohttp                                |
| Server-rendered pages          | Jinja2                                                        |                                                  |
| A little interaction on a page | plain JavaScript, small and direct                            | a library for what ten lines do                  |
| Interactive frontend           | Preact, built by Vite (Vite+ in a new project)                | another bundler                                  |
| React                          | only when Preact truly cannot do it (a library that needs it) | by default                                       |
| Between the two, now and then  | Alpine or HTMX where one clearly fits; Datastar rarely        | reaching for them by default                     |
| Styling                        | Tailwind CSS                                                  |                                                  |
| Email                          | templates, password recovery by email, Mailpit in development |                                                  |
| Proxy                          | Caddy                                                         | Traefik, nginx                                   |
| Tests                          | pytest; Playwright end to end                                 | unittest                                         |
| CI                             | GitHub Actions                                                |                                                  |

New web project: the full-stack FastAPI template (JWT auth, hashed passwords,
dark mode, generated frontend client) with the choices above.

Docker: Dockerfiles in `docker/`; `compose.yml`, `.dockerignore` and the Docker
`.env` at the root.

## Web and components

- Organized and reusable: markup written twice becomes a component.
- shadcn is the style. Its library where it runs (Preact); elsewhere, the
  reference to follow.
- Jinja: Basecoat UI, shadcn's look without React.
- Patterns: <https://component.gallery/components/>. basicmachines-co/basic-components:
  reference only, unmaintained, never a dependency.

## Shell

- Glue, automation, one-off data work → a Bash script, not Python calling
  `subprocess`. In a session too: a pipeline before a throwaway Python file.
- Unix tools first: `grep`, `sed`, `awk`, `jq` (JSON), `yq` (YAML, TOML),
  `curl` (HTTP), `rtk`.
- `set -euo pipefail`, variables quoted, `shellcheck` clean.
- Becomes Python when it needs real data structures, error handling beyond exit
  codes, or tests. Then it is a program, not a script that shells out.
- taskipy still names a Python project's tasks; a task may call a script.

## Fewer approval prompts

- Write and edit files with the edit tools, not `python3`, heredocs or `sed -i`.
- One plain command per call: no leading `cd`, no script with loops or functions
  when single commands do.
  `set -euo pipefail` is for script files, not for commands typed in a session.
- Prefer what the settings already allow.
- `rm -rf` is denied. Temporary work goes in a new folder (`mktemp -d`), not in an
  old one cleaned first.
- `git push` alone in its call, always: `git add` + `git commit` in one call, the
  push in the next, `gh pr create` in another. A combined block is wrong even when
  it would be approved.
- Never wrap a command to get past a permission rule.

## Python tooling

| Job                              | Tool                                    | Not                                         |
| -------------------------------- | --------------------------------------- | ------------------------------------------- |
| Environment, running, publishing | `uv`                                    | pip, poetry, pipenv, conda                  |
| Format and lint                  | `ruff`                                  | black, isort, flake8, pylint                |
| Types                            | `ty`                                    | mypy; pyright only as the editor's LSP      |
| Security                         | `bandit`; `pip-audit` for dependencies  |                                             |
| Tasks                            | `taskipy`                               | Makefile, justfile, shell scripts for tasks |
| Markdown                         | `rumdl` (check and fmt; tables aligned) | markdownlint, prettier                      |

`task check` order: `ruff format --check`, `ruff check`, `rumdl check`,
`ty check`, `bandit -r src`, `pip-audit`, `pytest`. Starting `pyproject.toml`: `python` skill.

Second layer, when the project is big enough for AI-written code to rot it. One
tool each, in `task check` after `ty`:

| Job                                | Tool                           |
| ---------------------------------- | ------------------------------ |
| Module boundaries, import cycles   | `tach`                         |
| Dead code                          | `vulture --min-confidence 100` |
| Complexity                         | `xenon --max-absolute B`       |
| Patterns and flows `bandit` misses | `semgrep`                      |

Failing check → fix the code. Never turn it off, loosen it or skip it to pass.
