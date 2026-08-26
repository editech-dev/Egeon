---
description: Structural invariants when editing docker-compose.yml of this lab.
globs: docker-compose.yml
---

# Docker Compose Rules

## Service invariants (kali-custom)
- Workspace mounts stay minimal: `.:/workspace` plus `./my_kali_data:/root/data`. Redundant nested binds inside `/workspace` are forbidden (they shadowed content historically).
- `logging` json-file rotation (max-size 10m, max-file 3) and resource limits (`mem_limit`, `cpus`) are mandatory on every service.
- Healthchecks are mandatory; do not remove or weaken them.
- Documented exception: distroless target images (juice-shop) cannot host an internal probe — their liveness signal is the external HTTP check inside `scripts/purple-smoke.sh` (INFRA-01), which is the mandatory healthcheck equivalent.

## Two-file architecture (productive vs test environments)
- `docker-compose.yml` = productive lab environment (kali, openvas, mcp profiles). It MUST NOT contain vulnerable target services.
- `docker-compose.targets.yml` = test environment ONLY (juice-shop, dvwa, dvwa-db under profile `targets`). It declares `target-net` as `external` — targets require the productive environment to exist first and can never start standalone or by accident.
- The two files unite ONLY through the shared bridge network `target-net` (defined in main, consumed external in targets). Attacker-side services that need combat access (kali-custom, msfrpcd, mcp-nmap) join both networks; defensive services stay on `security-net` exclusively.
- Fusion happens only via `-f docker-compose.yml -f docker-compose.targets.yml` (hidden inside Makefile `targets-*` / `purple-*` recipes).
- Target images are digest-pinned like any other image; bump requires a new digest verification note in `reports/`.
- Target host ports bind to `127.0.0.1` exclusively.

## Service invariants (openvas)
- Runs ONLY under profile `scanner` — it must never start with the default `docker compose up -d`.
- `AUTO_UPDATE=NO` is a hard invariant (root cause of the historical ~63GB incident).
- Image stays pinned by digest (`immauss/openvas@sha256:...`); bumping requires a new digest verification note in `reports/`.
- Credentials exclusively via `${OPENVAS_USERNAME:-admin}` / `${OPENVAS_PASSWORD:-admin}` from `.env`.

## Never
- Never mount `/run/docker.sock` into any service.
- Never expose additional ports beyond `9392` without an explicit request.
- Never add services outside the `security-net` network definition.
