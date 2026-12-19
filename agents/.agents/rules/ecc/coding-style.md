# Coding style

The rest is ponytail and `../preferences.md`. These are the fixed limits:

- Function: 50 lines. File: 200-400 typical, 800 ceiling (tests, generated and
  vendored files excepted; anything else over it states why).
- Nesting: 4 levels; early returns before that.
- Organize by feature, not by type.
- No abstraction before the second caller. A deliberate boundary (storage behind
  an interface) is not one.
- Validate at system boundaries; never trust external data.
- Never swallow an error silently.
- Magic number → named constant.
