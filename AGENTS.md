# AGENTS.md

Entry point for AI agents. Keep this file short; it points to the sources of truth.

## Read before writing code

1. `docs/architecture.adl.md` — rules you must obey (each has an ID).
2. `docs/tech-stack.md` — approved and forbidden technology.
3. `docs/<domain>/description.md` and `examples.md` — what to build.
4. `constraints.md` — process rules (git, review, deployment).

To add a domain, a feature or TODOs, use the `groundwork-plan` skill (`.agents/skills/groundwork-plan/SKILL.md`).

## Setup script

Skills live in `.agents/skills/`. Codex and opencode read them directly; Claude Code needs `.claude/skills/` and `CLAUDE.md`, which are generated and git-ignored. Create them with:

```
python3 scripts/init_agents.py                          # interactive: pick claude, codex, opencode
python3 scripts/init_agents.py --agents claude          # non-interactive
python3 scripts/init_agents.py --agents claude --copy   # copy instead of symlink
python3 scripts/init_agents.py --dry-run                # preview only
```

The script is idempotent and never overwrites existing files. If the skill is not available in Claude Code, run it with `--agents claude`.

## Working rules

- The docs are the source of truth. If code and docs disagree, stop and ask which is right.
- Do not invent requirements. If a spec is missing or ambiguous, ask.
- Do not add a dependency that is not approved in `docs/tech-stack.md`.
- When you change behaviour, update the spec, the examples, and the tests together.
- Every business rule (`BR-nn`) and edge case (`EC-nn`) in a feature description needs a scenario that cites it in its `Covers:` line. If one is missing, ask; do not invent it.
- When you change the behaviour of an existing feature, also add an entry to `docs/<domain>/changelog.md` (`CHG-01`; format in `constraints.md`).
- Reference ADL rule IDs (e.g. `ARCH-02`) in architecture tests and in PR descriptions when relevant.

## Project overview

<!-- 2–5 lines: what the product is, architecture style. -->

## Project layout

<!-- Where code, tests and docs live (a few lines). Stack details belong in docs/tech-stack.md, not here. -->
