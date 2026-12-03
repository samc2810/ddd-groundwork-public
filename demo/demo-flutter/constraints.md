# Constraints

Hard **process** rules for all contributors and AI assistants.
Architecture rules do **not** live here; they live in `docs/architecture.adl.md`.

## Git & Branching

### DO
- Work on feature branches (`feature/`, `fix/`, `docs/`, `chore/`).
- Open a pull request for every change.
- Use conventional commits (`feat:`, `fix:`, `docs:`, ...).

### DON'T
- Commit directly to `main`.
- Force-push to shared branches.
- Merge with failing CI.

## Testing

### DO
- Write **feature tests only**: each test exercises the app the way a user would, starting from a scenario in a feature's `examples.md` (`docs/<domain>/<feature>/examples.md`). Domain-level `examples.md` files are narrative and are not tested directly.
- Map every feature-level example scenario to exactly one feature test whose name contains the scenario heading. Tests for behavioural ADL rules also carry the rule ID in brackets, e.g. `[ARCH-04]`.
- Give every business rule and edge case in a feature's `description.md` an ID (`BR-nn`, `EC-nn`) and cite it in the `Covers:` line of at least one scenario that really exercises it. A rule that cannot have a scenario is marked `(open)` or `(no scenario: <reason>)`.
- Control time in tests with a fake `Now` function (see ADL `ARCH-01`), never with real waiting.
- Write feature tests as plain Dart tests named after the scenario headings (no Gherkin generator).
- Run `tool/check_architecture.dart` in CI. It is a static check of the ADL rules, not a unit test.

### DON'T
- Write unit tests. The project deliberately has none: behaviour is verified through features, not through isolated classes or functions.
- Add a test that has no corresponding example scenario or ADL rule.
- Add a scenario that cites no business rule, edge case or ADL rule.
- Add Gherkin/BDD generator packages (see `docs/tech-stack.md`).

## Data model notation

- A domain that owns data describes it in `docs/<domain>/data.md` as a Mermaid `erDiagram`, logical level only, plus short prose.
- Another notation is allowed only after this section is changed to name it.
- Chosen notation: **Mermaid `erDiagram` in `data.md`** (default).

## Security

- Never commit secrets or credentials.

## Deployment

- Not applicable for this demo (no deployment).
