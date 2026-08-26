#!/usr/bin/env bash
# Valida la consistencia del wiring MCP entre los 4 harnesses.
# Uso: ./scripts/check-mcp.sh   (invocado por: make check-mcp)
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

errors=0; checks=0
fail() { echo "  [FALLO] $1"; errors=$((errors+1)); }
ok()   { echo "  [ok]    $1"; checks=$((checks+1)); }

# Registro canónico: servidor -> puerto (docs/MCP.md es la fuente de verdad)
declare -A PORTS=( [nmap]=8001 [metasploit]=8002 [openvas]=8003 [nuclei]=8004 [semgrep]=8005 )

echo "== Archivos de wiring presentes =="
for f in opencode.json .mcp.json .agents/mcp_config.json .codex/config.toml docs/MCP.md; do
  [ -f "$f" ] && ok "$f" || fail "falta $f"
done

echo "== Consistencia de servidores entre harnesses =="
ref_json=$(python3 - <<'EOF'
import json
d=json.load(open('.mcp.json'))['mcpServers']
for k,v in sorted(d.items()):
    print(f"{k}|{v.get('url','')}")
EOF
)
for f in .agents/mcp_config.json .codex/config.toml; do
  case "$f" in
    *.json)
      cur=$(python3 - <<EOF
import json
d=json.load(open('$f'))['mcpServers']
for k,v in sorted(d.items()):
    print(f"{k}|{v.get('url','')}")
EOF
)
      ;;
    *.toml)
      cur=$(python3 - <<EOF
import tomllib
d=tomllib.load(open('$f','rb')).get('mcp_servers',{})
for k,v in sorted(d.items()):
    print(f"{k}|{v.get('url','')}")
EOF
)
      ;;
  esac
  if [ "$cur" = "$ref_json" ]; then ok "$f coincide con .mcp.json"; else fail "$f difiere del registro (.mcp.json)"; fi
done

echo "== Puertos contra el catálogo canónico =="
while IFS='|' read -r name url; do
  expected="${PORTS[$name]:-}"
  if [ -z "$expected" ]; then fail "servidor '$name' no está en docs/MCP.md"; continue; fi
  case "$url" in
    http://127.0.0.1:$expected/*) ok "$name -> $url" ;;
    *) fail "$name URL/puerto incorrectos: $url (esperado 127.0.0.1:$expected)" ;;
  esac
done <<< "$ref_json"

echo "== OpenCode: estado apagado por defecto =="
off=$(python3 -c "
import json
m=json.load(open('opencode.json'))['mcp']
bad=[k for k,v in m.items() if v.get('enabled') is not False]
print('\n'.join(bad))")
if [ -z "$off" ]; then ok "todos enabled:false"; else fail "habilitados sin autorización: $off"; fi

echo "== Sin secretos embebidos =="
if grep -rqniE '(api[_-]?key|token|secret|password)[\"'"'"': ]+[A-Za-z0-9]{16}' .mcp.json .agents/mcp_config.json .codex/config.toml opencode.json 2>/dev/null; then
  fail "posible secreto embebido en configs MCP"
else
  ok "configs sin secretos literales"
fi

echo "== Perfil compose aislado =="
# Puertos activos en compose: nmap(8001), metasploit(8002), semgrep(8005).
# openvas(8003) Tier-2 upstream-broken (comentado); nuclei(8004) reservado.
if grep -q 'profiles: \["mcp"\]' docker-compose.yml && \
   grep -q '127\.0\.0\.1:8001' docker-compose.yml && \
   grep -q '127\.0\.0\.1:8002' docker-compose.yml && \
   grep -q '127\.0\.0\.1:8005' docker-compose.yml; then
  ok "perfil mcp presente con bindings activos en 127.0.0.1"
else
  fail "bindings MCP esperados ausentes en docker-compose.yml"
fi

echo ""
if [ "$errors" -gt 0 ]; then
  echo "RESULTADO: $errors fallos / $checks verificaciones OK" >&2
  exit 1
fi
echo "RESULTADO: wiring MCP íntegro ($checks verificaciones OK)"
