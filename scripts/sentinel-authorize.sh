#!/usr/bin/env bash
# Protocolo de autorización humana para operaciones Sentinel fuera del laboratorio.
# INFORMATIVO, no restrictivo: registra nombre completo y cargo del responsable,
# emite un registro append-only y guía al operador. Nunca elimina capacidades.
# Uso: ./scripts/sentinel-authorize.sh   (interactivo)
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
DIR="reports/authorizations"
mkdir -p "$DIR"

echo "== Registro de autorización humana (Sentinel) =="
echo "La herramienta no decide: el humano nombrado aquí responde."
echo ""

read -rp "Nombre completo del responsable: " FULL_NAME
read -rp "Cargo / posición: " ROLE
read -rp "Organización o cliente: " ORG
read -rp "Alcance autorizado exacto (CIDR/IPs, coma-separado): " SCOPE
read -rp "Ventana temporal (ej: 2026-08-26T00:00Z/2026-08-27T00:00Z): " WINDOW
TEST_TYPE=""
select TEST_TYPE in "remota" "autenticada" "explotación-staging"; do
  [ -n "$TEST_TYPE" ] && break
done

for var in "$FULL_NAME" "$ROLE" "$SCOPE" "$WINDOW" "$TEST_TYPE"; do
  if [ -z "$var" ]; then
    echo "[FALLO] Todos los campos son obligatorios para un registro válido." >&2
    exit 1
  fi
done

TS_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
SLUG="$(echo "$ORG$FULL_NAME" | tr '[:upper:] ' '--' | tr -cd 'a-zA-Z0-9-' | cut -c1-40)-$(date -u +%Y%m%d%H%M%S)"
FILE="$DIR/${SLUG}.json"

HASH_INPUT="${FULL_NAME}|${ROLE}|${ORG}|${SCOPE}|${WINDOW}|${TEST_TYPE}|${TS_UTC}"
FINGERPRINT="$(printf '%s' "$HASH_INPUT" | sha256sum | cut -d' ' -f1)"

cat > "$FILE" <<EOF
{
  "authorization_id": "${SLUG}",
  "full_name": "${FULL_NAME}",
  "role": "${ROLE}",
  "organization": "${ORG}",
  "authorized_scope": "${SCOPE}",
  "time_window": "${WINDOW}",
  "test_type": "${TEST_TYPE}",
  "issued_at_utc": "${TS_UTC}",
  "fingerprint_sha256": "${FINGERPRINT}",
  "note": "Registro informativo de responsabilidad humana. Append-only."
}
EOF

chmod 600 "$FILE"
echo ""
echo "[ok] Registro emitido: $FILE"
echo "     ID de autorización: ${SLUG}"
echo ""
echo "Uso posterior (capacidad plena, responsabilidad atribuida):"
echo "  ./scripts/sentinel-run.sh --auth ${SLUG}"
