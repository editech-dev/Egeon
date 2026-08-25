---
description: Wiring contract for agent prompts, skills, and rules under .agents/.
globs: .agents/**/*.md
---

# Agent System Wiring Rules

## Canonical layout (single source of truth)
- Agents: flat `.agents/agents/<name>.md` — the folder-per-agent layout was removed; never reintroduce it.
- Skills: `.agents/skills/<name>/SKILL.md`.
- Rules: `.agents/rules/<topic>.md`.
- No symlinks, no generated copies into harness directories (`.claude/`, `.codex/`, etc.). Cross-harness consumption uses pointers only.

## Frontmatter contract
- Agent prompt: `name:` MUST equal the file stem; `description:` required.
- Skill: `name:` MUST equal the directory name and match `^[a-z0-9]+(-[a-z0-9]+)*$`; `description:` required (1–1024 chars).
- Rule: `description:` + single-line CSV `globs:` required.

## Links & references
- Relative links only (`../skills/<name>/SKILL.md`). Absolute `file:///` links are forbidden anywhere under `.agents/`.

## Change gate
After ANY edit under `.agents/`: run `make check-agents` and ensure 100% pass before finishing.
