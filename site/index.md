---
title: DDD Groundwork
description: Docs-first software engineering with AI agents. Specs by business domain, examples that become tests, and architecture rules with IDs.
---

# Docs-first software engineering with AI agents

**When agents write most of the code, the documents they work from become the part of the system that humans most need to own.**

DDD Groundwork is a small, plain-Markdown structure for doing that: specifications organised by business domain, examples that become tests, and architecture rules that can fail. It is a draft. This page explains the idea; [Evidence](evidence.md) shows what has been tried and what has not.

[Repository](https://github.com/samc2810/ddd-groundwork-public) · [Evidence](evidence.md) · [Demos](https://github.com/samc2810/ddd-groundwork-public/tree/main/demo)

## The problem: an agent only knows what is written down

AI agents produce plausible code. What they lack is reliable shared context. An agent that starts a session does not know why the last decision was made, which library the team rejected last month, or what "cancelled" means for an order in this business. Whatever is not written down, it guesses.

The guesses tend to take four forms:

- **Invented requirements.** A gap is filled with something reasonable that nobody asked for.
- **Architectural drift.** Each change is locally sensible; together they erode the design.
- **Inconsistent conventions.** One problem gets solved three ways in three places.
- **Ephemeral prompts.** The instruction behind the code lived in a chat that is gone.

Research on code generation and software architecture supports the first two. The last two are our own observations and are not measured.

Our working hypothesis is that they share a cause. The specification lives in a tracker, split across tickets that each describe one change. After a ticket closes, no document says what the system does *now*.

## Docs-first, in six principles

1. **Domain first.** Documents are organised by business domain, not by ticket or change.
2. **Examples before code.** Behaviour is written as Given/When/Then examples, which are reused as acceptance tests.
3. **Rules that can fail.** Every architecture rule has an ID and says how it is enforced.
4. **Documentation is the source of truth.** When docs and code disagree, a human decides which is wrong. Nobody silently "fixes" the other.
5. **Humans own the "what"; agents own the "how".**
6. **Small and portable.** Plain Markdown, no CLI, no runtime. One fact lives in one place.

The "domain" in the name comes from domain-driven design: organise software around the business, use one shared language, and draw clear boundaries. A team can carry that model in its heads and correct each other in conversation. An agent has only the text in front of it.

This assumes agents write most of the code and humans mainly define, review and approve. A team that writes most code by hand may find the structure heavier than it needs. It also assumes one app or service per repository.

## What you write

```
project/
├── AGENTS.md                  entry point for agents
├── constraints.md             process rules: git, review, testing, deployment
└── docs/
    ├── architecture.adl.md    architecture rules with IDs
    ├── tech-stack.md          approved and forbidden technology
    └── <domain>/
        ├── description.md     scope, concepts, features
        ├── examples.md        domain-level scenarios
        └── <feature>/
            ├── description.md user story, business rules, edge cases
            └── examples.md    testable scenarios
```

Three layers carry the content:

| Layer | Answers |
|-------|---------|
| **Domain specs** | *What* are we building, and how does it behave? |
| **Architecture definition (ADL)** | *Which rules* must the code obey, and who or what checks them? |
| **Tech stack** | *Which tools* are intended, approved or forbidden? |

`AGENTS.md` stays short on purpose: a reading order, a few working rules such as "do not invent requirements; if a spec is missing or ambiguous, ask", and pointers to the sources of truth.

The tech stack file is policy, not an inventory. Your dependency manifest still records exact versions. The stack file says what is allowed, and why some things are not. That matters with agents: models sometimes recommend packages that do not exist, and a declared list gives a reviewer something to compare against.

A domain can also keep a logical data model (`data.md`, as a Mermaid diagram) and a short changelog of changes to existing features. Both are specified but barely exercised.

## The loop

```mermaid
flowchart TD
    S["1. Human writes or updates spec and examples"]
    R["2. Human updates rules and stack, if needed"]
    A["3. Agent reads the documents"]
    T["4. Agent writes one test per scenario, then the code"]
    C["5. Architecture, traceability and feature tests run"]
    P["6. One pull request: spec, rules, tests, code"]
    V{"7. Human review"}

    S --> R --> A --> T --> C --> P --> V
    V -->|approved| S
    V -->|a doc is wrong| S
    V -->|the code is wrong| T
```

The step that keeps documents alive is the sixth: they change in the same pull request as the code. A test with no scenario behind it fails the traceability check, so behaviour cannot quietly arrive through the tests alone.

## Guardrails: from sentence to check

A document that nothing checks will rot. Groundwork keeps the check cheap: IDs and names.

```mermaid
flowchart LR
    BR["Business rule or edge case<br/>BR-01, EC-02"] -->|cited by| SC["Scenario<br/>Covers: BR-01"]
    SC -->|names| FT["Feature test"]
    AR["Architecture rule<br/>ARCH-01"] -->|referenced by| CH["Static check, test<br/>or reviewer"]
```

A scenario looks like this, taken from the clock demo:

```markdown
## A time between the marks

Covers: BR-01, BR-02, BR-03

**Given** the time is 10:10:30
**When** the app is shown
**Then** the hour hand is at 305.25°, the minute hand at 63° and the second hand at 180°
```

Each scenario heading is the name of exactly one feature test. Each architecture rule declares one of three enforcement tiers:

| Tier | Meaning | Example |
|------|---------|---------|
| `static` | A tool or script can prove it from the code. | Current time is obtained only through an injected function. |
| `behavioural` | It needs a test that exercises behaviour. | No timers are left running after the screen closes. |
| `review` | No tool can check it; a reviewer does. | The painter only draws. |

The tier column is the part we find most useful. A rule that cannot name its enforcer is a wish.

A traceability script then flags a `static` or `behavioural` rule that nothing checks, an unknown rule ID, a scenario without a test, and a business rule that no scenario cites. Both demos have such a script, with no dependencies. The template has none yet, because the script depends on your stack.

The check proves that a scenario *claims* a rule, not that it exercises all of it. "At most 50 characters" and "exactly 50 is valid" need separate IDs, or the boundary can go untested.

## Who does what

| Role | Writes | Approves |
|------|--------|----------|
| Product owner or architect | Specs, examples, rules, stack | Scope and rules |
| Engineer | Specs and examples for their features | Pull requests |
| AI agent | Tests and code; document changes only as proposals | Nothing |
| Reviewer | Comments that cite rule IDs | Merges; rule and stack changes explicitly |

Humans step in before implementation, whenever something is ambiguous, whenever docs and code disagree, and for every `review`-tier rule. This is the intended division of labour. It has not been tried with a team.

## What we saw, and what is unproven

Two small demos were built by an AI agent from the documents: a Flutter clock and a Symfony greeting API.

- The build surfaced **five inconsistencies** between documents and code.
- Of **32 hand-written faults** injected into the demos, tests or the architecture check caught **26**.
- Five of the six survivors broke behaviour the spec stated but **no example exercised**. That led to business rules and edge cases getting IDs that scenarios must cite.
- With the missing scenarios added, a re-run caught **31 of 32**.

Read those numbers with care. The same agent wrote the documents and the code, the features are tiny, there is no baseline, and the re-run is not independent evidence, because the scenarios were added knowing which faults had survived.

There is also evidence that cuts the other way. A 2026 preprint found that repository context files [did not generally improve task success](https://arxiv.org/abs/2602.11988) and raised inference cost by about 20% for machine-generated files. Agents did follow the instructions in them. We have not measured cost or task success, so we cannot claim Groundwork escapes that result. [Details and limits](evidence.md#limits).

## Where it fits

Spec-driven tools such as Spec Kit, Kiro, OpenSpec, BMAD and Agent OS give agents a structured specification to work from. Most organise around the **change**: a folder per feature request with requirements, plan and tasks.

We think that is the right unit for *doing* the work and the wrong unit for *knowing* the system. An agent starting a task needs to know what the Orders domain does today and what must stay true. This is a design hypothesis that we have not tested, and OpenSpec also keeps standing specs by domain.

Groundwork is not a workflow engine. It has no change proposal workflow, no task breakdown for implementation, no CLI and no formal requirements notation. It can sit underneath a tool that has them. See the [comparison table](evidence.md#how-it-compares).

## Get started

1. Copy `docs/`, `AGENTS.md`, `constraints.md` and `TODOS.md` from the [repository](https://github.com/samc2810/ddd-groundwork-public) into your project.
2. Replace `_example-domain` with one real domain.
3. Fill in the ADL and tech stack. Give every rule a tier and an enforcer.
4. Run `python3 scripts/init_agents.py` (copy `scripts/` and `.agents/` too) to enable the planning skill. It interviews you and writes docs only after you confirm.
5. Name tests after scenario headings, tag them with rule IDs, and add a traceability check to CI.

The planning skill has been run with Claude Code only, and not in all of its modes. The demos run their checks locally and have no CI workflow.

The fastest way to see it work: pick a [demo](https://github.com/samc2810/ddd-groundwork-public/tree/main/demo), read its documents in order, run the tests and the architecture check, then break something on purpose.

---

DDD Groundwork by Samir Arora. [Apache License 2.0](https://github.com/samc2810/ddd-groundwork-public/blob/main/LICENSE). Corrections are welcome.
