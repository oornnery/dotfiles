# Coding style

## Principles

- **KISS**: simplest thing that works. Clarity over cleverness. No premature optimization.
- **DRY**: repeated logic → shared function. Abstract when repetition is real, not guessed.
- **YAGNI**: nothing before it is needed. No interface from one implementation,
  no factory for one product, no option for a value that never varies. A deliberate
  boundary (repository over storage, `patterns.md`) earns its place at the first use.
- **Immutability**: prefer new objects to mutating shared data or data crossing a
  boundary. Local mutation that is the language's idiom (building a list) is fine.

## Files

Many small files over few large. 200-400 lines typical, 800 soft ceiling (tests,
generated and vendored files excepted). High cohesion, low coupling. Organize by
feature, not by type.

## Errors and input

- Handle errors where they can be dealt with. Never swallow silently.
- User-facing message friendly; detailed context in the server log.
- Validate at system boundaries, with a schema where one exists. Fail fast, clear
  message. Never trust external data (API responses, user input, file content).

## Names

Language rule wins on casing. Name says what the thing holds or does. Booleans
read as claims. Constants and types visually distinct where the language does it.

## Smells

Deep nesting (>4) → early returns. Magic numbers → named constants. Long
functions (>50 lines) → split by responsibility.
