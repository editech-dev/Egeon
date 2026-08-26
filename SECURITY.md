# Política de Seguridad y Contexto de Contenido

## Qué es este repositorio

Laboratorio de seguridad ofensiva/defensiva **auto-contenido y autorizado**: todos
los objetivos evaluados (`juice-shop`, `dvwa`) son aplicaciones **intencionalmente
vulnerables** desplegadas en una red Docker interna del propio laboratorio.
Ningún sistema de terceros fue —ni será— evaluado desde este código sin un registro
de autorización explícito (ver `reports/authorizations/`, fase Sentinel).

## Sobre los datos visibles en evidencias

| Dato | Naturaleza |
|---|---|
| IPs `10.0.x.x` | Direcciones efímeras de bridges Docker internos del lab. Sin relación con ninguna red real ni con infraestructura de terceros |
| Credenciales (`admin/password`, `msfrpc-lab`, `p@ssw0rd`) | Defaults públicos de las imágenes upstream y placeholders del laboratorio |
| Tokens de sesión | Redactados como `<redacted-session>` antes de la publicación |
| `RELAYHOST=172.16.10.1` | Valor ficticio por defecto de la imagen oficial immauss/openvas |

## Principio arquitectónico: ejecutar ≠ publicar

Toda ejecución automatizada del proyecto (loop púrpura, Sentinel) escribe
evidencia **exclusivamente en local**. Ningún script invoca `git push` ni commitea
por su cuenta: publicar es siempre un acto humano, manual y deliberado.

## Reportar un problema de seguridad en este repo

Si encuentras una vulnerabilidad en el propio código del laboratorio (scripts,
compose, wiring), abre un issue con detalle mínimo o contacta al mantenedor.
Ventana de respuesta objetivo: 7 días.

## Uso responsable

Las herramientas empaquetadas (nmap, Metasploit, sqlmap, nuclei, OpenVAS…) son
potentes. Úsalas únicamente contra sistemas propios o con autorización escrita.
El protocolo de autorización humana (fase Sentinel) existe precisamente para que
cada operación fuera del laboratorio quede atribuida a un responsable identificado.
