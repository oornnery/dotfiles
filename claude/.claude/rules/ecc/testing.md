# Testing

How much of this applies follows the project's size: see "Rigor grows with the
project" in `../preferences.md`. In a small project, check the change the way it
will be used; a test file is not an obligation.

## What a growing project gets

- A test for each new non-trivial behavior, and a regression test for each bug fixed.
- Unit tests for functions and components; integration tests for API endpoints
  and database operations; end-to-end tests for the critical user flows.

## What a large or complex project gets, or any project when asked

- Tests first: write the test, see it fail, write the least code that passes,
  refactor.
- 80% coverage as the floor.

## When a test fails

1. Check test isolation.
2. Verify the mocks are correct.
3. Fix the implementation, not the test, unless the test is wrong.

## Structure

Arrange, act, assert. Names that say the behavior under test:

```python
def test_returns_empty_list_when_no_market_matches() -> None: ...
def test_raises_when_api_key_is_missing() -> None: ...
```
