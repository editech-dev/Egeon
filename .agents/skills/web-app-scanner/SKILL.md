---
name: web-app-scanner
description: Operational manual for agentic web vulnerability assessment - nuclei, sqlmap, ffuf, Burp MCP integration, CLI fallbacks, and reporting workflow.
---

# Skill Manual: Web Application Scanner

## Overview & Scope

Covers the web-tier assessment stack of the lab: template-based scanning
(nuclei), content discovery (ffuf/feroxbuster), injection validation (sqlmap),
and proxy-driven analysis (Burp via official MCP). All activity assumes an
explicitly authorized scope.

---

## 1. Transport selection: MCP first, CLI fallback

| Capability | MCP tool path | Container CLI fallback (`make shell`) |
|---|---|---|
| Template scan | `mcp-nuclei` (:8004) → `do-nuclei` | `nuclei -u <url> -tags cve -severity medium,high,critical` |
| Content discovery | ffuf MCP / supergateway | `feroxbuster -u <url> -w <wordlist> --depth 2` |
| Injection | sqlmap MCP | `sqlmap -u "<url>" --batch --random-agent` |
| Proxy analysis | burp MCP (PortSwigger) | manual Burp on desktop |

Availability check: `make mcp-up && curl -s http://127.0.0.1:8004/sse | head -1`
(failing = use fallback column).

## 2. Nuclei playbook

```bash
# Severity-gated CVE sweep
nuclei -u https://target -t cves/ -severity medium,high,critical -o reports/nuclei-run.txt
# Technology-aware tags
nuclei -u https://target -tags wordpress,apache,tomcat
```

Preferred tags: `cve`, `exposure`, `misconfiguration`, `default-login`.
Never run `fuzz` tag templates against production scopes.

## 3. SQLMap guardrails

- Defaults only: `--batch --level=2 --risk=1`; escalate with explicit approval.
- Forbidden without sign-off: `--os-shell`, `--os-pwn`, `--file-read`, DROP/UPDATE tampering techniques.
- Always `-o` batch output into `reports/evidence-sqlmap/`.

## 4. FFUF/Feroxbuster conventions

- Wordlists: `/usr/share/seclists/Discovery/Web-Content/common.txt` first pass.
- Rate-limit: `-rate 100` (ffuf) / `-rate 150` (feroxbuster). No aggressive modes.

## 5. Burp MCP integration

Requires Burp Pro running with the official MCP extension loaded; then register
the endpoint per harness config (`docs/MCP.md`). Tool families: proxy history
query, active scan launch, issue export (JSON) for triage routing.

## 6. Reporting contract

Output file: `reports/YYYY-MM-DD-web-<host>.md` containing: scope statement,
method matrix (which transport ran what), findings table (URL — finding —
evidence ref — severity), and a `## Handoff` section listing raw CVE IDs for
vulnerability-triage-manager consumption.
