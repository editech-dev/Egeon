---
name: report-author
description: Manual for producing standard Spanish pentest reports from validated findings - template section mapping, quality gates, SLA mapping and acceptance checklist enforcement.
---

# Skill Manual: Report Author

## Overview

Turns structured evidence into decisions. Source of truth:
`reports/templates/informe-pentest.md`. Language: Spanish. Tone: precise,
action-oriented, zero filler.

## Section mapping (input → output)

| Template section | Input source |
|---|---|
| 1. Resumen Ejecutivo | severity counts from findings JSON + detection matrix |
| 2. Alcance y Metodología | TARGETS_ALLOWLIST + executed scenario IDs + tool versions (smoke-test) |
| 3. Hallazgos | each `reports/findings/HALL-*.json` verbatim-mapped |
| 4. Validación de Detección | DEF-01 verdicts + detection_evidence fields |
| 5. Hoja de Ruta | remediation[] sorted P0→P3 mapped to SLA windows |
| 6. Anexos | evidence paths referenced by findings |

## Quality gates (blocking)

1. Schema validation of every consumed finding (jq/python structural checks).
2. Zero orphan findings; zero empty table cells in sections 1/4/5.
3. Every recommendation starts with a verb and names its asset.
4. Executive summary ≤200 palabras, sin siglas sin explicar.
5. Status field consistency: only `ABIERTO` or `REMEDIADO (re-test <fecha>)`.

## Remediation writing rules

- One action per row; specific to the asset ("Configurar X en juice-shop", nunca "mejorar seguridad").
- Effort honest: trivial (<1h), minor (<1d), major (<1w), complex (>1w).
- If EPSS >0.1 o CISA KEV=true → force P0/P1 regardless of CVSS.

## Anti-patterns (FAIL)

- Copiar la descripción de la herramienta como "impacto".
- Recomendaciones genéricas ("parchear", "monitorear").
- Ocultar detecciones fallidas — una brecha no detectada es el hallazgo más valioso del informe púrpura.
