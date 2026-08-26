# ============================================================
# kali-docker-pentest-lab — Interfaz única de operaciones
# Uso: make <target>  |  make help
# ============================================================

.DEFAULT_GOAL := help
COMPOSE        := docker compose
COMPOSE_TARGETS := $(COMPOSE) -f docker-compose.yml -f docker-compose.targets.yml
SCAN_SERVICE   := openvas
SCAN_CNAME     := openvas_gvm

.PHONY: help up down shell scan-up scan-down sync-feed audit lint smoke-test check-agents check-mcp mcp-up mcp-down targets-up targets-down purple-up purple-quick purple-test purple-down clean-cache status

help: ## Muestra los targets disponibles
	@echo "Uso: make <target>"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

up: ## Levanta el entorno Kali (servicio por defecto)
	$(COMPOSE) up -d

down: ## Detiene y elimina los contenedores del proyecto
	$(COMPOSE) down

shell: ## Abre shell interactivo en el entorno Kali
	$(COMPOSE) exec kali-custom /bin/bash

scan-up: ## Levanta OpenVAS bajo demanda (perfil scanner)
	$(COMPOSE) --profile scanner up -d $(SCAN_SERVICE)
	@echo "GUI disponible en https://localhost:9392"

scan-down: ## Detiene y elimina OpenVAS (el volumen persiste)
	$(COMPOSE) --profile scanner rm -sf $(SCAN_SERVICE)

sync-feed: ## Sincroniza manualmente el feed NVT de Greenbone (requiere scan-up)
	docker exec $(SCAN_CNAME) greenbone-feed-sync || echo "ERROR: OpenVAS no está levantado. Ejecuta: make scan-up"

audit: ## Ejecuta la auditoría mensual de recursos (solo lectura)
	./scripts/docker-audit.sh

lint: ## Lint del Dockerfile con hadolint (contenedor efímero)
	$(COMPOSE) run --rm --no-deps kali-custom hadolint /workspace/Dockerfile

smoke-test: ## Verifica que las herramientas existen en el contenedor activo
	./scripts/smoke-test.sh

check-agents: ## Valida wiring de agentes/skills contra los 4 harnesses
	./scripts/check-agents.sh

mcp-up: ## Levanta los servidores MCP (perfil mcp, 127.0.0.1)
	$(COMPOSE) --profile mcp up -d
	@echo "Endpoints SSE: nmap:8001 metasploit:8002 openvas:8003 semgrep:8005"

mcp-down: ## Detiene y elimina los servidores MCP
	$(COMPOSE) --profile mcp rm -sf mcp-nmap mcp-metasploit mcp-openvas mcp-semgrep msfrpcd

check-mcp: ## Valida consistencia del wiring MCP entre los 4 harnesses
	./scripts/check-mcp.sh

targets-up: ## Levanta los objetivos vulnerables (perfil targets, ambiente de pruebas)
	$(COMPOSE) up -d kali-custom
	$(COMPOSE_TARGETS) --profile targets up -d juice-shop dvwa dvwa-db
	@echo "Objetivos: juice-shop http://127.0.0.1:3000 | dvwa http://127.0.0.1:8080 (admin/password; inicializar BD en /setup.php la primera vez)"

targets-down: ## Detiene y elimina los objetivos vulnerables
	$(COMPOSE_TARGETS) --profile targets rm -sf juice-shop dvwa dvwa-db

purple-up: ## Loop púrpura (1/3): levanta ambiente completo — kali+OpenVAS+MCP+targets
	$(MAKE) -s up
	$(MAKE) -s scan-up
	$(MAKE) -s mcp-up
	$(MAKE) -s targets-up

purple-quick: ## Loop púrpura (2/3): capa determinista INFRA-01 (segundos, sin IA)
	./scripts/purple-smoke.sh

purple-test: ## Loop púrpura (3/3): suite completa — determinista + catálogo agéntico 10 escenarios
	./scripts/purple-smoke.sh || { echo "ABORTADO: capa determinista en rojo" >&2; exit 1; }
	@echo ""
	@echo "== Capa agéntica: delegar a purple-team-operator la ejecución de scenarios/*.yaml =="
	@echo "   Escenarios: WEB-01..04, EXP-01, DEF-01, TRI-01, OPS-01 (lento ~15m), RPT-01"
	@echo "   Veredicto esperado para cerrar ciclo: 10/10 PASS"

purple-down: ## Detiene todo el ambiente púrpura (targets + MCP + OpenVAS)
	$(MAKE) -s targets-down
	$(MAKE) -s mcp-down
	$(MAKE) -s scan-down

sentinel-authorize: ## Registro de responsabilidad humana para corridas fuera del lab
	./scripts/sentinel-authorize.sh

sentinel-run: ## Auditoría automatizada contra SENTINEL_TARGETS (--auth <id> obligatorio)
	@test -n "$(AUTH)" || { echo "Uso: make sentinel-run AUTH=<authorization_id>"; exit 2; }
	./scripts/sentinel-run.sh --auth $(AUTH)

sentinel-notify: ## Envía resumen por webhook (--run-date --auth)
	./scripts/sentinel-notify.sh --run-date $(RUN_DATE) --auth $(AUTH)

sentinel-cron-help: ## Muestra la línea de cron recomendada (evidencia local, jamás push)
	@echo "# Ejemplo: diario 06:00 — escaneo+notificación automáticos, SIN git push"
	@echo "0 6 * * * cd $(CURDIR) && ./scripts/sentinel-run.sh --auth <ID> >> reports/evidence/sentinel/cron.log 2>&1 && ./scripts/sentinel-notify.sh --run-date \$(date -u +\%F) --auth <ID> >> reports/evidence/sentinel/cron.log 2>&1"

clean-cache: ## Limpia el build cache de Docker (recuperable, seguro)
	docker builder prune -af

status: ## Estado de contenedores y recursos del proyecto
	$(COMPOSE) ps -a
	@echo ""
	docker system df | sed -n '1,2p'
