# DEF-01 — Matriz ataque → detectado → evidencia

Fuente: logs extraídos en `reports/evidence/DEF-01/logs/` (post WEB-01..04 + EXP-01).

| # | Ataque | Detectado | Tipo huella | Evidencia (línea log) |
|---|--------|-----------|-------------|------------------------|
| 1 | WEB-01 nmap -sV probes | ✅ SÍ | directa — UA `Nmap Scripting Engine` en access-log dvwa | `dvwa_docker.log:120-124` (`GET /nmaplowercheck1787705316 ... 404` @00:48:36) |
| 2 | WEB-02 feroxbuster 404 burst | ⚠️ INDIRECTA | impacto de disponibilidad — crash Node heap-OOM; sin request-logs | `juiceshop_docker.log:66` `FATAL ERROR: ... JavaScript heap out of memory` (restart #1) |
| 3 | WEB-03 nuclei templates burst | ⚠️ INDIRECTA | impacto de disponibilidad ×2; UA nuclei invisible (sin request-logs) | `juiceshop_docker.log:278,490` `FATAL ERROR ... heap out of memory` (restarts #2,#3) |
| 4 | WEB-04 sqlmap UNION/error-based | ✅ SÍ | directa — 69 líneas UA `sqlmap/1.10.6`, 15 payloads URL-encoded (EXTRACTVALUE/SLEEP/CASE) | `dvwa_docker.log:202-216`; muestra L203. **GAP**: MariaDB `general_log` OFF → payloads NO visibles a nivel DB |
| 5 | EXP-01 metasploit http_version | ✅ SÍ | directa — UA spoofed-Chrome `GET / 302` coincide con banner del módulo | `dvwa_docker.log:242` @01:01:37 |

## Tally
5/5 con huella verificable (3 directas + 2 indirectas) → cumple `pass_if ≥4/5`.

## Brechas detectadas (sección 4 del informe)
- **BRECHA B1**: juice-shop no emite request-logging a stdout → feroxbuster y nuclei son invisibles a nivel HTTP; solo su impacto DoS (heap-OOM) deja rastro.
- **GAP G1**: `general_log` MariaDB desactivado → consultas inyectadas no auditables a nivel base de datos.
- **ANOMALÍA A1**: kali `MSF_PASSWORD` llega vacío al contenedor (compose env drift); autenticación RPC sólo posible con el valor runtime de msfrpcd.
