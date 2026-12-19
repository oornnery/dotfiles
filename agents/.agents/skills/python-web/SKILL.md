---
name: python-web
description: FastAPI, Jinja2, Preact, Pydantic, SQLModel, Alembic, HTML-first UI, auth, forms, persistence, Docker with Caddy, and server-rendered application guidance.
---

# Python web

Prefer repository stack. For new HTML-first apps, default to FastAPI + Jinja2 with
small progressive enhancement. Where a page needs real interaction, a Preact
component built by Vite, mounted on that page; the rest stays server-rendered.

## Read

- Route/template/data/auth boundaries: `references/architecture.md`
- Implementation workflow and patterns: `references/implementation.md`
- Final behavior and release checks: `references/checklists.md`
- Docker for a new project: `assets/docker/` (the Dockerfile, the Caddyfile) goes
  to `docker/`; `assets/compose.yml`, `assets/dockerignore` (as `.dockerignore`)
  and `assets/env.example` (as `.env`) go to the project root

## Rules

- Validate input at route/form/API boundary.
- Keep business logic in services/domain, not routes or templates.
- Keep templates presentation-focused and escape by default.
- Use explicit transactions and migration history.
- Server owns authorization.
- Design success, validation, empty, error, and retry states together.
- Build one vertical slice before broad scaffolding.
- Avoid Celery, Redis, GraphQL, a full SPA, and complex build systems unless
  requirements justify them.
