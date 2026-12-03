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
- Write **feature tests only**: each test sends an HTTP request to the app the way an API client would (Symfony `WebTestCase` + `KernelBrowser`), starting from a scenario in a feature's `examples.md` (`docs/<domain>/<feature>/examples.md`). Domain-level `examples.md` files are narrative and are not tested directly.
- Map every feature-level scenario to exactly one test, tagged `#[TestDox('<scenario heading>')]` with the exact heading.
- Give every business rule and edge case in a feature's `description.md` an ID (`BR-nn`, `EC-nn`) and cite it in the `Covers:` line of at least one scenario that really exercises it. A rule that cannot have a scenario is marked `(open)` or `(no scenario: <reason>)`.
- Control time in tests by replacing the clock service with `Symfony\Component\Clock\MockClock`, never with real waiting or `sleep()`.
- Run `php tools/check_architecture.php` in CI. It is a static check of the ADL rules, not a unit test.

### DON'T
- Write unit tests. The project deliberately has none: behaviour is verified through the HTTP API, not through isolated classes.
- Add a test that has no corresponding example scenario.
- Add a scenario that cites no business rule, edge case or ADL rule.

## Data model notation

- A domain that owns data describes it in `docs/<domain>/data.md` as a Mermaid `erDiagram`, logical level only, plus short prose.
- Another notation is allowed only after this section is changed to name it.
- Chosen notation: **Mermaid `erDiagram` in `data.md`** (default).

## Security

- Never commit secrets or credentials.

## Deployment

- Not applicable for this demo (no deployment).
