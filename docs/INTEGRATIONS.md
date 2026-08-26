# Multi-Harness Integrations Guide

Official compatibility guide for consuming this repository's agent system
(`.agents/`) from AI coding harnesses. Verified against vendor documentation as
of **2026-08-25**.

---

## Design principle

`.agents/` is the **single source of truth**. No symlinks, no generated copies.
Every harness consumes the canonical files through its native mechanism or,
when discovery is not available, through a thin orientation file that points to
them. Content is edited exactly once.

```
.agents/agents/<name>.md        ← canonical subagent prompts (flat format)
.agents/skills/<name>/SKILL.md  ← canonical skill manuals (Agent Skills format)
AGENTS.md                       ← master instructions (native for Codex/Antigravity/OpenCode)
CLAUDE.md                       ← only bridge file: @AGENTS.md import + delegation registry
opencode.json                   ← OpenCode wiring (references canonical files)
```

---

## Compatibility matrix

| Component | OpenCode | Antigravity (IDE + `agy` CLI) | OpenAI Codex CLI | Claude Code |
|---|---|---|---|---|
| Instructions | `opencode.json` → `instructions` | Native since v1.20.3 | Native (standard creator) | `CLAUDE.md` `@AGENTS.md` import |
| Skills | Auto-discovered from `.agents/skills/` | Auto-discovered from `.agents/skills/` | Auto-discovered (same layout) | Read on demand via registry |
| Rules | Loaded via `instructions` glob in `opencode.json` | Auto-discovered from `.agents/rules/` (native dir) | Read on demand via AGENTS.md orientation | Read on demand via CLAUDE.md registry |
| Subagents | `opencode.json` `{file:...}` refs | Auto-discovered flat `.agents/agents/*.md` (`agy --agent <name>`) | Registry pattern (shared) | Registry pattern (CLAUDE.md) |

---

## Rules subsystem (`.agents/rules/*.md`)

Six conditional domain constraints that complement (never duplicate) the
AGENTS.md constitution and the skills manuals:

| Rule | Trigger (`globs:`) |
|---|---|
| `dockerfile.md` | `Dockerfile` |
| `docker-compose.md` | `docker-compose.yml` |
| `shell-scripts.md` | `scripts/**/*.sh` |
| `agents-wiring.md` | `.agents/**/*.md` |
| `docs-style.md` | root/docs/reports markdown |
| `git-discipline.md` | description-triggered (no globs by design) |
| `mcp-wiring.md` | `.mcp.json`, `.agents/mcp_config.json`, `.codex/config.toml` |
| `purple-loop.md` | `scenarios/*.yaml`, `scripts/purple-smoke.sh`, `reports/findings/*.json` |
| `sentinel-wiring.md` | `scripts/sentinel-*.sh`, `.env.example` |

Per-harness behavior:

- **Antigravity**: native workspace-rules directory; consumes files automatically (12K char limit per rule — enforced by `make check-agents`).
- **OpenCode**: injected into every session context through the `instructions` glob `.agents/rules/*.md` in `opencode.json`.
- **Claude Code / Codex**: no native consumption of this path; both use the read-on-demand registries (CLAUDE.md table / AGENTS.md matrix). The frontmatter `globs:` line doubles as explicit trigger metadata for these readers.

Content boundary: rules contain ONLY domain constraints not present elsewhere;
universal guardrails remain exclusively in AGENTS.md.

---

## MCP subsystem (Model Context Protocol)

Security tool servers run containerized under the compose profile `mcp`
(on-demand: `make mcp-up`), exposing SSE on `127.0.0.1:8001–8005`. The canonical
registry lives in [`docs/MCP.md`](MCP.md); `make check-mcp` enforces consistency.

| Harness | Config file | Off-state behavior |
|---|---|---|
| OpenCode | `opencode.json` → `mcp.*` (`enabled:false`) | Fully off until user enables |
| Claude Code | `.mcp.json` (project scope) | Unreachable = inert; one-time approval prompt per server on first session |
| Antigravity | `.agents/mcp_config.json` | Unreachable = inert |
| Codex | `.codex/config.toml` → `[mcp_servers.*]` | Loaded only when repo trusted; unreachable = inert |

Verification per harness once active: `/mcp` (Claude Code), `opencode mcp list`,
`agy` MCP panel, `codex status`.

---

## Per-harness setup & verification

### OpenCode

- **Wiring**: `opencode.json` declares `instructions: ["AGENTS.md"]` and 8 agents referencing `{file:.agents/agents/<name>.md}`. Skills are discovered natively — OpenCode scans `.agents/skills/*/SKILL.md` among its documented locations ([docs.opencode.ai/docs/skills](https://opencode.ai/docs/skills/)).
- **Verify**: start `opencode` in the repo root; check `<available_skills>` lists the 8 skills; confirm subagent roster shows the 8 specialists.
- Frontmatter contract: skill `name` must equal the directory name and match `^[a-z0-9]+(-[a-z0-9]+)*$`.

### Google Antigravity (IDE + `agy` CLI)

- **Wiring**: zero config. Antigravity reads root `AGENTS.md` natively (since v1.20.3), discovers workspace skills at `.agents/skills/<name>/SKILL.md`, and Custom Agents as flat markdown files under `.agents/agents/` ([antigravity.google/docs/rules-workflows](https://antigravity.google/docs/rules-workflows), [blog: Introducing Custom Agents](https://antigravity.google/blog/introducing-custom-agents)).
- **Usage**: launch a specialist with `agy --agent nmap-scanner`; list them with `agy agents`.
- Our flat `<name>.md` layout was chosen precisely because it is Antigravity's native Custom Agent format.

### OpenAI Codex CLI

- **Wiring**: zero config for instructions and skills. Codex concatenates root `AGENTS.md` into every session context (it pioneered the AGENTS.md standard) and discovers project skills from repo directories toward the CWD using the same SKILL.md format ([developers.openai.com/codex](https://developers.openai.com/codex/cli), community-verified layout `.agents/skills/`).
- **Subagents**: Codex uses its own TOML format (`.codex/agents/*.toml`). To stay duplication-free we deliberately do NOT maintain TOML copies; Codex delegates through the same read-based registry defined in AGENTS.md (§ Multi-Harness Compatibility).
- **Constraints** (documented, no action needed):
  - Instruction chain limit: 32 KiB default (`project_doc_max_bytes`) — our AGENTS.md ≈ 7 KB.
  - Project layers load only when the repository is marked trusted; untrusted repos skip `.codex/` layers entirely.
- **Verify**: `codex status`; then ask *"Summarize the current instructions"* — the answer must reflect AGENTS.md guardrails.

### Claude Code

- **Wiring**: single bridge file `CLAUDE.md`. First line imports the master doc (`@AGENTS.md`, Anthropic's officially documented interop pattern); a delegation registry maps each domain to its prompt file and skill manual. No `.claude/` directory, no symlinks ([code.claude.com/docs/en/memory](https://code.claude.com/docs/en/memory), [/docs/en/sub-agents](https://code.claude.com/docs/en/sub-agents)).
- **Behavior**: first session triggers a one-time approval prompt for the external `@AGENTS.md` import.
- **Delegation**: main session reads `.agents/agents/<domain>.md`, spawns Task with that content, subagent reads the linked SKILL.md before acting.

---

## Shared delegation pattern (Claude Code & Codex)

```text
1. Task matches a specialized domain (e.g., "run an Nmap scan").
2. Read .agents/agents/nmap-scanner.md → adopt role.
3. Read .agents/skills/nmap-scanner/SKILL.md → follow operational manual.
4. Execute task under AGENTS.md guardrails (project scope, make targets).
```

This costs one file-read per invocation and buys: zero drift, zero duplicates,
zero OS-specific breakage.

---

## Validation

Run anytime:

```bash
make check-agents   # 64 checks: frontmatter, name==file/dir, prompt→skill links,
                    # opencode.json refs, CLAUDE.md registry paths
```

## Roadmap (optional, out of scope)

- Codex native routing: generate 8 thin `.codex/agents/<name>.toml` stubs whose
  `developer_instructions` say *"Read .agents/agents/<name>.md and follow it"* —
  enables spawn-by-name without duplicating content. Only if native subagent UX
  becomes necessary.

---

## Sources consulted (2026-08-25)

| Vendor | Source |
|---|---|
| OpenCode | docs.opencode.ai — Agent Skills (updated 2026-08-25); /docs/rules |
| Antigravity | antigravity.google/docs/rules-workflows; blog Introducing Custom Agents (2026-08-12); agy CLI reference v1.1.x |
| OpenAI Codex | developers.openai.com/codex/guides/agents-md; /codex/subagents; /codex/config-reference (32 KiB limit) |
| Anthropic Claude Code | code.claude.com/docs/en/memory (@import pattern); /docs/en/sub-agents (frontmatter schema) |
