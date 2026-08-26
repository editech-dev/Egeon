#!/usr/bin/env bash
# Notificación Sentinel vía webhook genérico (Slack/Teams/Discord/ntfy compatibles).
# Envía SOLO el resumen mínimo — jamás código ni evidencia cruda. No toca git.
# Uso: ./scripts/sentinel-notify.sh --run-date YYYY-MM-DD --auth <id>
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
source .env 2>/dev/null || true

[ $# -ge 4 ] || { echo "Uso: $0 --run-date <fecha> --auth <id>" >&2; exit 2; }
RUN_DATE="$2"; AUTH_ID="$4"
MIN_SEV="${SENTINEL_MIN_SEVERITY:-high}"
[ -n "${SENTINEL_WEBHOOK_URL:-}" ] || { echo "[aviso] SENTINEL_WEBHOOK_URL no configurada en .env — nada que notificar"; exit 0; }

THRESHOLD=$(case "$MIN_SEV" in critical) echo 9;; high) echo 7;; medium) echo 4;; *) echo 7;; esac)

# Agrega hallazgos nuevos de la corrida (>= umbral) desde los JSON emitidos
python3 - "$RUN_DATE" "$THRESHOLD" "$AUTH_ID" <<'EOF' > /tmp/opencode/sentinel-msg.$$.txt
import json, glob, sys, os
run_date, threshold, auth = sys.argv[1], float(sys.argv[2]), sys.argv[3]
finds = []
for f in sorted(glob.glob("reports/findings/sentinel/HALL-SNT-*.json")):
    d = json.load(open(f))
    if d.get("cvss_score", 0) >= threshold:
        finds.append(f"• [{d['severity'].upper()}] {d['title'][:80]} → {d['affected_asset']} ({f.rsplit('/',1)[-1]})")
msg = f"🛡️ Sentinel {run_date} (auth {auth})\n"
if finds:
    msg += f"{len(finds)} hallazgo(s) ≥ {threshold}:\n" + "\n".join(finds[:20])
else:
    msg += "Sin hallazgos nuevos por encima del umbral."
print(msg)
EOF

MSG=$(cat /tmp/opencode/sentinel-msg.$$.txt); rm -f /tmp/opencode/sentinel-msg.$$.txt

HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' -X POST \
  -H 'Content-Type: application/json' \
  -d "{\"text\": $(python3 -c "import json,sys;print(json.dumps(sys.argv[1]))" "$MSG"), \"content\": $(python3 -c "import json,sys;print(json.dumps(sys.argv[1]))" "$MSG")}" \
  "${SENTINEL_WEBHOOK_URL}" -m 15)

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "204" ]; then
  echo "[ok] notificación enviada (${HTTP_CODE})"
else
  echo "[aviso] webhook respondió ${HTTP_CODE} — revisa SENTINEL_WEBHOOK_URL" >&2
  exit 1
fi
