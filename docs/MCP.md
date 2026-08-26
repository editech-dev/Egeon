# MCP Servers Catalog (canonical registry)

Single source of truth for Model Context Protocol servers wired into this lab.
Every harness config (`opencode.json`, `.mcp.json`, `.agents/mcp_config.json`,
`.codex/config.toml`) must stay consistent with this table — enforced by
`make check-mcp`.

## Lifecycle (on-demand, Variante A)

```bash
make mcp-up      # docker compose --profile mcp up -d  (persist until mcp-down)
make mcp-down    # stop MCP containers
make check-mcp   # validate wiring consistency across the 4 harnesses
```

Containers bind exclusively to `127.0.0.1`. Nothing starts with `make up`.

## Registry

| Server | Port | Transport | Pairs with subagent | Implementation | Status |
|---|---|---|---|---|---|
| `nmap` | 8001 | SSE (supergateway) | nmap-scanner | `@ebowwa/mcp-nmap` in node:22 container (nmap installed at boot) | Wired, OFF |
| `metasploit` | 8002 | SSE (mcp-proxy) | metasploit-exploiter | `metasploit_mcp` (pip) → msfrpcd reusing lab kali image | Wired, OFF |
| `openvas` | 8003 | SSE (mcp-proxy) | openvas-scanner-manager | CyberSecAuto-Labs/OpenVAS-MCP via GMP → `openvas_gvm` (unix socket). Requires `make scan-up` first | **Tier-2 parked**: upstream SDK conflicts (mcp 1.x/2.x ResolutionImpossible); service commented out in compose; purple suite uses gvm-cli directly |
| `semgrep` | 8005 | SSE (mcp-proxy) | cicd-sast-sca-auditor | official `semgrep-mcp` (pip) | Wired, OFF |
| `nuclei` | 8004 | SSE (supergateway) | web-app-scanner | FuzzingLabs nuclei-mcp + nuclei binary | Tier-2: config reserved, service template pending first verification |
| `burp` | — | stdio→Burp Pro extension | web-app-scanner | PortSwigger official `mcp-server` | Catalog-only: requires Burp Pro running on a desktop |
| `shodan` | — | remote/API | recon (any agent) | community shodan MCP | Catalog-only: requires `SHODAN_API_KEY` |

Endpoint URL pattern consumed by all harnesses: `http://127.0.0.1:<port>/sse`

## Harness consumption matrix

| Harness | Config file | Format notes |
|---|---|---|
| OpenCode | `opencode.json` → `mcp.*` | `type:"remote"`, `enabled:false` = fully off |
| Claude Code | `.mcp.json` | No enable flag exists: unreachable server = inert tool set; first session shows one-time approval prompt per server |
| Antigravity | `.agents/mcp_config.json` | `{mcpServers:{...}}`; unreachable = inert |
| Codex | `.codex/config.toml` → `[mcp_servers.*]` | Loads only when repo is marked trusted; unreachable = inert |

## Security rules (see `.agents/rules/mcp-wiring.md`)

- Never hardcode secrets in any MCP config — use `${VAR}` / env expansion.
- Ports only on the reserved map above (8001–8005), always `127.0.0.1`.
- A server is activated ONLY after `make mcp-up` + prereq verified; harness-side activation is an explicit user decision per harness approval flow.

## Sources consulted (2026-08-25)

- CyberSecAuto-Labs/OpenVAS-MCP (Apache-2.0) — GMP bridge, local-first design
- PortSwigger/mcp-server — official Burp Suite MCP
- FuzzingLabs/mcp-security-hub — security MCP collection (36 servers)
- pentesting-cyber-mcp — 50+ security MCP wrappers (node)
- supergateway (stdio→SSE wrapper), mcp-proxy (python stdio→SSE)
