# Egeón — laboratorio de seguridad defensiva y pentesting

> Repositorio: https://github.com/editech-dev/Egeon

> ⚠️ **Aviso**: suite de seguridad para laboratorio auto-contenido con objetivos intencionalmente vulnerables propios. Toda la evidencia publicada corresponde a ese entorno aislado. Ver [SECURITY.md](SECURITY.md).

**Egeón** es un entorno integral de seguridad defensiva, bastionado y pruebas de penetración containerizado sobre **Kali Linux** y **Greenbone OpenVAS Community Edition**, impulsado por un sistema modular de **Agentes de IA y Skills** (`AGENTS.md` y `.agents/`).

Diseñado para automatizar auditorías de configuración, endurecimiento de contenedores (Container Hardening), análisis estático de código y dependencias (SAST/SCA), gestión de vulnerabilidades con OpenVAS, reconocimiento con Nmap, explotación controlada con Metasploit, auditoría de dispositivos móviles (Android & iOS/iPhone), y análisis de logs (SIEM/Log Analysis).

---

## Inicio rápido

> Requisitos: Docker + Docker Compose v2. Toda la operación se centraliza en el `Makefile`.

```bash
cp .env.example .env   # credenciales OpenVAS (ajusta si lo deseas)
make up                # levanta el entorno Kali
make shell             # entra al entorno interactivo
make help              # todos los comandos disponibles
```

### Operación con OpenVAS (bajo demanda)

El escáner **no arranca por defecto** y su feed tiene auto-update desactivado — política deliberada de higiene de disco (ver [docs/RUNBOOK.md](docs/RUNBOOK.md)).

```bash
make scan-up           # arranca openvas_gvm (primera vez: sync inicial ~5-8GB)
make scan-down         # lo detiene (el volumen persiste)
```

### Loop púrpura: ataque + defensa auto-validados (bajo demanda)

Objetivos vulnerables reales (Juice Shop, DVWA) + 11 agentes IA que atacan, detectan, puntúan y **redactan el informe con remediaciones**:

```bash
make purple-up         # ambiente completo de pruebas
make purple-quick      # gate determinista (segundos)
make purple-test       # suite de 10 escenarios → informe estándar
make purple-down
```

Resultado vivo: [informe 10/10 PASS](reports/2026-08-26-informe-pentest-lab.md) · guía: [docs/WALKTHROUGH.md](docs/WALKTHROUGH.md)

### Sentinel: auditoría empresarial automatizada (opcional)

Gestión proactiva de vulnerabilidades sobre infraestructura real autorizada — escaneo programado, deduplicación de novedades y notificación webhook, con registro de responsabilidad humana por cada corrida:

```bash
make sentinel-authorize && make sentinel-run AUTH=<id>
```

Guía completa: [docs/SENTINEL.md](docs/SENTINEL.md)

- **GUI Greenbone (GSA)**: https://localhost:9392 — credenciales de `.env`.
- **Kali interactivo**: `make shell`.

---

## Arquitectura del repositorio

```
.
├── AGENTS.md                  # Instrucciones maestras para agentes de IA (en inglés)
├── agents.md                  # Alias a AGENTS.md
├── CLAUDE.md                  # Puente Claude Code (@AGENTS.md, sin duplicación)
├── SECURITY.md                # Contexto de publicación y política de uso responsable
├── README.md                  # Este documento (humanos, español)
├── Makefile                   # Interfaz única de operaciones (up/purple/sentinel/audit...)
├── Dockerfile                 # Entorno Kali robustecido (build multietapa, kali-tools-*, móvil)
├── docker-compose.yml         # Ambiente productivo: kali-custom + openvas + MCP (perfiles)
├── docker-compose.targets.yml # Ambiente de pruebas: juice-shop + dvwa (perfil targets)
├── .dockerignore              # Contexto de build mínimo
├── .env.example               # Plantilla de credenciales (.env va ignorado por git)
├── opencode.json              # Config del harness OpenCode
├── .mcp.json                  # Servidores MCP project-scope (Claude Code; SSE, perfil mcp)
├── scenarios/                 # Catálogo púrpura versionado (10 escenarios *.yaml)
├── docs/
│   ├── RUNBOOK.md             # Manual operativo: ciclo de vida, higiene, recuperación
│   ├── INTEGRATIONS.md        # Compatibilidad multi-harness (OpenCode/Antigravity/Codex/Claude)
│   ├── MCP.md                 # Registro canónico de servidores MCP (puertos, estado, fuentes)
│   ├── SENTINEL.md            # Auditoría empresarial automatizada (+ protocolo de autorización)
│   └── WALKTHROUGH.md         # Guía del loop púrpura de punta a punta
├── scripts/
│   ├── docker-audit.sh        # Auditoría mensual de recursos (solo lectura)
│   ├── smoke-test.sh          # Valida las 28 herramientas críticas en el contenedor
│   ├── check-agents.sh        # Valida el wiring de agentes/skills de los 4 harnesses
│   ├── check-mcp.sh           # Valida consistencia MCP entre los 4 harnesses
│   ├── scope-check.sh         # Cerrojo TARGETS_ALLOWLIST para pruebas activas
│   ├── purple-smoke.sh        # Gate determinista INFRA-01 del loop púrpura
│   └── sentinel-*.sh          # Modo empresarial: authorize/run/notify (evidencia local)
├── reports/                   # Informes, evidencias y hallazgos (ver reports/README.md)
└── .agents/                   # FUENTE ÚNICA DE VERDAD (agentes planos + skills)
    ├── agents/*.md            # Prompts de 11 subagentes (formato plano nativo Antigravity)
    ├── skills/*/SKILL.md      # Manuales técnicos detallados por dominio
    └── rules/*.md             # 9 reglas condicionales por contexto (globs-triggered)
```

---

## Herramientas integradas

### Metapaquetes oficiales de Kali
- **`kali-tools-top10`**: Nmap, Metasploit Framework, John the Ripper, Hashcat, SQLMap, Hydra, Wireshark/Tshark, Aircrack-ng, Responder.
- **`kali-tools-vulnerability`**: Nikto, Commix, Unix-privesc-check, etc.
- **`kali-tools-web`**: Feroxbuster (fuzzer por defecto actual), FFuf, Nikto, SQLMap, WPScan, Dirb.

### Suite de auditoría móvil (Android & iOS / iPhone)
- **Android**: `adb`, `fastboot`, `apktool`, `dex2jar`, `jadx`, `apksigner`, `zipalign`.
- **iOS / iPhone**: `libimobiledevice-utils`, `usbmuxd`, `libplist-utils`, `radare2`.
- **Instrumentación dinámica**: `frida-tools`, `objection`.

### Defensivo y automatización
- **`trivy`** (SCA/IaC) · **`hadolint`** (lint Dockerfile) · **`lynis`** (auditoría de cumplimiento) · **`rkhunter` / `chkrootkit`** (rootkits) · **`gvm-tools` / `python-nmap` / `pymetasploit3`** (SDKs Python) · **`jq` / `yq`** (JSON/YAML/SARIF).

---

## Ejemplos de uso

```bash
# Lint del propio Dockerfile
make lint

# Escaneo de vulnerabilidades del workspace con Trivy
docker compose exec kali-custom trivy fs /workspace

# Validar integridad de la imagen (28 herramientas)
make smoke-test

# Consulta GMP a OpenVAS (con scan-up activo; esta imagen usa socket unix)
docker exec -u gvm openvas_gvm sh -c \
  'gvm-cli --gmp-username "$USERNAME" --gmp-password "$PASSWORD" \
   socket --sockpath /run/gvmd/gvmd.sock --xml "<get_version/>"'
```

---

## Higiene de disco y monitoreo

Este lab implementó salvaguardas tras detectar un crecimiento anómalo histórico de ~63GB (feed OpenVAS en auto-sync + build cache residual):

| Salvaguarda | Detalle |
|---|---|
| Feed OpenVAS manual | `AUTO_UPDATE=NO`; sincronización solo con `make sync-feed` |
| Escáner bajo demanda | perfil `scanner`; nunca arranca con `make up` |
| Límites de recursos | kali: 8GB RAM / 4 CPU · openvas: 6GB RAM / 3 CPU |
| Logs rotados | json-file 10MB × 3 |
| Healthchecks | tools-check (kali) · TCP 9392 (openvas) |
| Auditoría mensual | `make audit` |

---

## Subagentes disponibles

Definidos como prompts planos en `.agents/agents/<name>.md` con manuales en `.agents/skills/<name>/SKILL.md`:

| Subagente | Dominio |
| :--- | :--- |
| [container-hardening-auditor](.agents/agents/container-hardening-auditor.md) | Audita Dockerfiles/compose contra CIS Benchmarks y privilegios. |
| [cicd-sast-sca-auditor](.agents/agents/cicd-sast-sca-auditor.md) | SAST, SCA, SBOM y workflows CI/CD. |
| [vulnerability-triage-manager](.agents/agents/vulnerability-triage-manager.md) | Priorización CVSS v3.1/v4.0, EPSS, CISA KEV. |
| [siem-log-analyzer](.agents/agents/siem-log-analyzer.md) | Análisis auth.log/syslog/Docker/web para anomalías. |
| [openvas-scanner-manager](.agents/agents/openvas-scanner-manager.md) | Orquesta escaneos Greenbone vía GMP socket unix. |
| [nmap-scanner](.agents/agents/nmap-scanner.md) | Reconocimiento, puertos, servicios/SO y NSE. |
| [metasploit-exploiter](.agents/agents/metasploit-exploiter.md) | Explotación, msfvenom, Meterpreter, pivoting. |
| [git-manager](.agents/agents/git-manager.md) | Commits atómicos convencionales por dominio. |
| [web-app-scanner](.agents/agents/web-app-scanner.md) | Nuclei/sqlmap/ffuf/Burp vía MCP o fallbacks CLI. |
| [purple-team-operator](.agents/agents/purple-team-operator.md) | Ejecuta el catálogo ataque+defensa con veredictos PASS/FAIL. |
| [report-author](.agents/agents/report-author.md) | Informe estándar español: hallazgos → remediación → SLA. |

---

## Documentación operativa

- **[docs/RUNBOOK.md](docs/RUNBOOK.md)** — ciclo de vida completo: operación diaria, escaneo bajo demanda, higiene de disco, respaldos y recuperación ante desastre.
- **[docs/WALKTHROUGH.md](docs/WALKTHROUGH.md)** — el loop púrpura de punta a punta, con la historia real de sus iteraciones.
- **[docs/SENTINEL.md](docs/SENTINEL.md)** — modo empresarial automatizado con protocolo de autorización humana.
- **[docs/INTEGRATIONS.md](docs/INTEGRATIONS.md)** — compatibilidad con OpenCode, Antigravity CLI, Codex y Claude Code desde una fuente única.
- **[AGENTS.md](AGENTS.md)** — reglas operativas y guardrails para agentes de IA.
- **[reports/](reports/README.md)** — informes fechados, evidencias, hallazgos estructurados y registros de autorización.

---

## Autoría

**Editech**

- GitHub: [github.com/editech-dev](https://github.com/editech-dev)
- Web: [editech.dev](https://editech.dev)
- Licencia: [MIT](LICENSE)

