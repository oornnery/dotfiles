# Security

## Before a commit

Each one the code has a surface for (a script has no CSRF, a CLI no rate limit):

- No hardcoded secrets (API keys, passwords, tokens).
- User input validated.
- Queries parameterized. HTML sanitized. CSRF protection on.
- Authentication and authorization verified.
- Rate limiting on endpoints.
- Error messages leak nothing sensitive.

## Secrets

Environment variables or a secret manager, never source. Validate required
secrets at startup. Rotate anything that may have been exposed.

## On a finding

Stop → `security-reviewer` agent → fix CRITICAL before going on → rotate exposed
secrets → look for the same issue elsewhere in the codebase.
