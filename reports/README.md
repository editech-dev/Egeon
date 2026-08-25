# Reportes del laboratorio

Historial de auditorías de recursos e informes técnicos del proyecto.

## Convención de nomenclatura

```
YYYY-MM-DD-<tema>.<ext>
```

Ejemplos:
- `2026-08-25-disk-audit.md` — auditoría mensual de disco (`make audit`)
- `2026-09-01-openvas-scan-report.xml` — exportación GMP de un escaneo

## Contenido actual

| Archivo | Descripción |
|---|---|
| `disk-baseline-2026-08-25.txt` | Snapshot pre-limpieza (~154GB en Docker) |
| `disk-audit-2026-08-25.md` | Informe de la intervención: ~63GB liberados + causas raíz |

## Reglas

- Los reportes son artefactos de solo lectura; no editar informes fechados, crear uno nuevo.
- Las evidencias de escaneos van en `evidence/`, no aquí.
