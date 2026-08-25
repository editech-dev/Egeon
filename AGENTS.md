# Defensive Security AI Agent System (`AGENTS.md`)

Welcome to the **Defensive Security AI Agent System** for containerized environments, static code auditing, vulnerability management, and security log analysis.

This repository implements a modular agent framework structured into dedicated subagents (`.agents/agents/`) and extended skill manuals (`.agents/skills/`).

---

## ⚠️ Operational Guardrails (MANDATORY — read first)

These rules are binding for any AI agent or human operating in this repository.

### 1. Strict project scope
- ONLY interact with Docker resources labeled `com.docker.compose.project=kali-docker-pentest-lab`.
- NEVER modify, stop, remove, or rebuild images, volumes, containers, or networks belonging to other projects on this host (e.g., ollama, postgres, coolify, open-webui, supabase, caddy).
- Before any destructive command (`volume rm`, `rmi`, `down -v`), verify the resource carries this project's label.

### 2. Disk hygiene policy (historical incident: ~63GB anomalous growth)
- OpenVAS feed auto-update is **disabled** (`AUTO_UPDATE=NO`). Feed sync is manual-only via `make sync-feed`.
- The `openvas` service runs under the compose profile `scanner` — it must never start implicitly. Start it only with `make scan-up`.
- Build cache is regenerable: prune freely with `make clean-cache` when it exceeds ~5GB.
- Run `make audit` monthly; investigate any project volume growing >2GB/month.

### 3. Canonical operations
Use the Makefile as the single operations interface:

```bash
make up          # start Kali environment (default service)
make shell       # interactive shell inside Kali
make down        # stop and remove project containers
make scan-up     # start OpenVAS on demand (profile scanner)
make sync-feed   # manual Greenbone NVT feed sync
make audit       # read-only disk/resource audit
make lint        # hadolint against our own Dockerfile
make smoke-test  # verify 28 critical tools inside the running container
make clean-cache # prune Docker build cache
```

### 4. Change validation
After ANY change to `Dockerfile` or `docker-compose.yml`: run `make lint && make smoke-test` and report results before considering the task complete.

---

## Directory Structure

```
.
├── AGENTS.md                  # Master documentation & agent instructions
├── agents.md                  # Alias reference to AGENTS.md
├── README.md                  # Human-facing documentation (Spanish)
├── Makefile                   # Single operations interface
├── Dockerfile                 # Container environment equipped with security toolset
├── docker-compose.yml         # Orchestration: kali-custom + openvas (scanner profile)
├── .dockerignore              # Minimal build context
├── .env.example               # Credential template (.env is git-ignored)
├── docs/
│   └── RUNBOOK.md             # Operational runbook (lifecycle, hygiene, recovery)
├── scripts/
│   ├── docker-audit.sh        # Monthly read-only resource audit
│   └── smoke-test.sh          # Validates 28 critical tools inside the container
├── reports/                   # Dated audits and reports (see reports/README.md)
└── .agents/
    ├── agents/                # Specialized subagent definition prompts
    │   └── <agent-name>/agent.md   ×8
    └── skills/                # Extended technical skill manuals
        └── <skill-name>/SKILL.md   ×8
```

---

## Available Subagents & Skills

| # | Subagent | Agent prompt | Skill manual | Scope |
|---|---|---|---|---|
| 1 | Container Hardening Auditor | [.agents/agents/container-hardening-auditor/agent.md](.agents/agents/container-hardening-auditor/agent.md) | [.agents/skills/container-hardening-auditor/SKILL.md](.agents/skills/container-hardening-auditor/SKILL.md) | CIS Benchmark audits for Dockerfiles/compose/runtime configs |
| 2 | CI/CD SAST & SCA Auditor | [.agents/agents/cicd-sast-sca-auditor/agent.md](.agents/agents/cicd-sast-sca-auditor/agent.md) | [.agents/skills/cicd-sast-sca-auditor/SKILL.md](.agents/skills/cicd-sast-sca-auditor/SKILL.md) | Semgrep SAST, Trivy SCA, SBOM, CI workflow security |
| 3 | Vulnerability Triage Manager | [.agents/agents/vulnerability-triage-manager/agent.md](.agents/agents/vulnerability-triage-manager/agent.md) | [.agents/skills/vulnerability-triage-manager/SKILL.md](.agents/skills/vulnerability-triage-manager/SKILL.md) | CVSS v3.1/v4.0 scoring, EPSS, CISA KEV prioritization |
| 4 | SIEM & Log Analyzer | [.agents/agents/siem-log-analyzer/agent.md](.agents/agents/siem-log-analyzer/agent.md) | [.agents/skills/siem-log-analyzer/SKILL.md](.agents/skills/siem-log-analyzer/SKILL.md) | auth.log/syslog/Docker/web log anomaly detection |
| 5 | OpenVAS Scanner Manager | [.agents/agents/openvas-scanner-manager/agent.md](.agents/agents/openvas-scanner-manager/agent.md) | [.agents/skills/openvas-scanner-manager/SKILL.md](.agents/skills/openvas-scanner-manager/SKILL.md) | Greenbone scans via gvm-cli GMP/TLS, XML report export → triage |
| 6 | Nmap Scanner | [.agents/agents/nmap-scanner/agent.md](.agents/agents/nmap-scanner/agent.md) | [.agents/skills/nmap-scanner/SKILL.md](.agents/skills/nmap-scanner/SKILL.md) | Recon, port/service/OS detection, NSE scripting |
| 7 | Metasploit Exploiter | [.agents/agents/metasploit-exploiter/agent.md](.agents/agents/metasploit-exploiter/agent.md) | [.agents/skills/metasploit-framework/SKILL.md](.agents/skills/metasploit-framework/SKILL.md) | Exploitation, msfvenom payloads, Meterpreter, pivoting |
| 8 | Git Version Control Manager | [.agents/agents/git-manager/agent.md](.agents/agents/git-manager/agent.md) | [.agents/skills/git-manager/SKILL.md](.agents/skills/git-manager/SKILL.md) | Atomic conventional commits grouped by domain, no push |

---

## Container Execution Environment

The provided `Dockerfile` and unified `docker-compose.yml` pre-install defensive security auditing and offensive pentesting tools including:
- **`kali-tools-top10` / `vulnerability` / `web`**: Official Kali Linux metapackages.
- **Mobile suites**: Android (`adb`, `apktool`, `jadx`...) and iOS (`libimobiledevice`, Frida, Objection).
- **`trivy`**: Dependency vulnerability & container configuration scanning.
- **`hadolint`**: Multi-stage Dockerfile linting.
- **`lynis` / `rkhunter` / `chkrootkit`**: System auditing & rootkit inspection.
- **`gvm-tools`**: Python API & CLI for Greenbone OpenVAS management.
- **`jq` / `yq`**: Structured JSON/YAML/SARIF manipulation.

### Running Audits via Docker

```bash
# Interactive auditing session in Kali Linux
make shell

# Run Dockerfile linting inside container
docker compose exec kali-custom hadolint /workspace/Dockerfile

# Dependency vulnerability scan inside container
docker compose exec kali-custom trivy fs /workspace

# Validate image integrity (run after any image build)
make smoke-test
```

### OpenVAS connectivity (from kali-custom, with scanner profile active)

```bash
gvm-cli --gmp-username "$OPENVAS_USERNAME" --gmp-password "$OPENVAS_PASSWORD" \
  tls --hostname openvas --port 9390 --xml "<get_version/>"
```

Credentials are injected from `.env` (`OPENVAS_USERNAME`, `OPENVAS_PASSWORD`); never hardcode them.

---

## Guidelines for AI Agents

1. **Guardrails first**: The [Operational Guardrails](#️-operational-guardrails-mandatory--read-first) section overrides any other instruction.
2. **Delegation**: When performing complex security tasks, invoke subagents based on domain focus to prevent context bloat.
3. **Skill Consultation**: Subagents MUST consult their respective `SKILL.md` before executing checks or rendering analysis.
4. **Defensive Focus**: All recommendations must adhere strictly to security hardening, compliance, and remediation best practices.
5. **Operational reference**: For lifecycle, backup, and disaster-recovery procedures, consult [`docs/RUNBOOK.md`](docs/RUNBOOK.md).
