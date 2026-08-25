---
description: Structural invariants when editing docker-compose.yml of this lab.
globs: docker-compose.yml
---

# Docker Compose Rules

## Service invariants (kali-custom)
- Workspace mounts stay minimal: `.:/workspace` plus `./my_kali_data:/root/data`. Redundant nested binds inside `/workspace` are forbidden (they shadowed content historically).
- `logging` json-file rotation (max-size 10m, max-file 3) and resource limits (`mem_limit`, `cpus`) are mandatory on every service.
- Healthchecks are mandatory; do not remove or weaken them.

## Service invariants (openvas)
- Runs ONLY under profile `scanner` — it must never start with the default `docker compose up -d`.
- `AUTO_UPDATE=NO` is a hard invariant (root cause of the historical ~63GB incident).
- Image stays pinned by digest (`immauss/openvas@sha256:...`); bumping requires a new digest verification note in `reports/`.
- Credentials exclusively via `${OPENVAS_USERNAME:-admin}` / `${OPENVAS_PASSWORD:-admin}` from `.env`.

## Never
- Never mount `/run/docker.sock` into any service.
- Never expose additional ports beyond `9392` without an explicit request.
- Never add services outside the `security-net` network definition.
