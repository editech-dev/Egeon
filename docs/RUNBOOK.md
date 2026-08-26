# Runbook Operativo — kali-docker-pentest-lab

Manual operativo compartido para **humanos y agentes de IA**. Describe el ciclo de vida completo del laboratorio: operación diaria, escaneo bajo demanda, higiene de disco, respaldos y recuperación ante desastre.

---

## 1. Identidad del entorno

| Elemento | Valor |
|---|---|
| Proyecto Compose | `kali-docker-pentest-lab` |
| Servicio principal | `kali-custom` → contenedor `kali_custom_environment` |
| Servicio opcional | `openvas` → contenedor `openvas_gvm` (perfil `scanner`) |
| Red interna | `security-net` (bridge) |
| Volúmenes | `openvas_data`, `openvas_var` |
| GUI OpenVAS | https://localhost:9392 |
| Credenciales | Variables `OPENVAS_USERNAME` / `OPENVAS_PASSWORD` en `.env` |

**Regla de alcance inquebrantable**: toda operación Docker queda limitada a recursos con label `com.docker.compose.project=kali-docker-pentest-lab`. Nunca tocar imágenes, volúmenes o contenedores de otros proyectos.

---

## 2. Operación diaria (Makefile)

```bash
make up          # Levanta Kali (único servicio por defecto)
make shell       # Shell interactivo dentro de Kali
make down        # Detiene y elimina contenedores (volúmenes persisten)
make status      # Estado de contenedores + resumen de recursos
make help        # Lista completa de targets
```

El workspace completo del repo está montado en `/workspace` dentro del contenedor; los artefactos generados (`reports/`, `evidence/`, `recon/`, `triage/`) persisten en el host automáticamente.

---

## 3. Escaneo con OpenVAS y servidores MCP (bajo demanda)

OpenVAS **no arranca por defecto** (perfil `scanner`) y tiene el auto-update del feed **desactivado** (`AUTO_UPDATE=NO`). Esto es deliberado para evitar crecimiento anómalo de disco.

```bash
make scan-up     # Arranca openvas_gvm
# Primera vez: sincroniza el feed NVT una única vez (~5-8GB, NO recurrente)
# GUI: https://localhost:9392

make sync-feed   # Sincronización manual posterior del feed (solo si se necesita)
make scan-down   # Detiene y elimina el contenedor (el volumen persiste)
```

### Objetivos vulnerables y loop púrpura (perfiles `targets`)

El ambiente de pruebas (juice-shop, dvwa) vive en `docker-compose.targets.yml` — nunca arranca con `make up`:

```bash
make targets-up     # Levanta objetivos (requiere ambiente productivo previo)
make targets-down   # Los detiene

make purple-up      # Loop completo: kali + OpenVAS + MCP + objetivos
make purple-quick   # Capa determinista INFRA-01 (gate antes de cualquier prueba agéntica)
make purple-test    # Suite completa (recordatorio de delegación del catálogo)
make purple-down    # Teardown del ambiente púrpura
```

Catálogo: `scenarios/*.yaml` (10 escenarios). Evidencia: `reports/evidence/`. Informe tipo: [`reports/2026-08-26-informe-pentest-lab.md`](../reports/2026-08-26-informe-pentest-lab.md). Guía completa: [WALKTHROUGH.md](WALKTHROUGH.md). Regla vinculante del ciclo: `.agents/rules/purple-loop.md`.

## 4. Sentinel — auditoría empresarial automatizada

Modo proactivo para infraestructura real autorizada (≤50 equipos): escaneo OpenVAS parametrizado → triage → delta → webhook. Toda corrida enlaza un registro de responsabilidad humana (nombre completo + cargo). **Ejecutar ≠ publicar**: los scripts jamás hacen git push; la evidencia aterriza local y publicarla es decisión humana manual.

```bash
make sentinel-authorize              # registro del responsable (1 vez por engagement)
make sentinel-run AUTH=<id>          # auditoría contra SENTINEL_TARGETS (.env)
make sentinel-notify RUN_DATE=<f> AUTH=<id>   # resumen por webhook
make sentinel-cron-help              # línea de programación
```

Detalle y límites honestos → [SENTINEL.md](SENTINEL.md).

### Servidores MCP (capa agéntica, perfil `mcp`)

Los servidores MCP corren contenedorizados exponiendo SSE en `127.0.0.1` — nunca arrancan solos:

```bash
make mcp-up      # Levanta nmap/metasploit/openvas/semgrep MCP (:8001-8005)
make mcp-down    # Los detiene
make check-mcp   # Valida consistencia del wiring en los 4 harnesses
```

Registro canónico y prerequisitos por servidor → [docs/MCP.md](MCP.md).
Verificación por harness una vez activos: `/mcp` (Claude Code), `opencode mcp list`, `codex status`.

Consulta desde Kali hacia OpenVAS vía GMP/TLS:

```bash
gvm-cli --gmp-username "$OPENVAS_USERNAME" --gmp-password "$OPENVAS_PASSWORD" \
  tls --hostname openvas --port 9390 --xml "<get_version/>"
```

---

## 5. Higiene de disco y monitoreo

Histórico: este proyecto llegó a acumular **63GB anómalos** (volumen OpenVAS en auto-sync + build cache residual). Las salvaguardas actuales:

| Salvaguarda | Mecanismo | Umbral de alerta |
|---|---|---|
| Feed OpenVAS | `AUTO_UPDATE=NO` + perfil bajo demanda | volumen `openvas_data` > 10GB sin escaneos recientes |
| Límites de recursos | `mem_limit`/`cpus` por servicio | consumo sostenido al límite |
| Logs de contenedor | json-file 10MB × 3 rotación | — |
| Healthchecks | tools-check (kali) / TCP 9392 (openvas) | estado `unhealthy` |
| Auditoría mensual | `make audit` | cualquier volumen creciendo >2GB/mes |
| Build cache | regenerable | > 5GB → `make clean-cache` |

---

## 6. Validación de la imagen

```bash
make lint         # hadolint sobre nuestro propio Dockerfile
make smoke-test   # verifica 28 herramientas críticas dentro del contenedor
make check-agents # valida el wiring de agentes/skills (OpenCode, Antigravity, Codex, Claude Code)
```

Nota: Kali sustituyó `gobuster` por `feroxbuster` como fuzzer por defecto en `kali-tools-web`; el smoke test ya refleja esta realidad.

---

## 7. Respaldos

Contenido a preservar (todo vive en el repo/host, no en contenedores):

- `my_kali_data/` — datos persistentes del entorno Kali
- `reports/`, `evidence/`, `recon/`, `triage/` — artefactos de auditoría
- `.env` — credenciales (NUNCA a git; copia física segura)

```bash
tar czf lab-backup-$(date +%F).tgz my_kali_data reports evidence recon triage .env
```

---

## 8. Recuperación ante desastre

### 7.1 Imagen corrupta o herramientas ausentes (smoke test falla)
```bash
docker compose build --no-cache && make up && make smoke-test
```
Costo: ~30 min y ~5GB de descarga de paquetes (una vez).

### 7.2 Reset del volumen OpenVAS (crecimiento anómalo o corrupción)
```bash
make scan-down
docker volume rm kali-docker-pentest-lab_openvas_data   # libera su tamaño (~GB)
# El feed se re-sincona una vez en el próximo make scan-up
```

### 7.3 Reset total del laboratorio (estado limpio de fábrica)
```bash
make down
docker compose down -v --remove-orphans    # ¡elimina volúmenes del proyecto!
docker rmi kali-docker-pentest-lab-kali-custom
docker compose build && make up && make smoke-test
```

### 7.4 Diagnóstico rápido de disco
```bash
make audit            # inventario solo lectura con umbrales
docker system df -v   # detalle completo global (referencia)
```

---

## 9. Convenciones

- Reportes y auditorías → `reports/YYYY-MM-DD-<tema>.md` (ver `reports/README.md`)
- Reglas condicionales de dominio → `.agents/rules/*.md` (activación por globs; ver `docs/INTEGRATIONS.md`)
- Commits atómicos por dominio → subagente `git-manager`
- Cambios de infraestructura (Dockerfile/compose) → siempre seguidos de `make lint && make smoke-test`
