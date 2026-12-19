# Testing

Dose follows the project's size: "Rigor grows with the project", `../preferences.md`.
Small project: check the change the way it is used; no obligatory test file.

## Growing project

- Test per new non-trivial behavior; regression test per bug fixed.
- Unit (functions, components), integration (API endpoints, database), end to
  end (critical user flows).

## Large or complex, or when asked

- Tests first: write, see it fail, least code that passes, refactor.
- 80% coverage floor.

## Failing test

Check isolation → check mocks → fix the implementation, not the test (unless the
test is wrong).

## Shape

Arrange, act, assert. Name says the behavior:

```python
def test_returns_empty_list_when_no_market_matches() -> None: ...
def test_raises_when_api_key_is_missing() -> None: ...
```
