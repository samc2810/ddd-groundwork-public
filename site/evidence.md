---
title: Evidence
description: Fault-injection results, tool comparison, limits and sources for DDD Groundwork.
---

# Evidence

[Back to the overview](index.md)

This is an experience report, not a controlled study. Read [the limits](#limits) together with the numbers.

## The two demos

Both were built by an AI agent (Claude Code) from documents written first.

| Demo | Features | Scenarios and feature tests | Architecture rules |
|------|---------:|----------------------------:|--------------------|
| [Flutter analogue clock](https://github.com/samc2810/ddd-groundwork-public/tree/main/demo/demo-flutter) | 1 | 9 at first, now 10 | 6: 2 static, 1 behavioural, 3 review |
| [Symfony greeting API](https://github.com/samc2810/ddd-groundwork-public/tree/main/demo/demo-symfony) | 2 | 11 at first, now 15 | 12: 6 static, 6 review |

Neither demo has unit tests, persists data or has a CI workflow.

### Inconsistencies the structure surfaced

Five were found and fixed during the first build:

- A test had no scenario behind it. The traceability rule flagged it, and the scenario was added to `examples.md`.
- The docs named one test package while the code used another.
- The docs implied a CI drift check that did not exist.
- Narrative domain examples and testable feature examples were not distinguished.
- An open question about an accessibility API was settled by checking the installed SDK instead of assuming.

## Fault injection

Fault injection is a hand-made form of mutation testing: make a small change that breaks something and see whether the checks notice. It was run on 2026-11-11 with Flutter 3.38.5 and PHP 8.4.27.

**Method.** Each fault is a hand-written change in one place, applied to a demo that passes all checks. Both the feature tests and the architecture script are run, then the file is restored. A fault is caught if at least one check fails. F1 to F6 repeat an earlier run of six faults, all of which were caught.

This is not a mutation-testing score. The faults were chosen by the same party that built the checks.

### First run

| Demo | Faults | Caught | By tests only | By architecture script only | By both | Survived |
|------|-------:|-------:|--------------:|----------------------------:|--------:|---------:|
| Flutter clock | 16 | 14 | 9 | 4 | 1 | 2 |
| Symfony greeting API | 16 | 12 | 5 | 5 | 2 | 4 |
| Total | 32 | 26 | 14 | 9 | 3 | 6 |

### Flutter clock

| ID | Fault | Result | Message |
|----|-------|--------|---------|
| F1 | Wrong hour-hand formula (minutes ignored) | Caught by tests | `A time between the marks`: expected 305.25, actual 300.25 |
| F2 | Missing refresh on resume | Caught by tests | `Resuming after a pause`: expected 30, actual 0.0 |
| F3 | Leaked timer (no cancel on dispose) | Caught by tests | `A Timer is still pending even after the widget tree was disposed.` (8 of 9 tests, including `No leaked timers [ARCH-04]`) |
| F4 | `DateTime.now()` outside `main.dart` | Caught by both | `ARCH-01: lib/ui/analog_clock.dart:28 uses DateTime.now outside lib/main.dart`; tests fail on wrong angles |
| F5 | Flutter import in `lib/domain` | Caught by script | `ARCH-02: lib/domain/hand_angles.dart:1 imports package:flutter in lib/domain` |
| F6 | Scenario without a test | Caught by script | `scenario: "An extra scenario" has no feature test` |
| F7 | Hour not reduced to the 12-hour dial | Caught by tests | `Noon and midnight look the same`: expected 0.0, actual 360.0; `Afternoon uses the 12-hour dial`: expected 90, actual 450.0 |
| F8 | Second hand uses 5° per second | Caught by tests | `The second hand ticks`: expected 6, actual 5.0 |
| F9 | Minute hand ignores seconds | Caught by tests | `A time between the marks`: expected 63.0, actual 60.0 |
| F10 | Hour hand ignores seconds | Caught by tests | `A time between the marks`: expected 305.25, actual 305.0 |
| F11 | Tick not aligned to the start of the next second | **Survived** | none |
| F12 | Clock stops after the first tick (timer not rescheduled) | **Survived** | none |
| F13 | Screen-reader time not zero-padded | Caught by tests | `The time is announced to screen readers`: expected exactly one matching candidate, found 0 |
| F14 | Lifecycle observer not removed on dispose | Caught by tests | `Resuming after a pause`: `setState() called after dispose()` |
| F15 | Test cites a rule ID the ADL does not define | Caught by script | `ARCH-99: referenced in tests but not defined in the ADL`; `ARCH-04: behavioural rule has no feature test referencing its id` |
| F16 | Behavioural rule loses its test tag | Caught by script | `ARCH-04: behavioural rule has no feature test referencing its id` |

### Symfony greeting API

| ID | Fault | Result | Message |
|----|-------|--------|---------|
| S1 | Noon counts as morning (`< 12` becomes `<= 12`) | **Survived** | none |
| S2 | Morning starts at 06:00 | **Survived** | none |
| S3 | Afternoon runs to 18:59 | **Survived** | none |
| S4 | Wrong German afternoon phrase | Caught by tests | `GreetLanguageTest::testGermanAfternoon`: arrays not identical |
| S5 | Default language is German | Caught by tests | 4 tests, including `GreetLanguageTest::testDefaultsToEnglish`: arrays not identical |
| S6 | Language code lookup is case-sensitive | Caught by tests | `GreetLanguageTest::testCaseInsensitive`: 400 is not identical to 200 |
| S7 | Name limit off by one (exactly 50 rejected) | **Survived** | none |
| S8 | Blank name accepted | Caught by tests | `GreetByTimeTest::testMissingName`: 200 is not identical to 400 |
| S9 | Error status 422 instead of 400 | Caught by tests | 3 tests: 422 is not identical to 400 |
| S10 | Controller imports the domain | Caught by script | `[ARCH-01] src/Controller/GreetingController.php: controllers must not import App\Greeting\Domain\*` |
| S11 | Controller is not final | Caught by script | `[ARCH-01] src/Controller/GreetingController.php: controllers must be final and end in Controller` |
| S12 | Symfony import in the domain | Caught by script | `[ARCH-02] src/Greeting/Domain/PartOfDay.php: domain must not import Symfony\*` |
| S13 | Namespace does not match the path | Caught by both | `[STD-02] src/Greeting/Domain/PartOfDay.php: namespace must be App\Greeting\Domain`; tests: class not found |
| S14 | System clock read with `date()` | Caught by both | `[STD-03] ... forbidden time access date(; inject Psr\Clock\ClockInterface`; 4 tests failed at 14:00 local time |
| S15 | Container imported in `src` | Caught by script | `[SOLID-05] ... no ContainerInterface or service locator; use constructor injection` |
| S16 | Scenario without a test | Caught by script | `[TRACE] tests/Feature: scenario "An extra scenario" needs exactly one test, found 0` |

The result for S14 depends on the time of day: tests that expect the afternoon greeting passed because the run happened in the afternoon. The script result does not depend on it.

### The six survivors

| ID | What the spec says | Why nothing caught it |
|----|--------------------|-----------------------|
| S1, S2, S3 | `greet-by-time/description.md` gives the boundaries and states that exactly 05:00, 12:00 and 18:00 belong to the later part of day. | The scenarios use 09:00, 14:30 and 20:00. No scenario sits on a boundary. |
| S7 | "Exactly 50 is valid, 51 is not." | The only length scenario uses a name that is too long. No scenario uses exactly 50. |
| F12 | "The clock updates once per second." | `The second hand ticks` and `Rollover at the end of a minute` each advance one second. No scenario advances two. |
| F11 | Nothing. The spec does not say when within a second the display changes. | Not specified, so not testable from the spec. |

Five of the six break behaviour that the feature description states and no example exercises. The traceability check linked scenarios to tests and rules to checks, but not business rules or edge cases to scenarios.

### Second run

Business rules and edge cases were then given IDs (`BR-nn`, `EC-nn`) that scenarios must cite in a `Covers:` line, the scripts were extended to check this, five scenarios and tests were added, and the same 32 faults were run again.

| Demo | Scenarios | Faults | Caught | Survived |
|------|----------:|-------:|-------:|---------:|
| Flutter clock | 10 (was 9) | 16 | 15 | 1 (F11) |
| Symfony greeting API | 15 (was 11) | 16 | 16 | 0 |
| Total | | 32 | 31 | 1 |

| ID | Now caught by | Message |
|----|---------------|---------|
| S1, S2, S3 | `Part-of-day boundaries belong to the later part` | `GreetByTimeTest::testBoundaries`: arrays not identical |
| S7 | `A name of exactly 50 characters is accepted` | `GreetByTimeTest::testNameOfMaximumLength`: 400 is not identical to 200 |
| F12 | `The clock keeps ticking` | expected 18, actual 6.0 |
| F11 | **Survived** | none; the spec does not say when within a second the display changes |

How each missing scenario came to light:

| Scenario added | Found by |
|----------------|----------|
| Part-of-day boundaries belong to the later part | The new check: `EC-03` had no scenario |
| Regional language variant is rejected | The new check: `EC-02` had no scenario |
| Name error is reported before the language error | The new check: `EC-03` had no scenario |
| A name of exactly 50 characters is accepted | Fault S7 only. The check passed until the boundary value was split out of `BR-04` into `EC-04` |
| The clock keeps ticking | Fault F12 only. "Updates once per second" was an acceptance criterion, not a business rule, until it became `BR-06` |

The second run is not independent: the scenarios were added by the party that knew which faults had survived. It shows the gap is closed for these faults, not that the check finds such gaps in general. The new check would have reported three of the five missing scenarios before any fault was injected.

## Limits

- **Same author for docs and code.** One agent wrote both, so "the documents were sufficient" is not established.
- **Scale.** Three tiny features in two stacks, with no timing or defect-rate baseline and no comparison against working without the structure.
- **Fault injection tests the guardrails,** not the effect on productivity or quality. The faults are few and hand-picked.
- **Cost and task success are unmeasured.**
- **One practitioner** played every human role, so the division of roles is untested.
- **Traceability is by convention.** The scripts use regular expressions, not a parser of the code, and can be fooled, for example by a comment containing `DateTime.now()`.
- **Partial tracing.** A scenario may cite a rule and exercise only part of it. Acceptance criteria and testability requirements have no IDs.
- **Missing checks.** The check that compares the tech stack with the dependency manifest is planned, not built. So is the data model drift check.
- **Not exercised:** domain-level ADLs, the data layer, the domain changelog, parts of the planning skill, and the skill in tools other than Claude Code.
- **Descriptions can still go stale.** The checks catch scenario and rule drift, not an out-of-date paragraph.

### Evidence about context files

A study of 2,303 context files from 1,925 repositories ([Chatlatanagulchai et al., 2025](https://arxiv.org/abs/2511.12884)) finds the practice widespread, mostly describing test procedures, implementation details and architecture.

Whether such files help is a separate question. [Gloaguen et al. (2026)](https://arxiv.org/abs/2602.11988) ran four agent and model combinations on 300 SWE-bench Lite tasks and 138 tasks from repositories with developer-written context files. Context files did not generally improve task success. LLM-generated files changed the average resolution rate by -0.5% and -2% on the two benchmarks, developer-written files by +2.4%; none of the differences was statistically significant. LLM-generated files raised inference cost by 20% and 23%. Agents did follow the instructions, and repository overviews were not effective.

For Groundwork this cuts both ways. Rules and stack policy are instructions the code does not state, which agents were found to follow. But reading several documents before each task costs more than reading one file, and we show no gain in task success to offset it. The study measures whether an issue gets resolved; it does not measure conformance to project rules, and neither do our demos.

## How it compares

Checked against each tool's official documentation on 2026-11-11. "None found" means the pages read do not describe such a feature, not that it was ruled out. No cell was checked by a second person, and these tools change quickly.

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

Tessl is not listed: its spec-driven framework was paused in November 2025.

### Sources for the comparison

Pages read on 2026-11-11. Sources are given per tool, not per cell. The pages were read by an automated reader and the answers recorded with short quotes.

- **Spec Kit** (no version shown): `github.com/github/spec-kit` (README, `spec-driven.md`, `templates/spec-template.md`); `github.github.io/spec-kit` (`reference/agentic-sdd.html`, `how-to/evolving-specs.html`).
- **BMAD** (v6.12): `github.com/bmad-code-org/BMAD-METHOD` (README); `docs.bmad-method.org` (planning path, requirements, UX and architecture, stories, project context, build a change, skills and agents); the Test Architect module's trace workflow page.
- **OpenSpec** (v1.17.0): `github.com/Fission-AI/OpenSpec` (README; `docs/concepts.md`, `customization.md`, `writing-specs.md`, `cli.md`, `opsx.md`); `openspec.dev`. The GitHub docs are marked as legacy; the current docs at `openspec.dev/docs` were not read.
- **Kiro** (pages dated August to October 2026): `kiro.dev/docs/specs` (overview, feature specs, bugfix specs, correctness, best practices); `kiro.dev/docs/steering`; `kiro.dev/docs/hooks`.
- **Agent OS** (v3.0, 2026-01-20): `buildermethods.com/agent-os` (overview, migration, workflow, file structure, shape spec, standards, discover and inject standards, installation); `github.com/buildermethods/agent-os` (README, CHANGELOG).
- **Tessl** (not in the table): `docs.tessl.io` (overview, CLI changelog entries 0.27.0 and 0.50.3, tile-to-plugin migration, verifiers); `tessl.io/registry`.

## References

Preprints are not peer reviewed and, except for Gloaguen et al., were read at abstract level only. Not every claim attributed to a source has been checked against its full text.

- Chatlatanagulchai, W. et al. (2025). *Agent READMEs: an empirical study of context files for agentic coding*. [arXiv:2511.12884](https://arxiv.org/abs/2511.12884).
- Evans, E. (2003). *Domain-Driven Design: Tackling Complexity in the Heart of Software*. Addison-Wesley.
- Gloaguen, T. et al. (2026). *Evaluating AGENTS.md: are repository-level context files helpful for coding agents?* [arXiv:2602.11988](https://arxiv.org/abs/2602.11988).
- Li, R. et al. (2022). Understanding software architecture erosion: a systematic mapping study. *Journal of Software: Evolution and Process*, 34(3). [doi:10.1002/smr.2423](https://doi.org/10.1002/smr.2423)
- Liu, F. et al. (2024). *Exploring and evaluating hallucinations in LLM-powered code generation*. [arXiv:2404.00971](https://arxiv.org/abs/2404.00971).
- Spracklen, J. et al. (2025). We have a package for you! A comprehensive analysis of package hallucinations by code generating LLMs. In *34th USENIX Security Symposium*.
