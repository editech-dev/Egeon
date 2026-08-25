---
description: Invariants for MCP server configuration files and their lifecycle across harnesses.
globs: .mcp.json, .agents/mcp_config.json, .codex/config.toml
---

# MCP Wiring Rules

## Single catalog principle
- `docs/MCP.md` is the canonical registry: server names, ports (8001–8005), transport and status MUST match every harness config.
- Adding/renaming a server requires updating ALL of: docs/MCP.md, opencode.json, `.mcp.json`, `.agents/mcp_config.json`, `.codex/config.toml` in the same change.

## Lifecycle invariants
- MCP containers live under the compose profile `mcp` ONLY; they must never start with the default `docker compose up -d`.
- Ports bind exclusively to `127.0.0.1`. No `0.0.0.0` host bindings.
- OpenCode entries ship with `"enabled": false`; activation is an explicit user decision after `make check-mcp` passes.

## Secrets & safety
- Never hardcode credentials or API keys in any MCP config — use env expansion (`${VAR}` / `{env:VAR}`) sourced from `.env`.
- Threat-intel keys (`SHODAN_API_KEY`, ...) exist only as placeholders in `.env.example`.
- Never point an MCP server at targets outside the authorized engagement scope.

## Change gate
After ANY edit touching MCP wiring: run `make check-mcp` and ensure 100% pass before finishing.
