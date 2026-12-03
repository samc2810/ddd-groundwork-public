# Tech Stack

Policy, not inventory. The dependency manifest (`composer.json`, `package.json`, ...) is the source of truth for exact versions; this file declares what is **intended and allowed**.

CI compares the constraints below against the manifest and fails on drift.

## Stack

| Concern | Choice | Constraint |
|---------|--------|------------|
| Language | PHP | ^8.4 |
| Framework | Laravel | major N |
| Test runner | Pest | major N |
| Acceptance tests | Gherkin + Pest (or Cucumber) | — |
| Manifest | `composer.json` | source of truth |

<!-- Replace with your own stack. -->

## Approved libraries (by purpose)

| Purpose | Library |
|---------|---------|
| Authentication | Sanctum |
| Testing | Pest |

## Forbidden / replaced

| Item | Reason |
|------|--------|
| Raw SQL outside migrations | Use the ORM/query builder (see ADL `ARCH-02`). |

## Adding a dependency

1. Check whether an approved library already covers the purpose.
2. If not, propose the addition in this file (and an ADR if the choice is non-obvious).
3. Only then add it to the manifest.

## Drift check (CI)

Each declared constraint must be satisfied by the manifest. Mismatch -> CI fails.
