---
description: Agentic loop discipline - change gates, verdict handling and calibration commits for the purple suite.
globs: scenarios/*.yaml, scripts/purple-smoke.sh, reports/findings/*.json
---

# Purple Loop Discipline

## The loop (non-negotiable order)

1. `make purple-up` — productive env + MCP + targets + OpenVAS.
2. `make purple-quick` — deterministic layer must be 100% green before ANY agentic step.
3. Execute the scenario catalog (`scenarios/*.yaml`) via purple-team-operator delegation.
4. report-author closes the cycle with RPT-01.
5. Audit the dated report: verdict must be **10/10 PASS**.
6. FAIL or CALIBRATION → diagnose → fix → commit the calibration (`fix(lab): ...` / `chore(scenarios): calibrate ...`) → back to step 2. A failing state is NEVER committed as final nor ignored.

## Change → required tests matrix

| Changed | Required before continuing |
|---|---|
| Dockerfile / docker-compose*.yml | `make lint && make smoke-test && make purple-quick` |
| MCP wiring files | `make check-mcp && make purple-quick` |
| agents/skills/rules under `.agents/` | `make check-agents` + affected scenarios |
| scenarios/*.yaml | affected scenarios re-run + `make check-agents` |
| findings schema.json | TRI-01 + RPT-01 re-run |

## Verdict semantics
- Only PASS closes work. CALIBRATION is a tracked TODO against the catalog file itself.
- DEF-01 detection misses are RESULTS (breach), not scenario failures — they go into report section 4 and the hardening backlog.

## Commit discipline inside the loop
- Baseline commit BEFORE first suite run of any new capability.
- One calibration per commit; never mix infra fixes with scenario tweaks.
- Final green run produces: dated informe + evidence dir + updated digest/baseline notes, committed together as `docs(lab): purple suite N/N PASS`.
