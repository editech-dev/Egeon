# Reportes del laboratorio

Historial de auditorías, informes técnicos, evidencias y hallazgos del proyecto.

## Convención de nomenclatura

```
YYYY-MM-DD-<tema>.<ext>
```

Ejemplos:
- `2026-08-25-disk-audit.md` — auditoría mensual de disco (`make audit`)
- `2026-08-26-informe-pentest-lab.md` — informe púrpura estándar (RPT-01)

## Estructura

| Ruta | Contenido |
|---|---|
| `*.md`, `*.txt` raíz | Informes fechados y baselines (append-only) |
| `evidence/` | Salida cruda por escenario: `evidence/<SCENARIO-ID>/{raw,logs}/` + `summary.json` (loop púrpura) |
| `evidence/sentinel/` | Corridas Sentinel empresariales por fecha/objetivo (`report.xml`) |
| `findings/schema.json` | Contrato JSON de hallazgos — toda evidencia estructurada lo respeta |
| `findings/HALL-*.json` | Hallazgos del loop púrpura |
| `findings/sentinel/` | Hallazgos empresariales + `state.json` (delta-dedup) |
| `authorizations/*.json` | Registros de responsabilidad humana Sentinel (chmod 600; `private/` git-ignorado) |
| `templates/informe-pentest.md` | Plantilla estándar consumida por report-author |

## Reglas

- Los informes fechados son append-only: no editarlos, crear uno nuevo con nueva fecha.
- Toda evidencia aterriza aquí en LOCAL; publicarla es decisión humana manual.
