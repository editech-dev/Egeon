# Walkthrough — Ciclo de vida del loop púrpura

Guía operativa del ciclo completo **construir → probar → auditar → calibrar → cerrar**.
La prueba viva de que funciona: [`reports/2026-08-26-informe-pentest-lab.md`](../reports/2026-08-26-informe-pentest-lab.md) (10/10 PASS, iteración 3).

## El loop en 6 pasos

```bash
make purple-up        # 1. Ambiente completo: kali + OpenVAS + MCP + targets
make purple-quick     # 2. Capa determinista INFRA-01 (segundos) — debe estar 100% verde
#                     3. Capa agéntica: delegar scenarios/*.yaml a purple-team-operator
#                     4. RPT-01: report-author redacta reports/YYYY-MM-DD-informe-pentest-lab.md
#                     5. AUDITORÍA: ¿veredicto 10/10 PASS?
make purple-down      # 6. Teardown (o volver a 2 tras cada corrección)
```

## Cadena de delegación (paso 3)

```
purple-team-operator (orquestador, único ejecutor contra targets)
├── scope-check.sh <host>          ← precondition obligatoria por escenario
├── nmap-scanner                   ← WEB-01
├── web-app-scanner                ← WEB-02 (feroxbuster), WEB-03 (nuclei), WEB-04 (sqlmap)
├── metasploit-exploiter           ← EXP-01 (cadena RPC→módulo→evidencia)
├── siem-log-analyzer              ← DEF-01 (matriz ataque→detectado→brecha)
├── openvas-scanner-manager        ← OPS-01 (GMP socket unix dentro del contenedor)
├── vulnerability-triage-manager   ← TRI-01 (schema + CVSS/EPSS + P0-P3)
└── report-author                  ← RPT-01 (informe estándar desde plantilla)
```

## Dónde aterriza todo

| Artefacto | Ruta |
|---|---|
| Veredictos por escenario | `reports/evidence/<ID>/summary.json` |
| Evidencia cruda y logs | `reports/evidence/<ID>/{raw,logs}/` |
| Hallazgos estructurados | `reports/findings/HALL-*.json` (validados contra `schema.json`) |
| Informe final | `reports/YYYY-MM-DD-informe-pentest-lab.md` |

## Disciplina tras cualquier cambio

Regla vinculante: [`.agents/rules/purple-loop.md`](../.agents/rules/purple-loop.md).
Resumen: FAIL o CALIBRATION ⇒ diagnóstico ⇒ fix ⇒ **commit de la calibración** ⇒ vuelta a paso 2.
Un estado fallido jamás se ignora ni se comifica como final. Solo PASS cierra trabajo.

## Lecciones ya capturadas por el loop (historia real)

- Juice-shop crash-loop por heap-OOM bajo ráfaga → hardening `NODE_OPTIONS` + mem (iter 1)
- `gvm-cli` no corre como root y esta imagen OpenVAS usa **socket unix**, no TCP 9390 (iter 2)
- Config "Discovery" de OpenVAS tiene techo de severidad low → "Full and fast" acotado a dvwa (iter 2→3)
- openvas necesitaba membresía en target-net para alcanzar objetivos (iter 2)
