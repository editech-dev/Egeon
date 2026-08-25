# Auditoría de Disco — kali-docker-pentest-lab

**Fecha:** 2026-08-25 | **Alcance:** Exclusivamente recursos con label `com.docker.compose.project=kali-docker-pentest-lab`

## Resultado: ~63GB liberados

| Métrica | Antes | Después | Liberado |
|---|---|---|---|
| Build cache | 28.61GB | **0B** | -28.61GB |
| Volúmenes locales | 96.57GB | 62.19GB | -34.38GB |
| Imágenes | 28.71GB | 28.71GB | intactas |

## Causa raíz del crecimiento anómalo de disco

1. `AUTO_UPDATE=YES` en el servicio OpenVAS + `restart: unless-stopped`:
   sincronización continua del feed Greenbone escribiendo en `openvas_data`
   hasta alcanzar **34.38GB** sin escaneos activos.
2. Capas de build acumuladas por reconstrucciones repetidas de la imagen
   kali (capa `apt-get install` = 8.41GB por build).

## Cambios aplicados

### docker-compose.yml
- `AUTO_UPDATE=YES` → `NO` (sincronización manual bajo demanda)
- Eliminado bind de `/run/docker.sock` (riesgo supply-chain + creación de recursos ocultos)
- Eliminados mounts anidados redundantes (`./reports`, `./evidence`, `./recon`, `./triage` ya viven dentro de `.:/workspace`)
- Imagen OpenVAS fijada por digest `sha256:7b337243...` (pulls reproducibles)
- Servicio `openvas` movido a perfil `scanner` → solo arranca con `docker compose --profile scanner up -d`
- Límites de log explícitos por servicio (10MB × 3)

### Prevención
- `.dockerignore`: excluye `.git/`, datos y evidencias del contexto de build
- `scripts/docker-audit.sh`: auditoría mensual solo-lectura con umbrales de alerta

## Operación posterior

```bash
# Levantar solo el entorno Kali (default)
docker compose up -d

# Levantar OpenVAS cuando se necesite escanear
docker compose --profile scanner up -d
# La primera vez re-sincroniza el feed NVT una única vez (~5-8GB, no recurrente)

# Sincronizar feed manualmente si hace falta
docker exec openvas_gvm greenbone-feed-sync

# Auditoría mensual
./scripts/docker-audit.sh
```

## Integridad de otros proyectos

Verificado post-limpieza: imágenes y volúmenes de ollama, postgres,
open-webui, coolify, caddy, supabase y portainer permanecen intactos.
Baseline completo pre-limpieza en `disk-baseline-2026-08-25.txt`.
