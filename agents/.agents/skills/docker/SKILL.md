---
name: docker
description: My Docker layout - Dockerfiles in docker/, compose.yml, .dockerignore and .env at the root, Caddy as the proxy, the image workflow to ghcr.io. Use when adding Docker, compose, a reverse proxy or an image build to a project.
---

The Dockerfiles in `docker/`; `compose.yml`, `.dockerignore` and the Docker
`.env` at the project root. Caddy is the proxy.

`docker/Dockerfile`, built from the root (`docker compose build`):

```dockerfile
FROM python:3.12-slim

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
WORKDIR /app

# The dependencies first: this layer is kept until the lockfile changes.
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project

COPY README.md ./
COPY src/ src/
RUN uv sync --frozen --no-dev

EXPOSE 8000
CMD ["uv", "run", "--no-sync", "fastapi", "run", "src/myapp/main.py", "--port", "8000"]
```

`docker/Caddyfile`. `SITE_ADDRESS` is a domain in production (Caddy gets its
certificate) and `localhost` in development:

```caddyfile
{$SITE_ADDRESS:localhost} {
	encode zstd gzip
	reverse_proxy app:8000
}
```

`compose.yml`:

```yaml
services:
  app:
    build:
      context: .
      dockerfile: docker/Dockerfile
    env_file: .env
    environment:
      DATABASE_URL: postgresql+psycopg://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:17-alpine
    environment:
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: ${POSTGRES_DB}
    volumes:
      - db:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}"]
      interval: 5s
      retries: 10

  caddy:
    image: caddy:2-alpine
    ports:
      - "80:80"
      - "443:443"
    environment:
      SITE_ADDRESS: ${SITE_ADDRESS:-localhost}
    volumes:
      - ./docker/Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy:/data
    depends_on:
      - app

volumes:
  db:
  caddy:
```

`.env`, read by compose for itself and given to the app:

```dotenv
SITE_ADDRESS=localhost
POSTGRES_USER=app
POSTGRES_PASSWORD=change-me
POSTGRES_DB=app
```

`.dockerignore`:

```text
.git
.venv
.env
__pycache__
*.pyc
.pytest_cache
.ruff_cache
node_modules
dist
```

## Image on GitHub

A public app that ships as an image: `image.yml`, from the tag `vX.Y.Z`, to
`ghcr.io/<owner>/<repo>` with the tags `X.Y.Z` and `latest`. The name is fixed
across projects (`ci` section of the `python` skill). No token: the built-in
`GITHUB_TOKEN` pushes to the repo's own package.

```yaml
name: image
on:
  push:
    tags: ["v*"]
permissions:
  contents: read
jobs:
  image:
    runs-on: ubuntu-latest
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v7
      - uses: docker/setup-buildx-action@v4
      - uses: docker/login-action@v4
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - id: meta
        uses: docker/metadata-action@v6
        with:
          images: ghcr.io/${{ github.repository }}
          tags: |
            type=semver,pattern={{version}}
            type=raw,value=latest
      - uses: docker/build-push-action@v7
        with:
          context: .
          file: docker/Dockerfile
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
```

The package is private until set public in its GitHub settings.
