# Defensive Security AI Agent System (`AGENTS.md`)

Welcome to the **Defensive Security AI Agent System** for containerized environments, static code auditing, vulnerability management, and security log analysis.

This repository implements a modular agent framework structured into dedicated subagents (`.agents/agents/`) and extended skill manuals (`.agents/skills/`).

---

## Directory Structure

```
.
├── AGENTS.md                          # Master documentation & agent instructions
├── Dockerfile                         # Container environment equipped with security tools
├── docker-compose.yml                 # Orchestration setup for containerized auditing
├── docker-compose.openvas.yml         # OpenVAS / Greenbone scanner service stack
├── .gitignore                         # Configured to track .agents and ignore volume data
└── .agents/
    ├── agents/                        # Specialized subagent definition prompts
    │   ├── container-hardening-auditor/
    │   │   └── agent.md
    │   ├── cicd-sast-sca-auditor/
    │   │   └── agent.md
    │   ├── vulnerability-triage-manager/
    │   │   └── agent.md
    │   ├── siem-log-analyzer/
    │   │   └── agent.md
    │   ├── openvas-scanner-manager/
    │   │   └── agent.md
    │   ├── nmap-scanner/
    │   │   └── agent.md
    │   ├── metasploit-exploiter/
    │   │   └── agent.md
    │   └── git-manager/
    │       └── agent.md
    └── skills/                        # Extended technical skills and reference manuals
        ├── container-hardening-auditor/
        │   └── SKILL.md
        ├── cicd-sast-sca-auditor/
        │   └── SKILL.md
        ├── vulnerability-triage-manager/
        │   └── SKILL.md
        ├── siem-log-analyzer/
        │   └── SKILL.md
        ├── openvas-scanner-manager/
        │   └── SKILL.md
        ├── nmap-scanner/
        │   └── SKILL.md
        ├── metasploit-framework/
        │   └── SKILL.md
        └── git-manager/
            └── SKILL.md
```

---

## Available Subagents & Skills

### 1. Container Hardening Auditor
- **Subagent Path**: [.agents/agents/container-hardening-auditor/agent.md](file:///.agents/agents/container-hardening-auditor/agent.md)
- **Skill Path**: [.agents/skills/container-hardening-auditor/SKILL.md](file:///.agents/skills/container-hardening-auditor/SKILL.md)

### 2. CI/CD SAST & SCA Auditor
- **Subagent Path**: [.agents/agents/cicd-sast-sca-auditor/agent.md](file:///.agents/agents/cicd-sast-sca-auditor/agent.md)
- **Skill Path**: [.agents/skills/cicd-sast-sca-auditor/SKILL.md](file:///.agents/skills/cicd-sast-sca-auditor/SKILL.md)

### 3. Vulnerability Triage Manager
- **Subagent Path**: [.agents/agents/vulnerability-triage-manager/agent.md](file:///.agents/agents/vulnerability-triage-manager/agent.md)
- **Skill Path**: [.agents/skills/vulnerability-triage-manager/SKILL.md](file:///.agents/skills/vulnerability-triage-manager/SKILL.md)

### 4. SIEM & Security Log Analyzer
- **Subagent Path**: [.agents/agents/siem-log-analyzer/agent.md](file:///.agents/agents/siem-log-analyzer/agent.md)
- **Skill Path**: [.agents/skills/siem-log-analyzer/SKILL.md](file:///.agents/skills/siem-log-analyzer/SKILL.md)

### 5. OpenVAS Scanner Manager
- **Subagent Path**: [.agents/agents/openvas-scanner-manager/agent.md](file:///.agents/agents/openvas-scanner-manager/agent.md)
- **Skill Path**: [.agents/skills/openvas-scanner-manager/SKILL.md](file:///.agents/skills/openvas-scanner-manager/SKILL.md)
- **Scope**: Manages OpenVAS / Greenbone vulnerability scans via `gvm-cli`, exports XML findings, and routes CVE data to triage.

### 6. Nmap Scanner
- **Subagent Path**: [.agents/agents/nmap-scanner/agent.md](file:///.agents/agents/nmap-scanner/agent.md)
- **Skill Path**: [.agents/skills/nmap-scanner/SKILL.md](file:///.agents/skills/nmap-scanner/SKILL.md)
- **Scope**: Network reconnaissance, port scanning, service/OS detection, and NSE vulnerability scripting via Nmap. Discovers live hosts, enumerates services, and routes CVE findings to triage and exploitation agents.

### 7. Metasploit Exploiter
- **Subagent Path**: [.agents/agents/metasploit-exploiter/agent.md](file:///.agents/agents/metasploit-exploiter/agent.md)
- **Skill Path**: [.agents/skills/metasploit-framework/SKILL.md](file:///.agents/skills/metasploit-framework/SKILL.md)
- **Scope**: Vulnerability exploitation, payload generation with msfvenom, Meterpreter post-exploitation, session management, network pivoting, and evidence collection via Metasploit Framework RPC and CLI.

### 8. Git Version Control Manager
- **Subagent Path**: [.agents/agents/git-manager/agent.md](file:///.agents/agents/git-manager/agent.md)
- **Skill Path**: [.agents/skills/git-manager/SKILL.md](file:///.agents/skills/git-manager/SKILL.md)
- **Scope**: Manages local git repository state, creating clean, atomic commits grouped strictly by domain responsibility without remote pushing.


---

## Container Execution Environment

The provided `Dockerfile` and `docker-compose.yml` pre-install defensive security auditing tools including:
- **`trivy`**: Dependency vulnerability & container configuration scanning
- **`hadolint`**: Dockerfile linting and best practice verification
- **`lynis`**: Linux system auditing and compliance checking
- **`rkhunter` / `chkrootkit`**: Host rootkit inspection
- **`jq` / `yq`**: Log and structured JSON/YAML manipulation

The container also includes offensive security tools from `kali-linux-headless`:
- **`nmap`**: Network reconnaissance, port scanning, service/OS detection
- **`metasploit-framework`**: Exploitation, payload generation, post-exploitation
- **`python-nmap`**: Python wrapper for Nmap automation and XML parsing
- **`pymetasploit3`**: Python RPC client for Metasploit Framework

### Running Audits via Docker

```bash
# Build the container environment
docker-compose build

# Run an interactive auditing session
docker-compose run --rm kali-custom

# Run Dockerfile linting inside container
docker-compose run --rm kali-custom bring-up hadolint /workspace/Dockerfile

# Run dependency vulnerability scan inside container
docker-compose run --rm kali-custom trivy fs /workspace
```

---

## Guidelines for AI Agents

1. **Delegation**: When performing complex security tasks, invoke subagents based on domain focus to prevent context bloat.
2. **Skill Consultation**: Subagents MUST consult their respective `SKILL.md` before executing checks or rendering analysis.
3. **Defensive Focus**: All recommendations must adhere strictly to security hardening, compliance, and remediation best practices.
