#!/usr/bin/env bash
# Capa determinista del loop púrpura (INFRA-01): conectividad y salud sin IA.
# Uso: ./scripts/purple-smoke.sh   (invocado por: make purple-quick / purple-test)
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
FAILS=0
CHECKS=()

check() { # $1 nombre, $2 comando
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then
    CHECKS+=("{\"name\":\"$name\",\"ok\":true}")
    echo "[ok]    $name"
  else
    CHECKS+=("{\"name\":\"$name\",\"ok\":false}")
    echo "[FALLO] $name"
    FAILS=$((FAILS+1))
  fi
}

container_healthy() {
  [ "$(docker inspect -f '{{.State.Health.Status}}' "$1" 2>/dev/null)" = "healthy" ]
}

container_running() {
  [ "$(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null)" = "true" ]
}

mcp_sse_up() {
  local code
  code=$(curl -s -m 3 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$1/sse" 2>/dev/null)
  [ -n "$code" ] && [ "$code" != "000" ]
}

# Reintenta hasta N segundos: los MCP python instalan deps en cada arranque
wait_for() { # $1 nombre, $2 timeout_s, $3 funcion, $4... args
  local name="$1" timeout="$2"; shift 2
  local waited=0
  while ! "$@" >/dev/null 2>&1; do
    sleep 5; waited=$((waited+5))
    [ "$waited" -ge "$timeout" ] && return 1
  done
  echo "        (${name} listo tras ${waited}s)"
  return 0
}

echo "== PURPLE SMOKE (INFRA-01) =="

check "contenedor kali healthy"            container_healthy kali_custom_environment
# juice-shop es imagen distroless (sin shell ni healthcheck interno posible):
# su señal de vida canónica es la sonda HTTP externa de más abajo.
check "contenedor juice-shop running"      container_running target_juiceshop
check "contenedor dvwa healthy"            container_healthy target_dvwa
check "contenedor dvwa-db healthy"         container_healthy target_dvwa_db

check "kali → juice-shop HTTP"             wait_for "juice-shop" 90 docker compose exec -T kali-custom curl -sf -m 5 http://juice-shop:3000/
check "kali → dvwa login.php HTTP"         docker compose exec -T kali-custom curl -sf -m 5 http://dvwa/login.php

if [ "${PURPLE_REQUIRE_MCP:-0}" = "1" ]; then
  for port in 8001 8002 8005; do
    check "MCP SSE :$port responde"          wait_for "mcp:$port" 120 mcp_sse_up "$port"
  done
else
  echo "[info]   MCP runtime omitido (PURPLE_REQUIRE_MCP=1 para exigirlo) — el suite agéntico corre por CLI"
fi

check "OpenVAS GMP :9392 alcanzable"       bash -c 'echo > /dev/tcp/127.0.0.1/9392'

SUMMARY=$(printf '%s\n' "${CHECKS[@]}" | paste -sd, -)
echo "{\"suite\":\"INFRA-01\",\"fails\":$FAILS,\"checks\":[$SUMMARY]}"

if [ "$FAILS" -gt 0 ]; then
  echo "RESULTADO: $FAILS fallos — corregir antes de la capa agéntica" >&2
  exit 1
fi
echo "RESULTADO: campo de batalla íntegro (${#CHECKS[@]} verificaciones)"
