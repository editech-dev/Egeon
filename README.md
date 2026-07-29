# Defensive Security & Pentesting Lab (`kali-docker-pentest-lab`)

Este repositorio contiene un entorno integral de seguridad defensiva, bastionado y pruebas de penetración containerizado sobre **Kali Linux** y **Greenbone OpenVAS Community Edition**, impulsado por un sistema modular de **Agentes de IA y Skills** (`AGENTS.md` y `.agents/`).

Está diseñado para automatizar auditorías de configuración, endurecimiento de contenedores (Container Hardening), análisis estático de código y dependencias (SAST/SCA), gestión de vulnerabilidades con OpenVAS, reconocimiento con Nmap, explotación controlada con Metasploit, auditoría de dispositivos móviles (Android & iOS/iPhone), y análisis de logs (SIEM/Log Analysis).

---

## 🚀 Arquitectura del Sistema de Agentes

El laboratorio utiliza una arquitectura unificada de 8 subagentes especializados y manuales técnicos (skills) ubicados en `.agents/`:

```
.
├── AGENTS.md                          # Documentación maestra y reglas de los agentes
├── agents.md                          # Referencia alias a AGENTS.md
├── Dockerfile                         # Entorno Kali robutescido (Build multietapa, kali-tools-*, mobile)
├── docker-compose.yml                 # Orquestación unificada (kali-custom + openvas_gvm)
├── .gitignore                         # Control de versiones (incluye .agents, excluye volúmenes)
└── .agents/
    ├── agents/                        # Prompts de subagentes especializados
    │   ├── container-hardening-auditor/agent.md
    │   ├── cicd-sast-sca-auditor/agent.md
    │   ├── vulnerability-triage-manager/agent.md
    │   ├── siem-log-analyzer/agent.md
    │   ├── openvas-scanner-manager/agent.md
    │   ├── nmap-scanner/agent.md
    │   ├── metasploit-exploiter/agent.md
    │   └── git-manager/agent.md
    └── skills/                        # Manuales técnicos detallados por dominio
        ├── container-hardening-auditor/SKILL.md
        ├── cicd-sast-sca-auditor/SKILL.md
        ├── vulnerability-triage-manager/SKILL.md
        ├── siem-log-analyzer/SKILL.md
        ├── openvas-scanner-manager/SKILL.md
        ├── nmap-scanner/SKILL.md
        ├── metasploit-framework/SKILL.md
        └── git-manager/SKILL.md
```

---

## 🛠️ Herramientas Integradas (Metapaquetes + Auditoría Móvil Android/iOS)

La imagen de Docker `kali-custom` incluye una selección robusta de metapaquetes oficiales de Kali Linux y herramientas de auditoría defensiva y móvil preinstaladas:

### Metapaquetes Oficiales de Kali:
- **`kali-tools-top10`**: Nmap, Metasploit Framework, John the Ripper, Hashcat, SQLMap, Hydra, Wireshark/Tshark, Aircrack-ng, Responder.
- **`kali-tools-vulnerability`**: Nikto, Commix, Unix-privesc-check, etc.
- **`kali-tools-web`**: Gobuster, FFuf, Nikto, SQLMap, WPScan, Dirb.

### Suite de Auditoría Móvil (Android & iOS / iPhone):
- **Android**: `adb`, `fastboot`, `apktool`, `dex2jar`, `jadx`, `apksigner`, `zipalign`.
- **iOS / iPhone**: `libimobiledevice-utils` (`ideviceinfo`, `idevicesyslog`, `idevicepair`, `ideviceinstaller`), `libimobiledevice6`, `usbmuxd`, `libplist-utils` (`plistutil`), `radare2`.
- **Instrumentación Dinámica Móvil**: `frida-tools`, `objection`.

### Auditoría Defensiva y Automatización:
- **`trivy`**: Análisis de vulnerabilidades en dependencias (SCA) y escaneo de configuración de contenedores (Misconfiguration/IaC).
- **`hadolint`**: Linter oficial de Dockerfiles integrado mediante build multietapa.
- **`lynis`**: Auditoría de cumplimiento de seguridad y bastionado de sistemas Linux.
- **`rkhunter` / `chkrootkit`**: Detección de rootkits e inspección de integridad del SO.
- **`gvm-tools` / `python-nmap` / `pymetasploit3`**: SDKs y CLI en Python para automatizar escaneos OpenVAS, Nmap y RPC Metasploit.
- **`jq` / `yq`**: Manipulación y triaje avanzado de archivos JSON, YAML y reportes SARIF.

---

## 🤖 Subagentes Disponibles

| Subagente | Path | Descripción |
| :--- | :--- | :--- |
| **Container Hardening Auditor** | [.agents/agents/container-hardening-auditor/agent.md](file:///.agents/agents/container-hardening-auditor/agent.md) | Audita Dockerfiles y Docker Compose contra los CIS Benchmarks, minimización de capas y restricciones de privilegios. |
| **CI/CD SAST & SCA Auditor** | [.agents/agents/cicd-sast-sca-auditor/agent.md](file:///.agents/agents/cicd-sast-sca-auditor/agent.md) | Ejecuta escaneos estáticos (SAST) y de composición (SCA) en repositorios y workflows de CI/CD. |
| **Vulnerability Triage Manager** | [.agents/agents/vulnerability-triage-manager/agent.md](file:///.agents/agents/vulnerability-triage-manager/agent.md) | Ingiere reportes de vulnerabilidades (SARIF/JSON), asigna prioridades por CVSS v3.1/v4.0, EPSS y CISA KEV. |
| **SIEM & Log Analyzer** | [.agents/agents/siem-log-analyzer/agent.md](file:///.agents/agents/siem-log-analyzer/agent.md) | Analiza `auth.log`, `syslog`, eventos de Docker y logs de servidores web para detectar anomalías e intrusiones. |
| **OpenVAS Scanner Manager** | [.agents/agents/openvas-scanner-manager/agent.md](file:///.agents/agents/openvas-scanner-manager/agent.md) | Orquesta escaneos en Greenbone OpenVAS via `gvm-cli`, exporta reportes XML y enruta CVEs a triaje. |
| **Nmap Scanner** | [.agents/agents/nmap-scanner/agent.md](file:///.agents/agents/nmap-scanner/agent.md) | Reconocimiento de red, escaneo de puertos, detección de servicios/SO y scripting NSE via Nmap. |
| **Metasploit Exploiter** | [.agents/agents/metasploit-exploiter/agent.md](file:///.agents/agents/metasploit-exploiter/agent.md) | Explotación de vulnerabilidades, generación de payloads (`msfvenom`) y post-explotación Meterpreter. |
| **Git Version Control Manager** | [.agents/agents/git-manager/agent.md](file:///.agents/agents/git-manager/agent.md) | Gestiona commits atómicos convencionales agrupados estrictamente por responsabilidad de dominio. |

---

## 🐳 Despliegue Unificado con Docker Compose

La arquitectura utiliza una red interna `security-net` para comunicar el entorno Kali Linux con la suite OpenVAS.

### 1. Construir e iniciar la pila completa

```bash
docker compose up -d --build
```

### 2. Acceso a las Plataformas

- **Greenbone OpenVAS Web GUI (GSA)**: `https://localhost:9392` (Credenciales por defecto: `admin` / `admin`).
- **Entorno Interactivo Kali Linux**:
  ```bash
  docker compose exec kali-custom /bin/bash
  ```

### 3. Ejemplo de Comandos y Auditorías

```bash
# Linteo de Dockerfile con Hadolint (Preinstalado)
docker compose exec kali-custom hadolint /workspace/Dockerfile

# Escaneo de vulnerabilidades en el espacio de trabajo con Trivy
docker compose exec kali-custom trivy fs /workspace

# Auditoría Móvil Android & iOS
docker compose exec kali-custom adb version
docker compose exec kali-custom ideviceinfo --help
docker compose exec kali-custom apktool --version
docker compose exec kali-custom objection --help

# Automatización de escaneo OpenVAS desde Kali con gvm-tools
docker compose exec kali-custom gvm-cli --gmp-username admin --gmp-password admin tls --hostname openvas -c "<get_version/>"
```

---

## 📌 Guías y Referencia

Para instrucciones de delegación, reglas de integración y manuales detallados de cada herramienta, consulta **[AGENTS.md](file:///home/edison/kali/kali-docker-pentest-lab/AGENTS.md)**.
