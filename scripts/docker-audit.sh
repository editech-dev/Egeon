#!/usr/bin/env bash
# Auditoría de recursos Docker - solo lectura, scope: kali-docker-pentest-lab
# Uso: ./scripts/docker-audit.sh  (ejecutar mensualmente)
set -euo pipefail

PROJECT="kali-docker-pentest-lab"

echo "=== $(date '+%Y-%m-%d %H:%M') | Auditoría Docker ==="
echo
echo "--- Disco host ---"
df -h /

echo
echo "--- Uso global Docker (referencia) ---"
docker system df

echo
echo "--- Volúmenes del proyecto (${PROJECT}) ---"
for v in $(docker volume ls -q --filter "label=com.docker.compose.project=${PROJECT}"); do
  size=$(sudo du -sh "/var/lib/docker/volumes/${v}/_data" 2>/dev/null | cut -f1 || echo "n/a(sin sudo)")
  printf '%-55s %s\n' "$v" "$size"
done

echo
echo "--- Imágenes del proyecto ---"
docker images --format '{{.Repository}}:{{.Tag}}\t{{.Size}}\t{{.CreatedSince}}' | grep -E "${PROJECT}|immauss/openvas" || true

echo
echo "--- Build cache (debe ser ~0 en reposo) ---"
docker builder du 2>/dev/null | tail -1 || true

echo
echo "--- Contenedores del proyecto (estado) ---"
docker ps -a --filter "label=com.docker.compose.project=${PROJECT}" --format 'table {{.Name}}\t{{.Status}}\t{{.Size}}' || echo "(ninguno)"

echo
echo "Umbrales de alerta sugeridos:"
echo "  * Volumen openvas_data > 10GB sin escaneos recientes -> revisar feed sync"
echo "  * Build cache > 5GB -> docker builder prune"
echo "  * Cualquier volumen del proyecto con crecimiento >2GB/mes -> investigar"
