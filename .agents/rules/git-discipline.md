---
description: Commit discipline for this lab - atomic conventional commits grouped by domain responsibility, staged explicitly, never pushed.
trigger: description
---

# Git Discipline Rules

## Commit anatomy
- Conventional format: `type(scope): lowercase summary` matching repo history (`feat(ops)`, `docs(integrations)`, `chore(config)`, `refactor(agents)`...).
- One domain per commit. Multi-domain work splits into ordered atomic commits (infrastructure → tooling → docs → agents → meta).
- Stage explicit paths only; blind `git add .` / `git add -A` forbidden.

## Hard limits
- NEVER push to remotes — local commits only unless the user explicitly orders it.
- `.env` never enters history; verify with `git check-ignore .env` before committing anything env-related.
- No empty commits, no content modifications smuggled into refactor commits.

## Delegation
For work involving 3+ commits, read `.agents/agents/git-manager.md` first and follow its workflow (it is the canonical prompt for this discipline).
