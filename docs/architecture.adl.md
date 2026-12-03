# Architecture Definition (ADL) — Project

Compact, enforceable architecture rules. Keep this file under ~150 lines; put domain-specific rules in `docs/<domain>/architecture.adl.md` (domains may only **tighten** these rules).

Not a formal grammar: a lightweight Markdown convention. Rule IDs are stable; never reuse one.

## 1. Technical Stack

See [`tech-stack.md`](tech-stack.md). Stack facts live there; this file only references them.

## 2. Enforcement tiers

| Tier | Meaning |
|------|---------|
| `static` | A tool can prove it from code (naming, dependencies, traits, final classes). |
| `behavioural` | Needs a real test that exercises behaviour. |
| `review` | No tool can check it; a human or AI reviewer does. |

## 3. Rules

<!-- Example rules below are illustrative. Replace with your own. -->

| ID | Scope | Rule | Tier | Enforced by |
|----|-------|------|------|-------------|
| ARCH-01 | `App\Actions` | Classes are `final` and end in `Action`. | static | arch test |
| ARCH-02 | `App\Http\Controllers` | Must not use the DB facade or query builder directly; call an Action. | static | arch test |
| ARCH-03 | `App\DTOs` | Readonly; no framework dependencies. | static | arch test |
| ARCH-04 | tenant-scoped models | Use the tenant-scoping trait. | static | arch test |
| ARCH-05 | request handling | Tenant is resolved from the authenticated credential, never from client input. | behavioural | feature test |
| DOM-01 | domain modules | A domain module depends only on modules listed in `docs/domains-and-dependency.md`. | static | dependency checker |
| DOM-02 | domain modules | Modules interact only through their public interface, not each other's internals. | static | dependency checker |
| DATA-01 | persisted entities | Every persisted entity appears in the `erDiagram` of its owning domain (`docs/<domain>/data.md`, or the notation chosen in `constraints.md`). | static | data model drift check (planned) |
| DATA-02 | schema changes | A change to the schema (migration, model, contract) updates the domain data model in the same change. | review | PR review |
| CHG-01 | existing features | A change to the behaviour of an existing feature adds an entry to `docs/<domain>/changelog.md` in the same change (format: `constraints.md`). | review | PR review |
| GEN-01 | new dependencies | Not listed as approved in `tech-stack.md` → needs an ADL/stack change first. | review | PR review |

## 4. Traceability

- Architecture tests carry the rule ID in their name/description, e.g. `ARCH-02`.
- CI fails if:
  - a rule with tier `static` or `behavioural` has no test referencing its ID, or
  - a test references an ID that does not exist here.
- Business rules (`BR-nn`) and edge cases (`EC-nn`) in a feature's `description.md` are traced to scenarios: each scenario in `examples.md` names what it exercises in a `Covers:` line. CI fails if:
  - a rule or edge case has no scenario citing it and is not marked `(open)` or `(no scenario: <reason>)`, or
  - a scenario has no `Covers:` line, or cites an ID that is defined neither in its feature's `description.md` nor here.
- CI also checks `tech-stack.md` against the dependency manifests (see that file).

## 5. Change process

- Adding, changing or removing a rule needs reviewer sign-off (see `constraints.md`).
- Link the decision record (ADR) in the PR if the *why* is non-obvious.
