# AGENTS.md

Entry point for AI agents. Keep this file short; it points to the sources of truth.

## Read before writing code

1. `docs/architecture.adl.md`: rules you must obey (each has an ID).
2. `docs/tech-stack.md`: approved and forbidden technology.
3. `docs/greeting/description.md` and `examples.md`: the domain.
4. `docs/greeting/greet-by-time/` and `docs/greeting/greet-language/`: the features to build (`description.md` and `examples.md` each).
5. `constraints.md`: process and testing rules.

## Working rules

- The docs are the source of truth. If code and docs disagree, stop and ask which is right.
- Do not invent requirements. If a spec is missing or ambiguous, ask.
- Do not add a dependency that is not approved in `docs/tech-stack.md`.
- **Write feature tests only, no unit tests** (see `constraints.md`).
- Every scenario in a feature-level `examples.md` gets exactly one feature test, tagged `#[TestDox('<scenario heading>')]`.
- Every business rule (`BR-nn`) and edge case (`EC-nn`) in a feature description is cited by a scenario's `Covers:` line. If a rule has no scenario, ask for one; do not invent it.
- Before finishing, run `php tools/check_architecture.php` and fix any reported rule violations.
- Follow SOLID, DRY and PSR-1/4/12/20 (ADL `SOLID-*`, `DRY-01`, `STD-*`). Run `vendor/bin/php-cs-fixer fix --dry-run --diff` before finishing.
- Reference ADL rule IDs (e.g. `ARCH-01`) in the check script and in PR descriptions when relevant.
- Run `composer` and `php` through Docker if they are not installed on the host (see `README.md`).

## Project overview

A small Symfony JSON API with one endpoint, `GET /api/greeting`, that greets a name by time of day, in English or German.

## Project layout

`src/Controller/` thin HTTP layer, `src/Greeting/Application/` use case, `src/Greeting/Domain/` framework-free logic, `tests/Feature/` feature tests, `tools/` architecture check, `docs/` these documents. Details in `docs/architecture.adl.md`.
