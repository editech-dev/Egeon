---
description: Documentation language and link conventions across the repository.
globs: *.md, docs/**/*.md, reports/**/*.md
---

# Documentation Rules

## Language split
- Spanish: human-facing docs — `README.md`, `docs/RUNBOOK.md`, `reports/`.
- English: AI-facing assets — `AGENTS.md`, `CLAUDE.md`, everything under `.agents/`.
- Never mix languages inside one file beyond short quoted terms.

## Links
- Relative markdown links only (`docs/RUNBOOK.md`). Absolute `file:///` links are forbidden (historically broke every harness).

## Reports (`reports/`)
- Naming: `YYYY-MM-DD-<topic>.md`. Dated reports are append-only artifacts — corrections go into a NEW dated file.
- Every intervention that changes infrastructure state leaves a paired report + baseline snapshot.

## Style
- Matrices/tables over prose for comparisons.
- Code fences always declare a language.
- Commands documented in Makefile-first form when a target exists (`make audit`, not the raw command).
