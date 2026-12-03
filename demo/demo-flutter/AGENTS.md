# AGENTS.md

Entry point for AI agents. Keep this file short; it points to the sources of truth.

## Read before writing code

1. `docs/architecture.adl.md`: rules you must obey (each has an ID).
2. `docs/tech-stack.md`: approved and forbidden technology.
3. `docs/clock/description.md` and `examples.md`: the domain.
4. `docs/clock/analog-clock/description.md` and `examples.md`: the feature to build.
5. `constraints.md`: process and testing rules.

## Working rules

- The docs are the source of truth. If code and docs disagree, stop and ask which is right.
- Do not invent requirements. If a spec is missing or ambiguous, ask.
- Do not add a dependency that is not approved in `docs/tech-stack.md`.
- **Write feature tests only, no unit tests** (see `constraints.md`).
- Every scenario in `examples.md` gets exactly one feature test (plain Dart), named after the scenario heading.
- Every business rule (`BR-nn`) and edge case (`EC-nn`) in a feature description is cited by a scenario's `Covers:` line. If a rule has no scenario, ask for one; do not invent it.
- Before finishing, run `dart run tool/check_architecture.dart` and fix any reported rule violations.
- Reference ADL rule IDs (e.g. `ARCH-01`) in tests and PR descriptions when relevant.

## Project overview

A single Flutter app showing a small analogue clock with the current local time.

## Project layout

Planned: `lib/` for code, `test/features/` for feature tests, `docs/` for these documents. Stack details live in `docs/tech-stack.md`.
