---
description: Standards for shell scripts under scripts/ of this lab.
globs: scripts/**/*.sh
---

# Shell Script Rules

## Structure
- Shebang `#!/usr/bin/env bash` and `set -uo pipefail` minimum (`-e` where fail-fast is safe).
- Scripts resolve repo root via `git rev-parse --show-toplevel 2>/dev/null || pwd` when path-dependent.
- Executable bit set (`chmod +x`); every script is registered in `Makefile` or documented in its header.

## Behavior
- Audit/inventory scripts (`docker-audit.sh`, `check-agents.sh`, `smoke-test.sh`) remain strictly READ-ONLY over Docker resources — they report, never mutate.
- Docker interaction is limited to resources labeled `com.docker.compose.project=kali-docker-pentest-lab`.
- No hardcoded credentials, tokens, or absolute `/home/<user>` paths.
- Output discipline: clear PASS/FAIL or `[ok]/[FALLO]` markers, meaningful exit codes (0 ok, 1 validation failure, 2 precondition missing).

## Never
- Never add destructive operations (`prune`, `rm`, `down -v`) inside audit scripts.
- Never parse `docker` output with positional fields alone when `--format` exists.
