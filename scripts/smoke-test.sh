#!/usr/bin/env bash
# Smoke test: verifica que las herramientas del lab están presentes y ejecutables.
# Uso: ./scripts/smoke-test.sh [nombre_contenedor]
set -uo pipefail

CNAME="${1:-kali_custom_environment}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CNAME"; then
  echo "ERROR: el contenedor '$CNAME' no está corriendo. Ejecuta: make up" >&2
  exit 2
fi

TOOLS=(
  nmap msfconsole trivy hadolint lynis rkhunter chkrootkit
  adb fastboot apktool jadx apksigner objection
  ideviceinfo plistutil radare2 gvm-cli
  jq yq sqlmap hydra nikto feroxbuster john
  python3 pip3 git curl
)

pass=0; fail=0
printf '%-14s %s\n' "HERRAMIENTA" "ESTADO"
printf '%-14s %s\n' "-----------" "------"
for t in "${TOOLS[@]}"; do
  if docker exec "$CNAME" bash -lc "command -v '$t' >/dev/null 2>&1"; then
    printf '%-14s \033[32mOK\033[0m\n' "$t"
    pass=$((pass+1))
  else
    printf '%-14s \033[31mFALTA\033[0m\n' "$t"
    fail=$((fail+1))
  fi
done

echo ""
echo "Resultado: $pass OK / $fail faltantes de ${#TOOLS[@]}"
if [ "$fail" -gt 0 ]; then
  echo "ACCION: reconstruir imagen -> docker compose build --no-cache && make up" >&2
  exit 1
fi
echo "Smoke test completo: imagen íntegra."
