---
name: purple-team-operator
description: Operational manual for executing the versioned purple scenario catalog - delegation prompts, verdict semantics, evidence layout and failure triage.
---

# Skill Manual: Purple Team Operator

## Overview

Defines HOW the scenario catalog is executed deterministically. The catalog
(`scenarios/*.yaml`) defines WHAT; this manual defines the operating procedure.

## Verdict semantics (strict)

| Verdict | Meaning |
|---|---|
| `PASS` | `pass_if` satisfied with evidence on disk |
| `FAIL:<motivo>` | pass_if NOT met — correction required by orchestrator |
| `CALIBRATION:<motivo>` | scenario itself needs adjustment (tool drift, timing, flaky step) — counts as FAIL until catalog updated |

## Evidence layout (fixed contract)

```
reports/evidence/<SCENARIO-ID>/
├── raw/            salida cruda de herramientas sin recortar
├── logs/           extractos de docker logs de targets
└── summary.json    {"scenario":"...","verdict":"...","started":"...","duration_s":N,"checks":[{name,ok,ref}]}
```

## Delegation prompts per scenario family

- **Recon (WEB-01)**: nmap-scanner con `-sV --open` contra host:puerto del YAML;
  PASS si servicios esperados aparecen en grep del output.
- **Content (WEB-02)**: feroxbuster wordlist common, rate 150, depth 2;
  PASS si ≥N rutas descubiertas según YAML.
- **CVEs (WEB-03)**: web-app-scanner nuclei `-severity medium,high,critical`;
  PASS si hallazgos → JSON válido contra `reports/findings/schema.json`.
- **Injection (WEB-04)**: web-app-scanner sqlmap `--batch --level=2 --risk=1`
  SOLO tras scope-check; prohibido --os-shell/--flush-session.
- **Exploit chain (EXP-01)**: metasploit-exploiter vía msfrpcd:55553;
  valida sesión RPC autenticada + módulo auxiliar ejecutado + evidencia.
- **Detection (DEF-01)**: siem-log-analyzer grepea `docker logs target_*`
  buscando huellas de WEB-01..04 (payloads, rutas, user-agents anómalos).
- **Triage (TRI-01)**: vulnerability-triage-manager puntúa findings abiertos.
- **OpenVAS (OPS-01)**: openvas-scanner-manager crea task contra dvwa,
  espera estado Done (timeout del YAML), exporta XML y cuenta resultados.

## Failure triage (first response)

1. Tool missing/version drift → check smoke-test, recalibrate scenario or image.
2. Network unreachable → verify target-net membership (`docker inspect`).
3. Timing flake → raise timeout in YAML via CALIBRATION note, never silently.
4. Detection miss (DEF-01) → that IS a result: record breach in report section 4.

## Integration

- Orchestrator loop: `make purple-test` → operator executes catalog → report-author.
- All outputs feed `reports/templates/informe-pentest.md` sections 2-5.
