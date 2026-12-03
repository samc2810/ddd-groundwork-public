# Constraints

Hard **process** rules for all contributors and AI assistants.
Architecture rules do **not** live here; they live in `docs/architecture.adl.md` so they can be enforced and traced.

## Git & Branching

### DO
- Work on feature branches (`feature/`, `fix/`, `refactor/`, `test/`, `docs/`, `chore/`).
- Open a pull request for every change; all merges go through review.
- Use conventional commits (`feat:`, `fix:`, `docs:`, ...).

### DON'T
- Commit directly to `main`.
- Force-push to shared branches.
- Merge with failing CI.

## Review

- Every PR links the spec (domain/feature) it implements.
- Changes to `docs/architecture.adl.md` or `docs/tech-stack.md` need an explicit reviewer sign-off.

## Data model notation

- Each domain that owns data describes it in `docs/<domain>/data.md`.
- Default notation: Mermaid `erDiagram` in a fenced `mermaid` block, **logical level only** (entities, relationships, cardinality, key fields), followed by short prose on field meaning and invariants.
- Physical details (types, indexes, constraints) stay in the schema artifacts (migrations, ORM models, API contracts), which remain their source of truth.
- Any other notation (DBML, PlantUML, D2, a `.mmd` file, ...) is allowed. To use one, change this section first: name the notation, the file name and how it is checked. Agents and reviewers follow what is written here.
- Chosen notation for this project: **Mermaid `erDiagram` in `data.md`** (default).

## Changelog

- Each domain records changes to its **existing** features in `docs/<domain>/changelog.md`. The file is created with the first entry.
- Format: based on Keep a Changelog. One section per date (`## YYYY-MM-DD`, or `## <version> - YYYY-MM-DD` if the project has releases), newest first, with the categories `Changed`, `Deprecated`, `Removed`, `Fixed`.
- One entry per change a user of the feature would notice, written in the same pull request as the change. No entry for new features (the Features table shows them), refactorings or wording fixes.
- An entry starts with a link to the feature's `description.md`, which holds the detail, and ends with `(author, ticket)`. The author is the git user name (`git config user.name`) unless stated otherwise.
- There is no changelog for `docs/architecture.adl.md` or `docs/tech-stack.md`: they state what holds now.

## Security

- Never commit secrets or credentials.
- Never log sensitive data.

## Deployment

- Deploy only from `main`, only with green CI.
