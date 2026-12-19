---
name: python-web
description: FastAPI, Jinja2, Preact, Pydantic, SQLModel, Alembic, HTML-first UI, auth, forms, persistence, Docker with Caddy, and server-rendered application guidance.
---

# Python web

Prefer repository stack. For new HTML-first apps, default to FastAPI + Jinja2 with
small progressive enhancement, in this order: plain JavaScript, small and direct,
for a little interaction; a Preact component built by Vite, mounted on the page,
for a real interface (React only when Preact truly cannot do it); Alpine or HTMX
only where one clearly fits, Datastar rarely. The rest stays server-rendered.

## Read

- Route/template/data/auth boundaries: `references/architecture.md`
- Implementation workflow and patterns: `references/implementation.md`
- Final behavior and release checks: `references/checklists.md`
- Docker for a new project (the Dockerfile and the Caddyfile in `docker/`;
  compose, `.dockerignore` and `.env` at the root): `references/docker.md`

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
