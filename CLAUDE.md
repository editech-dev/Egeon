@AGENTS.md

## Claude Code Integration Notes

Claude Code does not auto-discover the `.agents/` directory. The sections below
bridge that gap without duplicating any content — everything lives in AGENTS.md,
`.agents/agents/*.md` and `.agents/skills/*/SKILL.md`.

### Delegation registry

When a task matches a specialized domain, delegate via the Task tool
(subagent_type: `general-purpose`) using this procedure:

1. Read the domain prompt file listed below.
2. Spawn the Task with that file's full content as the prompt, plus the user's task.
3. Instruct the subagent to first read its linked SKILL.md (relative path inside each prompt).

| Domain | Prompt file | Skill manual |
|---|---|---|
| Container hardening / CIS | `.agents/agents/container-hardening-auditor.md` | `.agents/skills/container-hardening-auditor/SKILL.md` |
| SAST/SCA/SBOM/CI | `.agents/agents/cicd-sast-sca-auditor.md` | `.agents/skills/cicd-sast-sca-auditor/SKILL.md` |
| CVSS/EPSS/KEV triage | `.agents/agents/vulnerability-triage-manager.md` | `.agents/skills/vulnerability-triage-manager/SKILL.md` |
| Log analysis / SIEM | `.agents/agents/siem-log-analyzer.md` | `.agents/skills/siem-log-analyzer/SKILL.md` |
| OpenVAS/Greenbone scans | `.agents/agents/openvas-scanner-manager.md` | `.agents/skills/openvas-scanner-manager/SKILL.md` |
| Nmap recon/NSE | `.agents/agents/nmap-scanner.md` | `.agents/skills/nmap-scanner/SKILL.md` |
| Metasploit exploitation | `.agents/agents/metasploit-exploiter.md` | `.agents/skills/metasploit-framework/SKILL.md` |
| Atomic git commits | `.agents/agents/git-manager.md` | `.agents/skills/git-manager/SKILL.md` |
| Web app scanning (nuclei/sqlmap/ffuf/Burp) | `.agents/agents/web-app-scanner.md` | `.agents/skills/web-app-scanner/SKILL.md` |
| Purple scenario execution (attack+defense vs targets) | `.agents/agents/purple-team-operator.md` | `.agents/skills/purple-team-operator/SKILL.md` |
| Standard pentest report writing | `.agents/agents/report-author.md` | `.agents/skills/report-author/SKILL.md` |

For simple or single-domain questions, answer directly after reading the
relevant files yourself instead of spawning a subagent.

### Conditional rules registry

Domain rules live once in `.agents/rules/*.md`. When a task edits files matching
a rule's `globs:`, read that rule first and treat it as binding:

| Rule | Applies when touching |
|---|---|
| `.agents/rules/dockerfile.md` | `Dockerfile` |
| `.agents/rules/docker-compose.md` | `docker-compose.yml` |
| `.agents/rules/shell-scripts.md` | `scripts/**/*.sh` |
| `.agents/rules/agents-wiring.md` | anything under `.agents/**` |
| `.agents/rules/docs-style.md` | root/docs/reports markdown |
| `.agents/rules/git-discipline.md` | any commit work (description-triggered) |
| `.agents/rules/mcp-wiring.md` | `.mcp.json`, `.agents/mcp_config.json`, `.codex/config.toml` |
| `.agents/rules/purple-loop.md` | `scenarios/*.yaml`, `scripts/purple-smoke.sh`, `reports/findings/*.json` |
| `.agents/rules/sentinel-wiring.md` | `scripts/sentinel-*.sh`, `.env.example` |

### Operational reminders

- All guardrails, canonical commands (`make ...`), and disk hygiene policies are
  defined in AGENTS.md above and are binding in Claude Code sessions too.
- Validate changes with `make lint && make smoke-test`; verify agent wiring with
  `make check-agents`.
