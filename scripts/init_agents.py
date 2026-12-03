#!/usr/bin/env python3
"""Wire the shared skills in .agents/skills/ into the AI tools you use.

Skills live once, in .agents/skills/. Codex and opencode read that folder
natively. Claude Code reads .claude/skills/, so for Claude this script links
(or copies) each skill there and creates CLAUDE.md (@AGENTS.md) if missing.

Standard library only. Safe to run repeatedly: existing files are never
overwritten.

Usage:
    python scripts/init_agents.py                      # interactive
    python scripts/init_agents.py --agents claude,codex,opencode
    python scripts/init_agents.py --agents claude --copy --dry-run
"""

from __future__ import annotations

import argparse
import os
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / ".agents" / "skills"
TOOLS = ("claude", "codex", "opencode")

NOTES = {
    "codex": "Codex reads .agents/skills/ natively. Nothing to create.",
    "opencode": "opencode reads .agents/skills/ natively. Nothing to create.",
}


def ask_tools() -> list[str]:
    print("Which tools should use the skills in .agents/skills/?")
    for i, tool in enumerate(TOOLS, 1):
        print(f"  {i}. {tool}")
    answer = input("Numbers or names, comma separated (Enter = all): ").strip()
    if not answer:
        return list(TOOLS)
    chosen: list[str] = []
    for part in (p.strip().lower() for p in answer.split(",") if p.strip()):
        if part.isdigit() and 1 <= int(part) <= len(TOOLS):
            chosen.append(TOOLS[int(part) - 1])
        elif part in TOOLS:
            chosen.append(part)
        else:
            sys.exit(f"Unknown tool: {part}")
    return chosen


def parse_tools(value: str) -> list[str]:
    tools = [t.strip().lower() for t in value.split(",") if t.strip()]
    unknown = [t for t in tools if t not in TOOLS]
    if unknown:
        sys.exit(f"Unknown tool(s): {', '.join(unknown)} (choose from {', '.join(TOOLS)})")
    return tools


def skill_names() -> list[str]:
    if not SKILLS_DIR.is_dir():
        sys.exit(f"No skills found: {SKILLS_DIR} does not exist.")
    return sorted(p.name for p in SKILLS_DIR.iterdir() if (p / "SKILL.md").is_file())


def setup_claude(skills: list[str], copy: bool, dry_run: bool) -> None:
    target_dir = ROOT / ".claude" / "skills"
    for name in skills:
        source = SKILLS_DIR / name
        target = target_dir / name
        if target.exists() or target.is_symlink():
            print(f"  skip   {target.relative_to(ROOT)} (exists)")
            continue
        if dry_run:
            how = "copy" if copy else "link"
            print(f"  would {how} {target.relative_to(ROOT)}")
            continue
        target_dir.mkdir(parents=True, exist_ok=True)
        if not copy:
            try:
                relative = os.path.relpath(source, target_dir)
                target.symlink_to(relative, target_is_directory=True)
                print(f"  link   {target.relative_to(ROOT)} -> {relative}")
                continue
            except OSError as error:
                print(f"  symlink failed ({error}); copying instead")
        shutil.copytree(source, target)
        print(f"  copy   {target.relative_to(ROOT)}")

    claude_md = ROOT / "CLAUDE.md"
    if claude_md.exists():
        print("  skip   CLAUDE.md (exists)")
    elif not (ROOT / "AGENTS.md").exists():
        print("  skip   CLAUDE.md (no AGENTS.md to import)")
    elif dry_run:
        print("  would create CLAUDE.md")
    else:
        claude_md.write_text("@AGENTS.md\n", encoding="utf-8")
        print("  create CLAUDE.md (imports AGENTS.md)")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--agents", help=f"comma separated: {', '.join(TOOLS)}")
    parser.add_argument("--copy", action="store_true",
                        help="copy skills for Claude instead of symlinking")
    parser.add_argument("--dry-run", action="store_true",
                        help="show what would happen without changing anything")
    args = parser.parse_args()

    tools = parse_tools(args.agents) if args.agents else ask_tools()
    skills = skill_names()
    if not skills:
        sys.exit("No skills with a SKILL.md found in .agents/skills/.")

    print(f"Skills: {', '.join(skills)}")
    for tool in tools:
        print(f"[{tool}]")
        if tool == "claude":
            setup_claude(skills, args.copy, args.dry_run)
        else:
            print(f"  {NOTES[tool]}")
    if args.dry_run:
        print("Dry run: nothing was changed.")


if __name__ == "__main__":
    main()
