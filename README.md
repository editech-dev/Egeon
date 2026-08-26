# Defensive Security & Pentesting Lab (`kali-docker-pentest-lab`)

> ⚠️ **Aviso**: suite de seguridad para laboratorio auto-contenido con objetivos intencionalmente vulnerables propios. Toda la evidencia publicada corresponde a ese entorno aislado. Ver [SECURITY.md](SECURITY.md).

Entorno integral de seguridad defensiva, bastionado y pruebas de penetración containerizado sobre **Kali Linux** y **Greenbone OpenVAS Community Edition**, impulsado por un sistema modular de **Agentes de IA y Skills** (`AGENTS.md` y `.agents/`).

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
├── README.md                  # Este documento (humanos, español)
├── Makefile                   # Interfaz única de operaciones (up/down/scan/audit...)
├── Dockerfile                 # Entorno Kali robustecido (build multietapa, kali-tools-*, móvil)
├── docker-compose.yml         # Orquestación: kali-custom + openvas (perfil scanner)
├── .dockerignore              # Contexto de build mínimo
├── .env.example               # Plantilla de credenciales (.env va ignorado por git)
├── opencode.json              # Config del harness OpenCode
├── .mcp.json                  # Servidores MCP project-scope (Claude Code; SSE, perfil mcp)
├── docs/
│   ├── RUNBOOK.md             # Manual operativo: ciclo de vida, higiene, recuperación
│   ├── INTEGRATIONS.md        # Compatibilidad multi-harness (OpenCode/Antigravity/Codex/Claude)
│   └── MCP.md                 # Registro canónico de servidores MCP (puertos, estado, fuentes)
├── scripts/
│   ├── docker-audit.sh        # Auditoría mensual de recursos (solo lectura)
│   ├── smoke-test.sh          # Valida las 28 herramientas críticas en el contenedor
│   ├── check-agents.sh        # Valida el wiring de agentes/skills de los 4 harnesses
│   └── check-mcp.sh           # Valida consistencia MCP entre los 4 harnesses
├── reports/                   # Reportes y auditorías fechadas (ver reports/README.md)
└── .agents/                   # FUENTE ÚNICA DE VERDAD (agentes planos + skills)
    ├── agents/*.md            # Prompts de 9 subagentes (formato plano nativo Antigravity)
    ├── skills/*/SKILL.md      # Manuales técnicos detallados por dominio
    └── rules/*.md             # 7 reglas condicionales por contexto (globs-triggered)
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

# Consulta GMP a OpenVAS desde Kali (con scan-up activo)
docker compose exec kali-custom gvm-cli \
  --gmp-username "$OPENVAS_USERNAME" --gmp-password "$OPENVAS_PASSWORD" \
  tls --hostname openvas --port 9390 --xml "<get_version/>"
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

Definidos en `.agents/agents/*/agent.md` con sus manuales en `.agents/skills/*/SKILL.md`:

| Subagente | Dominio |
| :--- | :--- |
| [container-hardening-auditor](.agents/agents/container-hardening-auditor/agent.md) | Audita Dockerfiles/compose contra CIS Benchmarks y privilegios. |
| [cicd-sast-sca-auditor](.agents/agents/cicd-sast-sca-auditor/agent.md) | SAST, SCA, SBOM y workflows CI/CD. |
| [vulnerability-triage-manager](.agents/agents/vulnerability-triage-manager/agent.md) | Priorización CVSS v3.1/v4.0, EPSS, CISA KEV. |
| [siem-log-analyzer](.agents/agents/siem-log-analyzer/agent.md) | Análisis auth.log/syslog/Docker/web para anomalías. |
| [openvas-scanner-manager](.agents/agents/openvas-scanner-manager/agent.md) | Orquesta escaneos Greenbone vía gvm-cli/GMP-TLS. |
| [nmap-scanner](.agents/agents/nmap-scanner/agent.md) | Reconocimiento, puertos, servicios/SO y NSE. |
| [metasploit-exploiter](.agents/agents/metasploit-exploiter/agent.md) | Explotación, msfvenom, Meterpreter, pivoting. |
| [git-manager](.agents/agents/git-manager/agent.md) | Commits atómicos convencionales por dominio. |

---

## Documentación operativa

- **[docs/RUNBOOK.md](docs/RUNBOOK.md)** — ciclo de vida completo: operación diaria, escaneo bajo demanda, higiene de disco, respaldos y recuperación ante desastre.
- **[docs/INTEGRATIONS.md](docs/INTEGRATIONS.md)** — compatibilidad con OpenCode, Antigravity CLI, Codex y Claude Code desde una fuente única.
- **[AGENTS.md](AGENTS.md)** — reglas operativas y guardrails para agentes de IA.
- **[reports/](reports/README.md)** — historial de auditorías de disco e informes.

---

## Autoría

**Editech**

- GitHub: [github.com/editech](https://github.com/editech)
- Web: [editech.dev](https://editech.dev)
- Licencia: [MIT](LICENSE)

