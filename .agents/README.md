# .agents

Tool-neutral home for agent skills. Each skill is a folder with a `SKILL.md`.

| Skill | Purpose |
|-------|---------|
| `skills/groundwork-plan/` | Plan a new domain, a new feature, a change to an existing feature or new TODOs. Interviews first, writes after confirmation. |

Codex and opencode read `.agents/skills/` directly. Claude Code reads `.claude/skills/`, so run:

```
python scripts/init_agents.py
```

It asks which tools you use and links the skills for Claude (`--copy` copies instead; `--dry-run` previews). It also creates `CLAUDE.md` with `@AGENTS.md` if missing. Existing files are never overwritten.
