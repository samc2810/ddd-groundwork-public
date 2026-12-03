---
name: groundwork-plan
description: Plan and scaffold a new domain, a new feature, a change to an existing feature, or new TODOs in a DDD Groundwork project. Use when a product owner or architect wants to add a domain, spec a feature, change a feature, or record new work. The user gives a short description first; the skill interviews them, shows a summary, and writes the docs only after confirmation.
---

# Groundwork planning

Create or extend the documentation of a DDD Groundwork project: a **new domain**, a **new feature**, a **change to an existing feature**, or **new TODOs**. The docs are the source of truth, so this skill writes docs only. It does not write application code, commit or push.

## Ground rules

- **Do not invent requirements.** If something is missing or ambiguous, ask. Record open decisions under "Edge Cases" instead of deciding silently.
- Never fabricate Jira keys. Ask for them, or leave the `PROJ-XXX` placeholder.
- Write nothing until the user has confirmed the summary (step 3).
- Do not edit `docs/architecture.adl.md` or `docs/tech-stack.md` unless the user explicitly asks; changes there need reviewer sign-off (`constraints.md`).
- Do not commit or push. Do not add dependencies (`GEN-01`).
- Keep files compact (about 150 lines or fewer). Use a colon in headings, not an em dash (e.g. `# Domain: Orders`).

## Step 0: intake

Ask the user for a **short description** of what they want, then decide the mode:

1. **New domain**: a new business area under `docs/<domain>/`.
2. **New feature**: a new feature inside an existing domain.
3. **Feature change**: a change to the behaviour of an existing feature (changed, deprecated, removed or fixed).
4. **New TODOs**: new work items for the project or a domain.

If the mode is unclear, ask. A request may combine modes (for example a new domain with its first feature); handle them in order.

## Step 1: read the context

Read before asking anything:

- `AGENTS.md`, `constraints.md`, `TODOS.md`, `README.md` (layout section)
- `docs/architecture.adl.md` (rule IDs, tiers) and `docs/tech-stack.md`
- The templates: `docs/_example-domain/` (`description.md`, `examples.md`, `data.md`, `todos.md`, `changelog.md`) and `docs/_example-domain/_example-feature/` (`description.md`, `examples.md`)
- Existing domains: list `docs/*/` and read the `description.md` of any domain the request touches or relates to

Use the section structure and wording of the templates. Where a real, filled-in domain exists, mirror how it instantiates them.

## Step 2: interview

Ask in small batches. Skip anything the short description already answers. Offer sensible options where there are some, but let the user answer freely.

**New domain**
- Scope: what is in, what is out?
- Key concepts (the ubiquitous language).
- Related domains, and whether this domain depends on them.
- Does the domain own persistent data? If yes, which entities?
- First features to list, and Jira keys if any.

**New feature**
- Parent domain (must exist; if not, switch to the domain mode first).
- User story: who, what, why.
- Acceptance criteria and business rules. Each business rule gets an ID (`BR-01`, `BR-02`, ...), unique within the feature, one checkable statement per ID.
- Edge cases and open decisions. Each edge case gets an ID (`EC-01`, ...). Mark an undecided one `(open)`.
- API endpoints, if the project exposes any.
- Testable scenarios: one Given/When/Then example per behaviour, each with a unique, test-friendly heading. Write only the scenarios the user gave or approved. You may suggest more (for example from a business rule), but list them as "proposed" in the summary and write them only if the user accepts. For each scenario, ask or confirm which rule and edge-case IDs it exercises; these go in its `Covers:` line.
- Which existing ADL rules apply? Show the rule table and ask. Do not pick rules yourself. Leave "Architecture Rules Touched" empty (or "None yet") if the user names none. Are new domain-level rules needed?

**Feature change**
- Which feature (must exist and be implemented; a feature still in `Draft` is simply edited, without a changelog entry)?
- What changes for a user of the feature, and why? Which category: `Changed`, `Deprecated`, `Removed` or `Fixed`?
- Which acceptance criteria, business rules, edge cases and scenarios are affected? Show them and ask; do not pick them yourself.
- Ticket key, if any. Author, only if it is not the git user.

**New TODOs**
- What needs doing, for which domain or feature, and in what order?

## Step 3: summary and confirmation

Show a compact summary and wait for a clear "yes":

- Files to **create** and files to **update** (with a one-line description of each change).
- The draft scenario headings.
- For a feature change: the changelog entry, word for word.
- Proposed ADL rules, if any (ID prefix, scope, rule, tier, enforcer). Proposals only.
- Open questions that will be recorded as edge cases.

## Step 4: write

Create from the templates, then update the parents. Mirror the template headings.

**New domain**
- `docs/<domain>/description.md`, `examples.md`, `todos.md`
- `docs/<domain>/data.md` only if the domain owns data: a Mermaid `erDiagram`, logical level only, plus short prose (see "Data model notation" in `constraints.md`). If the project chose another notation there, use that one. Mark boundary references to other domains' entities.
- Add the domain to `Related Domains` of the domains it relates to, if the user agreed.

**New feature**
- `docs/<domain>/<feature>/description.md` and `examples.md`
- Add a row to the Features table in `docs/<domain>/description.md` (status `Draft`), the Jira row if there is a key, and a checkbox line in `docs/<domain>/todos.md`.
- In "Architecture Rules Touched", list only rule IDs the user chose, and only IDs that exist in the ADL. If none were named, write "None yet".
- In `description.md`, write business rules and edge cases as `- **BR-01** text` and `- **EC-01** text`. In the feature's `examples.md`, put a `Covers: BR-01, EC-02` line under each scenario heading.
- If a rule or edge case has no scenario, do not invent one. List it in the summary and ask: add a scenario, mark it `(open)`, or mark it `(no scenario: <reason>)` with the user's reason.
- Scenarios in `examples.md` (feature or domain level) come only from the user or from proposals the user accepted. If a domain has none yet, keep the file with its intro and a line "No domain-level examples yet."

**Feature change**
- Edit the feature's `description.md` and `examples.md` so they describe the new behaviour. Keep scenario headings unique; a renamed heading means a renamed test, so say so in the report. Never reuse or renumber a `BR-` or `EC-` ID; update the `Covers:` lines of the scenarios the change affects.
- Add one entry to `docs/<domain>/changelog.md` (create the file from the template header if it is missing), following "Changelog" in `constraints.md`: under today's date (`## YYYY-MM-DD`, newest first) and the right category, starting with a link to the feature description and ending with `(author, ticket)`. Take the date from the system clock and the author from `git config user.name` unless the user named another; leave the ticket out if there is none.
- Removed feature: delete its folder, its row in the Features table and its line in `todos.md`; the entry names the feature as plain text.
- Do not log new features, refactorings or wording fixes.

**TODOs**
- Append `- [ ] \`T-NN\` text` to the `## Open` list of the project `TODOS.md`, using the next free number. Numbers are sequential, never reused, never renumbered, and done items stay listed.
- Domain-level progress lives as a checkbox per feature in `docs/<domain>/todos.md`; it has no `T-` IDs.

**AGENTS.md**
- Update the "Read before writing code" list only if it names specific domains or features (as a filled-in project does). Leave generic placeholders alone. Keep the file short.

**ADL proposals**
- Write approved rules to `docs/<domain>/architecture.adl.md`. Domain rules may only tighten project rules. Never reuse an ID.
- If rules for the project ADL are needed, describe them in your report and leave the file to the user.

## Step 5: check and report

- Links between the files resolve; no template placeholder is left unflagged.
- Feature scenario headings are unique.
- Every `BR-` and `EC-` ID in a feature description is cited by a scenario's `Covers:` line or carries an `(open)` or `(no scenario: <reason>)` mark; every scenario has a `Covers:` line; every cited ID exists.
- A feature change has exactly one new changelog entry, and its link resolves (`CHG-01`).
- Every ADL ID you reference exists.
- If the project has an architecture or traceability check (for example `tool/check_architecture.dart`), run it and report the result.
- `DOM-01` refers to `docs/domains-and-dependency.md`. If that file is missing, mention it; do not create it unasked.

Finish with a short report: files created, files updated, TODO IDs added, open questions, and a reminder that nothing is committed.
