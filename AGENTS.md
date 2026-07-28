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
├── .gitignore                         # Configured to track .agents and ignore volume data
└── .agents/
    ├── agents/                        # Specialized subagent definition prompts
    │   ├── container-hardening-auditor/
    │   │   └── agent.md
    │   ├── cicd-sast-sca-auditor/
    │   │   └── agent.md
    │   ├── vulnerability-triage-manager/
    │   │   └── agent.md
    │   └── siem-log-analyzer/
    │       └── agent.md
    └── skills/                        # Extended technical skills and reference manuals
        ├── container-hardening-auditor/
        │   └── SKILL.md
        ├── cicd-sast-sca-auditor/
        │   └── SKILL.md
        ├── vulnerability-triage-manager/
        │   └── SKILL.md
        └── siem-log-analyzer/
            └── SKILL.md
```

---

## Available Subagents & Skills

### 1. Container Hardening Auditor
- **Subagent Path**: [.agents/agents/container-hardening-auditor/agent.md](file:///.agents/agents/container-hardening-auditor/agent.md)
- **Skill Path**: [.agents/skills/container-hardening-auditor/SKILL.md](file:///.agents/skills/container-hardening-auditor/SKILL.md)
- **Scope**: Audits Dockerfiles, Docker Compose manifests, Linux capabilities, non-root user execution, and container isolation against CIS Docker Benchmarks.

### 2. CI/CD SAST & SCA Auditor
- **Subagent Path**: [.agents/agents/cicd-sast-sca-auditor/agent.md](file:///.agents/agents/cicd-sast-sca-auditor/agent.md)
- **Skill Path**: [.agents/skills/cicd-sast-sca-auditor/SKILL.md](file:///.agents/skills/cicd-sast-sca-auditor/SKILL.md)
- **Scope**: Performs Static Application Security Testing (SAST) with `semgrep`, Software Composition Analysis (SCA) with `trivy`, and GitHub Actions workflow security checks.

### 3. Vulnerability Triage Manager
- **Subagent Path**: [.agents/agents/vulnerability-triage-manager/agent.md](file:///.agents/agents/vulnerability-triage-manager/agent.md)
- **Skill Path**: [.agents/skills/vulnerability-triage-manager/SKILL.md](file:///.agents/skills/vulnerability-triage-manager/SKILL.md)
- **Scope**: Classifies and prioritizes vulnerability scan outputs (JSON/SARIF), maps CVSS v3.1/v4.0 scores, filters by CISA KEV / EPSS exploitability, and generates developer remediation roadmaps.

### 4. SIEM & Security Log Analyzer
- **Subagent Path**: [.agents/agents/siem-log-analyzer/agent.md](file:///.agents/agents/siem-log-analyzer/agent.md)
- **Skill Path**: [.agents/skills/siem-log-analyzer/SKILL.md](file:///.agents/skills/siem-log-analyzer/SKILL.md)
- **Scope**: Parses Linux `auth.log`, `syslog`, container logs, and web access logs to identify brute-force attacks, unauthorized privilege escalation, and anomaly patterns.

---

## Container Execution Environment

The provided `Dockerfile` and `docker-compose.yml` pre-install defensive security auditing tools including:
- **`trivy`**: Dependency vulnerability & container configuration scanning
- **`hadolint`**: Dockerfile linting and best practice verification
- **`lynis`**: Linux system auditing and compliance checking
- **`rkhunter` / `chkrootkit`**: Host rootkit inspection
- **`jq` / `yq`**: Log and structured JSON/YAML manipulation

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
