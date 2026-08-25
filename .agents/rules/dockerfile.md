---
description: Mandatory invariants when editing the lab's Dockerfile.
globs: Dockerfile
---

# Dockerfile Rules

## Invariants
- External binaries enter ONLY via official multi-stage `COPY --from` (hadolint, trivy). Never `curl | sh` installers, never third-party binaries.
- Every `apt-get install` layer ends with `apt-get clean && rm -rf /var/lib/apt/lists/*` and uses `--no-install-recommends` (`ignore=DL3008` is acceptable solely for that reason).
- Python dependencies: `pip3 install --break-system-packages --ignore-installed --no-cache-dir`, versions pinned where upstream provides them.
- `SHELL ["/bin/bash", "-o", "pipefail", "-c"]` stays declared before any RUN.
- Kali metapackage additions require an explicit disk-budget justification (current image ≈ 8.9GB).

## Never
- Never introduce GUI/desktop metapackages (e.g., kali-tools-desktop variants).
- Never bake credentials, `.env` values, or tokens into any layer.
- Never switch base images silently: a base change forces a fresh smoke-test cycle and a new disk baseline entry in `reports/`.

## On completion
Run the AGENTS.md change-validation gate (`make lint && make smoke-test`) before declaring the task done.
