# Egeón — Defensive Security AI Agent System (`AGENTS.md`)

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
make up           # start Kali environment (default service)
make shell        # interactive shell inside Kali
make down         # stop and remove project containers
make scan-up      # start OpenVAS on demand (profile scanner)
make sync-feed    # manual Greenbone NVT feed sync
make audit        # read-only disk/resource audit
make lint         # hadolint against our own Dockerfile
make smoke-test   # verify 28 critical tools inside the running container
make targets-up   # vulnerable lab targets on demand (profile targets)
make purple-up    # full purple environment: kali+openvas+mcp+targets
make purple-quick # deterministic INFRA-01 gate before any agentic run
make check-agents # validate agents/skills/rules wiring
make check-mcp    # validate MCP wiring consistency
make mcp-up       # MCP servers on demand (profile mcp)
make clean-cache  # prune Docker build cache
```

Enterprise mode (requires human authorization registry — see docs/SENTINEL.md):
`make sentinel-authorize` · `make sentinel-run AUTH=<id>` · `make sentinel-notify`.

### 4. Change validation
After ANY change to `Dockerfile` or `docker-compose.yml`: run `make lint && make smoke-test` and report results before considering the task complete.

---

## Directory Structure

```
.
├── AGENTS.md                  # Master documentation & agent instructions (read natively by Codex & Antigravity)
├── agents.md                  # Alias reference to AGENTS.md
├── CLAUDE.md                  # Claude Code bridge: @AGENTS.md import + delegation registry (no duplication)
├── README.md                  # Human-facing documentation (Spanish)
├── Makefile                   # Single operations interface
├── Dockerfile                 # Container environment equipped with security toolset
├── docker-compose.yml         # Orchestration: kali-custom + openvas (scanner profile)
├── .dockerignore              # Minimal build context
├── .env.example               # Credential template (.env is git-ignored)
├── opencode.json              # OpenCode harness config (references canonical agent files)
├── .mcp.json                  # Claude Code project MCP servers (SSE, gated by compose profile)
├── docs/
│   ├── RUNBOOK.md             # Operational runbook (lifecycle, hygiene, recovery)
│   ├── INTEGRATIONS.md        # Multi-harness compatibility matrix & verification guide
│   ├── MCP.md                 # Canonical MCP server registry (ports, status, sources)
│   ├── SENTINEL.md            # Enterprise automated audit mode (authorization protocol)
│   └── WALKTHROUGH.md         # Purple loop end-to-end lifecycle guide
├── scripts/
│   ├── docker-audit.sh        # Monthly read-only resource audit
│   ├── smoke-test.sh          # Validates 28 critical tools inside the container
│   ├── check-agents.sh        # Validates agent/skill/rules wiring across harnesses
│   ├── check-mcp.sh           # Validates MCP wiring consistency across the 4 harnesses
│   ├── scope-check.sh         # TARGETS_ALLOWLIST enforcement gate
│   ├── purple-smoke.sh        # Deterministic INFRA-01 battlefield gate
│   └── sentinel-*.sh          # Enterprise audit: authorize/run/notify (local evidence only)
├── scenarios/                 # Versioned purple-team test catalog (*.yaml, executed by purple-team-operator)
├── reports/                   # Dated audits and reports (see reports/README.md)
└── .agents/                   # SINGLE SOURCE OF TRUTH for agents & skills
    ├── agents/                # Flat subagent prompts (<name>.md) ×11
    ├── skills/                # Extended technical skill manuals (<name>/SKILL.md) ×11
    └── rules/                 # Conditional domain constraints (<topic>.md) ×9, globs-triggered
```

---

## Multi-Harness Compatibility

This repository is a **single-source-of-truth** setup: agents and skills live only in `.agents/`. Each harness consumes them via its native mechanism — no symlinks, no duplicated content, cross-platform safe.

| Component | OpenCode | Antigravity (IDE + `agy` CLI) | OpenAI Codex CLI | Claude Code |
|---|---|---|---|---|
| Instructions | `opencode.json` → `instructions` | Native (`AGENTS.md`, v1.20.3+) | **Native** (Codex pioneered the standard) | `CLAUDE.md` imports `@AGENTS.md` |
| Skills `.agents/skills/*/SKILL.md` | Auto-discovered | Auto-discovered | Auto-discovered (same documented layout) | Read on demand via registry |
| Rules `.agents/rules/*.md` | Loaded via `instructions` glob | Auto-discovered (native rules dir) | Read on demand (shared registry in this file) | Read on demand (registry in CLAUDE.md) |
| MCP `.mcp.json` / `.agents/mcp_config.json` / `.codex/config.toml` / `opencode.json:mcp` | `mcp:` section (`enabled:false` gate) | Native project config | `[mcp_servers.*]` TOML (trust-gated) | Project scope file |
| Agents `.agents/agents/<name>.md` | `opencode.json` `{file:...}` refs | Auto-discovered flat files (`agy --agent <name>`) | Registry pattern (shared below) | Registry pattern (see CLAUDE.md) |

### Shared delegation pattern (Claude Code & Codex)

Harnesses without native discovery of this layout use the read-based registry:
when delegating a domain task, read `.agents/agents/<domain>.md`, adopt its role,
and pass its content as the subagent prompt; consult the linked SKILL.md before
executing domain checks.

### Harness-specific notes

- **OpenCode**: `opencode.json` wires instructions and the 8 agent prompts; skills are discovered natively from `.agents/skills/`.
- **Antigravity**: verify wiring with `agy agents`; launch a specialist with `agy --agent nmap-scanner`.
- **Codex**: instruction chain limit is 32 KiB by default (`project_doc_max_bytes`) — our AGENTS.md is ~7 KB. Project layers load only when the repo is trusted. Verify with `codex status`.
- **Claude Code**: see `CLAUDE.md`; the first external import triggers a one-time approval prompt.
- Full matrix, sources and verification commands: [`docs/INTEGRATIONS.md`](docs/INTEGRATIONS.md).

---

## Available Subagents & Skills

| # | Subagent | Agent prompt | Skill manual | Scope |
|---|---|---|---|---|
| 1 | Container Hardening Auditor | [.agents/agents/container-hardening-auditor.md](.agents/agents/container-hardening-auditor.md) | [.agents/skills/container-hardening-auditor/SKILL.md](.agents/skills/container-hardening-auditor/SKILL.md) | CIS Benchmark audits for Dockerfiles/compose/runtime configs |
| 2 | CI/CD SAST & SCA Auditor | [.agents/agents/cicd-sast-sca-auditor.md](.agents/agents/cicd-sast-sca-auditor.md) | [.agents/skills/cicd-sast-sca-auditor/SKILL.md](.agents/skills/cicd-sast-sca-auditor/SKILL.md) | Semgrep SAST, Trivy SCA, SBOM, CI workflow security |
| 3 | Vulnerability Triage Manager | [.agents/agents/vulnerability-triage-manager.md](.agents/agents/vulnerability-triage-manager.md) | [.agents/skills/vulnerability-triage-manager/SKILL.md](.agents/skills/vulnerability-triage-manager/SKILL.md) | CVSS v3.1/v4.0 scoring, EPSS, CISA KEV prioritization |
| 4 | SIEM & Log Analyzer | [.agents/agents/siem-log-analyzer.md](.agents/agents/siem-log-analyzer.md) | [.agents/skills/siem-log-analyzer/SKILL.md](.agents/skills/siem-log-analyzer/SKILL.md) | auth.log/syslog/Docker/web log anomaly detection |
| 5 | OpenVAS Scanner Manager | [.agents/agents/openvas-scanner-manager.md](.agents/agents/openvas-scanner-manager.md) | [.agents/skills/openvas-scanner-manager/SKILL.md](.agents/skills/openvas-scanner-manager/SKILL.md) | Greenbone scans via gvm-cli GMP/TLS, XML report export → triage |
| 6 | Nmap Scanner | [.agents/agents/nmap-scanner.md](.agents/agents/nmap-scanner.md) | [.agents/skills/nmap-scanner/SKILL.md](.agents/skills/nmap-scanner/SKILL.md) | Recon, port/service/OS detection, NSE scripting |
| 7 | Metasploit Exploiter | [.agents/agents/metasploit-exploiter.md](.agents/agents/metasploit-exploiter.md) | [.agents/skills/metasploit-framework/SKILL.md](.agents/skills/metasploit-framework/SKILL.md) | Exploitation, msfvenom payloads, Meterpreter, pivoting |
| 8 | Git Version Control Manager | [.agents/agents/git-manager.md](.agents/agents/git-manager.md) | [.agents/skills/git-manager/SKILL.md](.agents/skills/git-manager/SKILL.md) | Atomic conventional commits grouped by domain, no push |
| 9 | Web Application Scanner | [.agents/agents/web-app-scanner.md](.agents/agents/web-app-scanner.md) | [.agents/skills/web-app-scanner/SKILL.md](.agents/skills/web-app-scanner/SKILL.md) | Nuclei/sqlmap/ffuf/Burp web assessments via MCP tools or CLI fallbacks |
| 10 | Purple Team Operator | [.agents/agents/purple-team-operator.md](.agents/agents/purple-team-operator.md) | [.agents/skills/purple-team-operator/SKILL.md](.agents/skills/purple-team-operator/SKILL.md) | Executes versioned attack+defense scenario catalog against lab targets with PASS/FAIL evidence |
| 11 | Report Author | [.agents/agents/report-author.md](.agents/agents/report-author.md) | [.agents/skills/report-author/SKILL.md](.agents/skills/report-author/SKILL.md) | Standard Spanish pentest reports: findings → remediation guidance → SLA roadmap |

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
