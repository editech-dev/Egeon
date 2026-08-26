# Baseline de digests de imágenes — 2026-08-25

Verificación de integridad para el arranque del subsistema púrpura.
Método: `docker buildx imagetools inspect <image>` (índice multi-arquitectura).

## Imágenes pinned

| Imagen | Digest (índice) | Rol | Verificado |
|---|---|---|---|
| `kalilinux/kali-rolling` | `sha256:ef7a551400b01dc501ff97f192c5b2b1ec629576dab5032822190cd2684ca4e1` | Base del atacante (Dockerfile) | ✅ |
| `bkimminich/juice-shop` | `sha256:73c53fbf442e8337b3ea3d98c7e8550308854701ebdfce4cc39768f36b75430e` | Objetivo web moderno (OWASP Top 10) | ✅ |
| `ghcr.io/digininja/dvwa` | `sha256:38d8f4894c9ec064e42e43eaf423d55ad09a7f59cada82414217113db6129c3e` | Objetivo web clásico (SQLi/XSS progresivo) | ✅ |
| `mariadb` (11.8) | `sha256:2439dcd7d14010ecd1ff7a4e1c5abe8e208c34fe35290744deeeaac3569043c3` | BD de DVWA | ✅ |

Preexistente:

| Imagen | Digest | Rol |
|---|---|---|
| `immauss/openvas` | `sha256:7b337243f175c79d2a3a9b9fbf182fbcd0052147e80578485b94d8aad21fded6` | Scanner defensivo |

## Validación funcional post-pin

```text
make targets-up
→ target_juiceshop  Up (healthy)   HTTP 200 en :3000
→ target_dvwa       Up (healthy)   HTTP 200 en /login.php (:8080)
→ target_dvwa_db    Up (healthy)
→ kali-custom       alcanza ambos objetivos por DNS de target-net
```

## Procedimiento de bump

1. `docker buildx imagetools inspect <imagen>:<tag>` → anotar nuevo digest aquí (append, no overwrite).
2. Actualizar pin en `docker-compose.targets.yml` / `Dockerfile`.
3. Ejecutar gates: `make lint && make smoke-test && make purple-quick`.
