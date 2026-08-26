# Sentinel — Auditoría empresarial automatizada

Modo de operación del laboratorio para gestionar vulnerabilidades de forma
**proactiva y programada** sobre infraestructura real autorizada (diseñado para
segmentos de ≤50 equipos).

## Arquitectura

```
SENTINEL_TARGETS (CIDR/IPs en .env)
        ↓  make sentinel-run AUTH=<id>
OpenVAS "Full and fast" vía GMP socket unix   ← S5: +credenciales SSH/SMB opcionales
        ↓
HALL-SNT-*.json (schema estándar, reports/findings/sentinel/)
        ↓  delta-dedup state.json — solo novedades
sentinel-notify.sh → webhook genérico (resumen mínimo)
        ↓
EVIDENCIA LOCAL. Publicar = acto humano manual (ejecutar ≠ publicar).
```

## Protocolo de responsabilidad humana (informativo)

Las capacidades nunca se bloquean; se **atribuyen**:

1. `make sentinel-authorize` → pide nombre completo, cargo, organización,
   alcance exacto, ventana temporal y tipo de prueba.
2. Emite `reports/authorizations/<ID>.json` inmutable (chmod 600) con fingerprint
   SHA-256 de los campos.
3. Toda corrida exige `--auth <ID>` cuyo alcance cubra los objetivos (validación
   CIDR). Sin registro, el script guía con el comando a ejecutar — no castiga.

> *"La herramienta no decide; el humano nombrado en el registro responde."*

## Operación

```bash
# 1) Configurar alcance y webhook en .env (ver .env.example sección Sentinel)
# 2) Registrar responsable (una vez por engagement)
make sentinel-authorize
# 3) Correr auditoría
make sentinel-run AUTH=<authorization_id>
# 4) Notificar resumen
make sentinel-notify RUN_DATE=$(date -u +%F) AUTH=<authorization_id>
# 5) Programación (opcional)
make sentinel-cron-help   # línea cron lista para crontab -e
```

## Límites honestos

| Capa | Automatizable contra producción |
|---|---|
| Escaneo remoto versionado (OpenVAS/Nmap) | ✅ con ventana y registro |
| Puntuación, deduplicación, informe, notificación | ✅ total |
| Explotación activa (sqlmap/Metasploit) | ❌ reservada a staging/laboratorio; si algún día se requiere, pasa por el MISMO registro de autorización — informativo, no restrictivo |

## Privacidad del registro

Los JSON de autorización contienen datos personales. Si el responsable no consiente
su publicación en este repositorio público, muévelos a
`reports/authorizations/private/` (git-ignorado); el hash SHA-256 queda como prueba
de existencia sin exponer identidad.
