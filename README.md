# DDD Groundwork

> **Status: draft / proposal.** The structure is work in progress and the evidence is small.
>
> **Read the overview:** [Docs-first software engineering with AI agents](https://samc2810.github.io/ddd-groundwork-public/) · [Evidence](https://samc2810.github.io/ddd-groundwork-public/evidence.html)

An **AI-first** documentation structure for domain-driven, examples-first software development, assuming **one project = one repository = one app or service**.

## Background: DDD and the Groundwork philosophy

**Domain-driven design (DDD)** organises software around the business domain instead of technical layers. Its core practices are a shared language between business and developers (the *ubiquitous language*), clear boundaries around each part of the business (*bounded contexts*), and a model that lives in the code and the documentation alike.

AI agents make this more important, not less. An agent has no memory of why a decision was made, so whatever is not written down is guessed.

DDD Groundwork is an **AI-first approach**: it assumes that AI agents write most of the code and that humans mainly define, review and approve. The documents are therefore written for agents as much as for people. They are compact, structured, checkable by machines, and the single place an agent looks before it acts. It applies the DDD mindset to that setup:

- **Domain first.** Docs are organised by business domain (`docs/<domain>/`), not by ticket or change. A domain's description stays valid after the change that introduced it is done.
- **Examples before code.** Behaviour is specified as Given/When/Then examples in plain Markdown. The same examples become the acceptance tests.
- **Rules that can fail.** Architecture rules have stable IDs and an enforcement tier (`static`, `behavioural`, `review`). Tests carry the IDs, so CI can find rules without tests and tests without rules.
- **Docs are the source of truth.** If code and docs disagree, a human decides which one is wrong. Neither humans nor agents silently "fix" the other.
- **Small and portable.** Plain Markdown, no CLI, no lock-in. The structure is the product.

Groundwork is not a workflow engine. It supplies the durable domain and guardrail layer that change-oriented spec tools can sit on top of.

## The idea

**Documentation is the source of truth** that humans and AI agents both work from. Three compact, checkable layers:

| Layer | File(s) | Answers |
|-------|---------|---------|
| Domain | `docs/<domain>/description.md`, `examples.md`, `data.md`, `changelog.md` | *What* are we building, what does it do, which data does it own, and what has changed? |
| Architecture | `docs/architecture.adl.md` | *Which rules* must the code obey, and how are they enforced? |
| Stack | `docs/tech-stack.md` | *Which tools* do we use, and which are approved or forbidden? |

Examples (Given/When/Then) become executable black-box tests. ADL rules carry stable IDs, and tests reference them, so CI can detect rules without tests and tests without rules.

### Rules traced to scenarios

A rule written in a feature description is only tested if a scenario exercises it. To make a missing scenario visible, the chain is checked link by link:

```
business rule / edge case  →  scenario  →  feature test
(description.md: BR-01)       (examples.md: Covers: BR-01)   (named after the scenario heading)
```

- Every business rule and edge case in a feature's `description.md` has an ID: `BR-nn` or `EC-nn`, unique within the feature.
- Every scenario in the feature's `examples.md` has a `Covers:` line under its heading that lists the IDs it exercises. ADL rule IDs are allowed there too.
- The traceability check fails if a rule or edge case has no scenario, if a scenario cites nothing, or if it cites an unknown ID.
- A rule that cannot have a scenario says so in place: `(open)` for an undecided question, `(no scenario: <reason>)` otherwise. Both are visible to a reviewer.

The check proves that a scenario claims to cover a rule, not that it covers it well. Keep one checkable statement per ID: a limit and its boundary value ("exactly 50 is valid") are two IDs, or the boundary can go untested behind a scenario for the limit.

### Data model as code

Each domain describes the data it owns in `docs/<domain>/data.md` as a **Mermaid `erDiagram`**, plus a short prose section on what the fields mean and which invariants hold. Mermaid is plain text, renders on GitHub and is easy for agents to read.

- **Logical level only.** The diagram shows entities, relationships, cardinality and key fields in business terms. It does not list every column type, index or constraint. Those live in the physical schema (migrations, ORM models, API contracts), which stays the source of truth for them.
- **Domain level.** Every domain owns its entities. A relationship to another domain's entity is a boundary reference, and an ADL rule says how it may be accessed.
- **Checkable.** ADL rules can require that every persisted entity appears in its domain's diagram and that schema changes update the diagram in the same change.
- **The notation is replaceable.** Mermaid is the default, not a requirement. A project may use DBML, PlantUML, D2 or another notation, as long as the choice and its rules are recorded in `constraints.md`, so humans and agents know which notation to read and write.

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_LINE : contains
    CUSTOMER {
        string id PK
        string email UK
    }
    ORDER {
        string id PK
        string customer_id FK
        string status "placed, cancelled, shipped"
    }
```

### Domain changelog

The domain docs describe the system as it is now. Each domain also keeps a compact `docs/<domain>/changelog.md` that records **changes to existing features**, in the style of a product changelog ([Keep a Changelog](https://keepachangelog.com/)): dated sections, newest first, with the categories `Changed`, `Deprecated`, `Removed` and `Fixed`.

```markdown
## 2026-01-20

### Changed
- [Order cancellation](_example-feature/description.md): a `confirmed` order can no longer be cancelled; only `pending` orders can. (Jane Doe, PROJ-XXX)
```

- An entry links to the feature description, which holds the detail, and ends with author and ticket. The author is the git user name unless stated otherwise.
- New features are not logged; the Features table shows them. Refactorings and wording fixes are not logged either.
- ADL rule `CHG-01` (tier `review`) requires the entry in the same change. The format is defined in `constraints.md`.
- The ADL and the tech stack have no changelog: they state what holds now.

## How it compares

Groundwork overlaps with spec-driven tools. It keeps only a standing spec, organised by business domain, where most of them organise around the feature or the change.

| | DDD Groundwork | Spec Kit | BMAD | OpenSpec | Kiro | Agent OS |
|---|---|---|---|---|---|---|
| Organising unit | Domain → feature | Feature (one numbered directory per feature) | Initiative → epics → stories | Domain (standing specs), plus a folder per change | Feature (one spec folder per feature) | Standards by technical area; one dated folder per spec |
| Rules / context | ADL + tech stack + constraints | Constitution | `AGENTS.md` block, architecture decisions with stable IDs, agent personas | `config.yaml` (context and rules, not enforced) | Steering files (also reads `AGENTS.md`) | Standards files with an index, injected on demand |
| Acceptance format | Given/When/Then examples | User stories with Given/When/Then scenarios | Not stated in the docs read | Requirements (SHALL) with Given/When/Then scenarios | EARS requirements | None prescribed |
| Plan / tasks stage | Partial (a planning skill creates domains, features and TODOs; no task decomposition for implementation) | Yes (plan, tasks) | Yes (epics and stories) | Yes (proposal, design and tasks per change) | Yes (design, tasks) | Plan only (tasks are left to the host agent since v3) |
| Change / delta workflow | No (a per-domain changelog records shipped changes only) | No delta format (new feature directory, or revise the spec) | Replan (updates requirements; no proposal file) | Yes (ADDED / MODIFIED / REMOVED, merged on archive) | No delta format (edit the spec, re-sync tasks) | None found |
| Scenario or requirement traced to tests | Yes (one test per scenario, checked both ways) | None found (`analyze` compares spec, plan and tasks, not tests) | Yes, in the optional Test Architect module (its trace workflow reports coverage gaps) | None in core (a community schema maps scenarios to tests) | Partial (optional property-based tests linked to requirements; no gap check found) | None found |
| Architecture rule traced to its check | Yes (rule IDs, checked both ways) | None found | None found (decisions have IDs, with no link to tests) | None found | None found | None found |
| Module boundary rules checked by a tool | Yes (`static` ADL rules, by script) | None found (checklist gates in the plan template) | None found | None found | None found (hooks can run a linter) | None found |

The table was checked against each tool's official documentation on 2026-11-11; the pages read are listed in [`site/evidence.md`](site/evidence.md#sources-for-the-comparison). "None found" means the pages read do not describe such a feature, not that it was ruled out. Tessl is not in the table: its spec-driven framework was paused in November 2025. Corrections are welcome.

### Where Groundwork stands out

- **Domain-first layout.** Docs are organised by business domain and stay valid after a change ships. OpenSpec also keeps standing specs by domain and reaches them through per-change deltas; the other tools organise around the feature, the initiative or the change.
- **Examples feed tests.** Each Given/When/Then scenario maps to exactly one feature test, and a script checks the mapping in both directions. Spec Kit and OpenSpec share the format but not the checked link.
- **Architecture rules traced to checks.** ADL rules have stable IDs, and CI can flag rules without tests and tests without rules. We found this in no other tool. BMAD and Kiro trace requirements to tests, not architecture rules.
- **Explicit enforcement tiers.** Each architecture rule says how it is enforced (`static`, `behavioural` or `review`), so vague rules show up instead of hiding.
- **Explicit human roles.** The docs say who decides what, and a doc/code disagreement goes to a human.
- **Tool-agnostic and small.** Plain Markdown with no CLI or runtime. It can sit under any of the tools above.

### Where it does not (yet)

No change/delta workflow (the domain changelog records changes after the fact; it does not stage proposals), no task decomposition for implementation (the planning skill covers specs and TODOs only), no CLI, no formal notation.

## Layout

```
ddd-groundwork/
├── README.md
├── AGENTS.md                  # agent entry point (template)
├── constraints.md             # process rules: git, review, deployment (not architecture)
├── TODOS.md                   # project-level tracker
├── .agents/
│   └── skills/
│       └── groundwork-plan/   # planning skill (SKILL.md), read by Codex and opencode
├── scripts/
│   └── init_agents.py         # wires the skills into Claude / Codex / opencode
├── docs/
│   ├── architecture.adl.md    # project-wide ADL (compact rules + enforcement)
│   ├── tech-stack.md          # approved / forbidden tech
│   └── _example-domain/       # copy this per business domain
│       ├── description.md
│       ├── examples.md
│       ├── data.md            # logical data model (Mermaid erDiagram)
│       ├── changelog.md       # changes to existing features
│       ├── todos.md
│       └── _example-feature/
│           ├── description.md
│           └── examples.md
├── demo/                      # two demos built from the documents (Flutter, Symfony)
└── site/                      # GitHub Pages site (Markdown)
```

Domain-level ADLs go in `docs/<domain>/architecture.adl.md`. They may only tighten project-level rules.

## Planning skill

`groundwork-plan` helps a product owner or architect add a **new domain**, a **new feature**, a **change to an existing feature** or **new TODOs**. You give a short description; it interviews you, shows a summary, and writes the docs only after you confirm. It creates files from the templates, updates the parent tables and `todos.md`, adds `T-NN` items to `TODOS.md`, writes the changelog entry for a feature change, and proposes ADL rules and a `data.md` where they apply. It never invents requirements, fabricates Jira keys, commits or pushes. This is spec planning, not task decomposition.

The skill lives once in `.agents/skills/`, which Codex and opencode read natively. Claude Code reads `.claude/skills/`, so run the setup script and choose your tools:

```
python scripts/init_agents.py                       # interactive
python scripts/init_agents.py --agents claude --dry-run
```

It links the skill for Claude (or copies it with `--copy`) and creates `CLAUDE.md` with `@AGENTS.md` if missing. It never overwrites existing files.

## How to use (draft)

1. Copy `docs/` and the root files into your project.
2. Replace `_example-domain` with one real domain; keep the file pairs and add a `data.md` if the domain owns data.
3. Fill in `architecture.adl.md` and `tech-stack.md` for your stack.
4. Point your agent entry point (`AGENTS.md`; Claude Code expects `CLAUDE.md`, which can import or symlink it) at them. `python scripts/init_agents.py` sets this up and enables the planning skill for the tools you choose.
5. Give business rules and edge cases IDs and cite them in each scenario's `Covers:` line.
6. Tag architecture tests with ADL rule IDs; add the traceability check to CI.

## Open items

- [ ] Traceability check script for the template (the demos each have one; the template has none, since it is stack-specific)
- [x] Verify the comparison table against official sources (2026-11-11)
- [ ] Verify tool mappings against official sources
- [ ] Repository name / package name conflict check

## License

[Apache License 2.0](LICENSE). Copyright 2026 Samir Arora; see [NOTICE](NOTICE).
