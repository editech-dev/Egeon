# Defensive Security & Auditing Lab (`kali-docker-pentest-lab`)

Este repositorio contiene un entorno de seguridad defensiva containerizado en **Kali Linux** impulsado por un sistema modular de **Agentes de IA y Skills** (`AGENTS.md` y `.agents/`).

Está diseñado para automatizar auditorías de configuración, endurecimiento de contenedores (Container Hardening), análisis estático de código y dependencias (SAST/SCA), gestión y triaje de vulnerabilidades, y análisis de logs e incidentes de seguridad (SIEM/Log Analysis).

---

## 🚀 Arquitectura del Sistema de Agentes

El repositorio utiliza una arquitectura de subagentes y manuales técnicos (skills) ubicados en `.agents/`:

```
.
├── AGENTS.md                          # Documentación maestra y reglas de los agentes
├── agents.md                          # Referencia alias a AGENTS.md
├── Dockerfile                         # Entorno Kali equipado con herramientas defensivas
├── docker-compose.yml                 # Orquestador del contenedor de auditoría
├── .gitignore                         # Control de versiones (incluye .agents, excluye volúmenes)
└── .agents/
    ├── agents/                        # Prompts de subagentes especializados
    │   ├── container-hardening-auditor/agent.md
    │   ├── cicd-sast-sca-auditor/agent.md
    │   ├── vulnerability-triage-manager/agent.md
    │   └── siem-log-analyzer/agent.md
    └── skills/                        # Manuales técnicos detallados por dominio
        ├── container-hardening-auditor/SKILL.md
        ├── cicd-sast-sca-auditor/SKILL.md
        ├── vulnerability-triage-manager/SKILL.md
        └── siem-log-analyzer/SKILL.md
```

---

## 🛠️ Herramientas Defensivas Integradas

La imagen de Docker incluye las siguientes utilidades especializadas preinstaladas sobre Kali Linux:

- **`trivy`**: Análisis de vulnerabilidades en dependencias (SCA) y escaneo de configuración de contenedores e imágenes.
- **`hadolint`**: Linter de Dockerfiles para verificar cumplimiento de buenas prácticas y seguridad.
- **`lynis`**: Auditoría de cumplimiento de seguridad y bastionado de sistemas Linux.
- **`rkhunter` / `chkrootkit`**: Inspección de integridad y detección de rootkits en el sistema operativo.
- **`jq` / `yq`**: Manipulación y análisis avanzado de archivos JSON, YAML y reportes SARIF.
- **`git` / `python3` / `curl`**: Entorno de desarrollo para scripts de auditoría y análisis.

---

## 🤖 Subagentes Disponibles

| Subagente | Path | Descripción |
| :--- | :--- | :--- |
| **Container Hardening Auditor** | [.agents/agents/container-hardening-auditor/agent.md](file:///.agents/agents/container-hardening-auditor/agent.md) | Audita Dockerfiles y Docker Compose contra los CIS Benchmarks, minimización de capas y restricciones de privilegios. |
| **CI/CD SAST & SCA Auditor** | [.agents/agents/cicd-sast-sca-auditor/agent.md](file:///.agents/agents/cicd-sast-sca-auditor/agent.md) | Ejecuta escaneos estáticos (SAST) y de composición (SCA) en repositorios y workflows de CI/CD. |
| **Vulnerability Triage Manager** | [.agents/agents/vulnerability-triage-manager/agent.md](file:///.agents/agents/vulnerability-triage-manager/agent.md) | Ingiere reportes de vulnerabilidades (SARIF/JSON), asigna prioridades por CVSS v3.1/v4.0, EPSS y CISA KEV. |
| **SIEM & Log Analyzer** | [.agents/agents/siem-log-analyzer/agent.md](file:///.agents/agents/siem-log-analyzer/agent.md) | Analiza `auth.log`, `syslog`, eventos de Docker y logs de servidores web para detectar anomalías e intentos de intrusión. |

---

## 🐳 Ejecución del Entorno en Docker

### 1. Construir la imagen e iniciar el contenedor

```bash
docker compose up -d --build
```

### 2. Ejecutar auditorías interactivas

```bash
# Acceder al shell del contenedor Kali Linux
docker compose exec kali-custom /bin/bash

# Ejecutar linteo de Dockerfile desde el contenedor
docker compose exec kali-custom hadolint /workspace/Dockerfile

# Escanear vulnerabilidades de dependencias en el repositorio
docker compose exec kali-custom trivy fs /workspace
```

---

## 📌 Guías y Referencia

Para instrucciones de delegación, reglas de integración y manuales detallados de cada herramienta, consulta **[AGENTS.md](file:///home/edison/kali/kali-docker-pentest-lab/AGENTS.md)**.
