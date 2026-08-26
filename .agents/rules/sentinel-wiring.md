---
description: Sentinel mode invariants - human authorization registry and the execute-never-publish principle.
globs: scripts/sentinel-*.sh, .env.example
---

# Sentinel Wiring Rules

## Principio rector (informativo, no restrictivo)
- Las capacidades NUNCA se eliminan ni se bloquean silenciosamente. Toda operación
  fuera del laboratorio ENLAZA un registro de autorización humana vigente
  (`reports/authorizations/*.json` con nombre completo y cargo del responsable).
- Sin registro, los scripts GUÍAN (mensaje con el comando a ejecutar), no castigan.

## Ejecutar ≠ publicar
- Ningún script del proyecto ejecuta `git add`, `git commit` ni `git push`.
- Toda evidencia aterriza localmente (`reports/evidence/sentinel/`,
  `reports/findings/sentinel/`, `state.json`). Publicar es decisión humana manual.

## Notificaciones
- El webhook envía SOLO el resumen mínimo agregado — nunca código, nunca evidencia cruda.
- `SENTINEL_WEBHOOK_URL` vacía = notificación deshabilitada, la corrida continúa.

## Registros de autorización
- Append-only; contienen datos personales → `chmod 600` al crearlos.
- Si el responsable NO consiente su publicación en repo público, mover el JSON a
  `reports/authorizations/private/` (git-ignorado) conservando solo el hash en el índice.

## Change gate
Tras cualquier cambio en `scripts/sentinel-*`: `bash -n` sobre cada script + prueba
de guía sin auth (`exit 2`) antes de terminar.
