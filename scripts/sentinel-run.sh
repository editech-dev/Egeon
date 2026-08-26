#!/usr/bin/env bash
# Sentinel: auditoría automatizada de vulnerabilidades contra alcance autorizado.
# Evidencia 100% LOCAL — este script JAMÁS ejecuta git add/commit/push.
# Uso: ./scripts/sentinel-run.sh --auth <authorization_id>
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
source .env 2>/dev/null || true

GMP="docker exec -u gvm openvas_gvm gvm-cli --gmp-username \$USERNAME --gmp-password \$PASSWORD socket --sockpath /run/gvmd/gvmd.sock"
EVID_DIR="reports/evidence/sentinel"
FIND_DIR="reports/findings/sentinel"
STATE="$FIND_DIR/state.json"
POLL_STEP=30
MAX_WAIT="${SENTINEL_MAX_WAIT:-3600}"

fail() { echo "[FALLO] $*" >&2; exit 1; }

# ---- Precondiciones ----
[ "$#" -ge 2 ] && [ "$1" = "--auth" ] || {
  echo "Uso: $0 --auth <authorization_id>"
  echo ""
  echo "Toda corrida fuera del laboratorio enlaza un registro de responsabilidad"
  echo "humana. Si aún no existe, genéralo (informativo, 1 minuto):"
  echo "  ./scripts/sentinel-authorize.sh"
  exit 2
}
AUTH_ID="$2"; shift 2
AUTH_FILE=$(find reports/authorizations -name "${AUTH_ID}.json" 2>/dev/null | head -1)
[ -n "$AUTH_FILE" ] || fail "Registro de autorización '$AUTH_ID' no encontrado. Genera uno: ./scripts/sentinel-authorize.sh"

[ -n "${SENTINEL_TARGETS:-}" ] || fail "SENTINEL_TARGETS vacío — configúralo en .env (ej: 192.168.1.0/24,10.0.0.5)"
docker inspect openvas_gvm >/dev/null 2>&1 || fail "openvas_gvm no existe. Ejecuta: make scan-up"

# Validar que el alcance autorizado cubra los objetivos (contención CIDR básica)
python3 - "$AUTH_FILE" "$SENTINEL_TARGETS" <<'EOF'
import json, sys, ipaddress
auth = json.load(open(sys.argv[1]))
scope = ipaddress.ip_network(auth["authorized_scope"].split(",")[0].strip(), strict=False)
for t in sys.argv[2].split(","):
    t = t.strip()
    net = ipaddress.ip_network(t, strict=False)
    if not net.subnet_of(scope):
        sys.exit(f"[FALLO] {t} no está cubierto por el alcance autorizado {auth['authorized_scope']}")
print("[ok] objetivos dentro del alcance autorizado")
EOF
[ $? -eq 0 ] || exit 1

echo "== SENTINEL — autorización ${AUTH_ID} =="

mkdir -p "$EVID_DIR" "$FIND_DIR"
RUN_DATE=$(date -u +%Y-%m-%d)
IFS=',' read -ra TARGETS <<< "$SENTINEL_TARGETS"
CONFIG_NAME="${SENTINEL_SCAN_CONFIG:-Full and fast}"

gmp_xml() { docker exec -u gvm openvas_gvm sh -c "gvm-cli --gmp-username \"\$USERNAME\" --gmp-password \"\$PASSWORD\" socket --sockpath /run/gvmd/gvmd.sock --xml \"$1\"" 2>/dev/null; }
extract() { printf '%s' "$1" | python3 -c "import sys,re; m=re.search(r'id=\"([^\"]+)\"',sys.stdin.read()); print(m.group(1) if m else '')"; }

wait_done() { # $1 task_id, $2 label
  waited=0
  while :; do
    ST=$(gmp_xml "<get_tasks task_id='$1'/>" | grep -oE 'status="[A-Za-z ]+"' | head -1 | cut -d'"' -f2)
    case "$ST" in
      Done|Stopped) echo "$ST"; return 0 ;;
    esac
    [ "$waited" -ge "$MAX_WAIT" ] && { echo "TIMEOUT"; return 1; }
    sleep "$POLL_STEP"; waited=$((waited+POLL_STEP))
    echo "        (${2}: ${ST:-...}, ${waited}s)" >&2
  done
}

NEW_FINDINGS=()

for TARGET_NET in "${TARGETS[@]}"; do
  TARGET_NET=$(echo "$TARGET_NET" | xargs)
  SAFE_TAG=$(echo "$TARGET_NET" | tr '/.' '--')
  OUT_DIR="$EVID_DIR/$RUN_DATE/$SAFE_TAG"
  mkdir -p "$OUT_DIR"
  echo "--- Objetivo: $TARGET_NET ---"

  # S5: credenciales autenticadas opcionales (SSH por clave / SMB por contraseña)
  CREDS_XML=""
  CRED_IDS=""
  attach_cred() { # $1 name $2 login $3 secret-xml $4 type-tag
    local RID RESP
    RID="snt-$(echo "$4$2$TARGET_NET" | sha256sum | cut -c1-10)"
    RESP=$(gmp_xml "<create_credential><name>$RID</name><login>$2</login>$3</create_credential>")
    local ID; ID=$(extract "$RESP"); [ -n "$ID" ] || { echo "[aviso] credencial $4 no creada"; return; }
    CRED_IDS="$CRED_IDS <credential id=\"$ID\"><type>$4</type></credential>"
  }
  if [ -n "${SENTINEL_SSH_USERNAME:-}" ]; then
    KEY_XML="<private_key>${SENTINEL_SSH_PRIVATE_KEY:-}</private_key>"
    attach_cred ssh-key "$SENTINEL_SSH_USERNAME" "$KEY_XML" ssh
  fi
  if [ -n "${SENTINEL_SMB_USERNAME:-}" ]; then
    PASS_XML="<password>${SENTINEL_SMB_PASSWORD:-}</password>"
    attach_cred smb "$SENTINEL_SMB_USERNAME" "$PASS_XMl" smb
  fi
  PORT_XML="<port_range>1-65535</port_range>"
  TGT_RESP=$(gmp_xml "<create_target><name>snt-tgt-${SAFE_TAG}-$(date +%s)</name><hosts>$TARGET_NET</hosts>${PORT_XML}${CREDS_XML}</create_target>")
  TGT_ID=$(extract "$TGT_RESP") || true
  if [ -z "$TGT_ID" ]; then # target duplicado: reutilizar existente
    TGT_ID=$(printf '%s' "$(gmp_xml "<get_targets filter='name~snt-tgt-${SAFE_TAG}'/>")" | python3 -c "import sys,re;m=re.findall(r'id=\"([a-f0-9-]+)\"',sys.stdin.read());print(m[-1] if m else '')")
  fi
  [ -n "$TGT_ID" ] || { echo "[FALLO] no se pudo crear target $TARGET_NET"; continue; }

  CFG_ID=$(printf '%s' "$(gmp_xml "<get_configs details='0'/>")" | python3 -c "
import sys,re
d=sys.stdin.read()
m=re.search(r'<config[^>]*id=\"([a-f0-9-]+)\"[^>]*>\s*<name>${CONFIG_NAME}</name>',d)
print(m.group(1) if m else re.findall(r'id=\"([a-f0-9-]+)\"',d)[0] if 'Full' in d else '')")
  [ -n "$CFG_ID" ] || { echo "[FALLO] config '${CONFIG_NAME}' no encontrada"; continue; }

  TASK_RESP=$(gmp_xml "<create_task><name>snt-scan-${SAFE_TAG}-$(date +%s)</name><target id='$TGT_ID'/><config id='$CFG_ID'/></create_task>")
  TASK_ID=$(extract "$TASK_RESP")
  [ -n "$TASK_ID" ] || { echo "[FALLO] create_task falló para $TARGET_NET"; continue; }

  gmp_xml "<start_task task_id='$TASK_ID'/>" >/dev/null
  END_ST=$(wait_done "$TASK_ID" "$TARGET_NET") || true
  echo "        estado final: ${END_ST:-desconocido}"

  REPORT_XML=$(gmp_xml "<get_reports task_id='$TASK_ID' details='1'/>")
  printf '%s' "$REPORT_XML" > "$OUT_DIR/report.xml"

  # Parseo de hallazgos >= medium + delta-dedup S3
  python3 - "$REPORT_XML" "$TARGET_NET" "$STATE" "$FIND_DIR" "$SAFE_TAG" "$AUTH_ID" <<'EOF'
import sys, json, os, re
xml, target, state_path, find_dir, tag, auth = sys.argv[1:7]
sev_name = lambda s: ("critical" if s>=9 else "high" if s>=7 else "medium" if s>=4 else "low" if s>0 else "info")
results = re.findall(r'<result[^>]*id="([^"]+)"[^>]*>(.*?)</result>', xml, re.S)
state = {"fingerprints": []}
if os.path.exists(state_path):
    try: state = json.load(open(state_path))
    except Exception: pass
known = set(state.get("fingerprints", []))
new = []
os.makedirs(find_dir, exist_ok=True)
count = len([r for r in results if float(re.search(r'<severity>([\d.]+)</severity>', r[1]).group(1)) >= 4]) if results else 0
seq = len([f for f in os.listdir(find_dir) if f.startswith("HALL-SNT")])
for rid, body in results:
    sev_m = re.search(r'<severity>([\d.]+)</severity>', body)
    if not sev_m or float(sev_m.group(1)) < 4: continue
    sev = float(sev_m.group(1))
    host = (re.search(r'<host>([^<]+)</host>', body) or [None,"?"])[1]
    name = (re.search(r'<name>([^<]+)</name>', body) or [None,"?"])[1]
    oid  = (re.search(r'<oid>([^<]+)</oid>', body) or re.search(r'<nvt[^>]*oid="([^"]+)"', body) or [None,"?"])[1]
    cve  = ",".join(re.findall(r'(CVE-\d{4}-\d{4,7})', body)) or None
    fp   = f"{host}|{oid}"
    if fp in known: continue
    known.add(fp); new.append(fp); seq += 1
    hall = {"id": f"HALL-SNT-{seq:03d}", "title": name[:110], "severity": sev_name(sev),
            "cvss_vector": None, "cvss_score": sev, "epss_score": None, "cisa_kev": False,
            "cve_ids": [cve] if cve and "," not in cve else ([] if not cve else cve.split(",")),
            "affected_asset": f"{host} ({target})", "description": name,
            "impact": "Ver detalle NVT en report.xml adjunto.", 
            "remediation": [{"action": "Seguir recomendación del NVT correspondiente en report.xml", "priority": "P1" if sev>=7 else "P2", "effort": "minor"}],
            "evidence": [{"type": "tool_output", "ref": f"{find_dir}/{tag}/report.xml".replace(find_dir,'reports/findings/sentinel')}],
            "source_tool": "OpenVAS sentinel", "scenario_id": "SNT-01",
            "detected_by_defense": None, "detection_evidence": None, "status": "open",
            "created_at": __import__('datetime').datetime.utcnow().isoformat()+"Z"}
    with open(f"{find_dir}/HALL-SNT-{seq:03d}.json","w") as fh: json.dump(hall, fh, indent=2, ensure_ascii=False)
state["fingerprints"] = sorted(known)
json.dump(state, open(state_path,"w"), indent=2)
print(json.dumps({"target": target, "total_medium_plus": count, "nuevos": len(new)}))
EOF
  NEW_FINDINGS+=("$SAFE_TAG")
done

echo ""
echo "[ok] corrida Sentinel completa — evidencia en $EVID_DIR/$RUN_DATE/"
echo "     Notificación (si procede): ./scripts/sentinel-notify.sh --run-date $RUN_DATE --auth $AUTH_ID"
