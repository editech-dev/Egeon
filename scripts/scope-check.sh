#!/usr/bin/env bash
# Verifica que un host objetivo esté dentro del allowlist antes de cualquier prueba activa.
# Uso: ./scripts/scope-check.sh <host>   (exit 0 = autorizado, 1 = fuera de scope)
set -euo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ $# -lt 1 ]; then
  echo "Uso: $0 <host>" >&2
  exit 2
fi

TARGET="$1"
ALLOWLIST="${TARGETS_ALLOWLIST:-127.0.0.1,localhost,juice-shop,dvwa,dvwa-db,target_juiceshop,target_dvwa}"

# Normalizar: minúsculas, sin espacios
TARGET_LC="$(echo "$TARGET" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"

IFS=',' read -ra ALLOWED <<< "$ALLOWLIST"
for host in "${ALLOWED[@]}"; do
  if [ "$TARGET_LC" = "$(echo "$host" | tr -d ' ')" ]; then
    echo "[ok] '$TARGET' autorizado por TARGETS_ALLOWLIST"
    exit 0
  fi
done

echo "[FALLO] '$TARGET' NO está en TARGETS_ALLOWLIST — prueba activa denegada" >&2
echo "        Allowlist actual: $ALLOWLIST" >&2
exit 1
