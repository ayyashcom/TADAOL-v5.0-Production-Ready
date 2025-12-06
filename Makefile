# TADAOL Platform - Makefile
# Convenient commands for Docker and development workflows

.PHONY: help build up down logs test clean health deploy

# Variables
COMPOSE := docker-compose
DOCKER := docker
DOTNET := dotnet
PROJECT := tadaol-api

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)╔════════════════════════════════════════════════════════════╗$(NC)"
	@echo "$(BLUE)║     TADAOL Platform - Development Commands                  ║$(NC)"
	@echo "$(BLUE)╚════════════════════════════════════════════════════════════╝$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(YELLOW)Examples:$(NC)"
	@echo "  make build          # Build Docker images"
	@echo "  make up             # Start all containers"
	@echo "  make down           # Stop all containers"
	@echo "  make logs           # View live logs"
	@echo "  make test           # Run all tests"
	@echo "  make health         # Check health status"
	@echo "  make clean          # Clean all containers and volumes"
	@echo ""

# ============================================
# Docker Commands
# ============================================

build: ## Build Docker images
	@echo "$(BLUE)Building Docker images...$(NC)"
	$(COMPOSE) build
	@echo "$(GREEN)✓ Build complete$(NC)"

up: ## Start all containers (development)
	@echo "$(BLUE)Starting containers...$(NC)"
	$(COMPOSE) up -d
	@sleep 5
	@echo "$(GREEN)✓ Containers started$(NC)"
	@make health

up-dev: ## Start containers with development tools
	@echo "$(BLUE)Starting containers with dev tools...$(NC)"
	$(COMPOSE) --profile dev up -d
	@sleep 5
	@echo "$(GREEN)✓ Development environment ready$(NC)"
	@echo "$(YELLOW)Admin Tools:$(NC)"
	@echo "  • Adminer (Database):    http://localhost:8080"
	@echo "  • Redis Commander:       http://localhost:8081"

down: ## Stop all containers
	@echo "$(BLUE)Stopping containers...$(NC)"
	$(COMPOSE) down
	@echo "$(GREEN)✓ Containers stopped$(NC)"

restart: ## Restart all containers
	@echo "$(BLUE)Restarting containers...$(NC)"
	$(COMPOSE) restart
	@echo "$(GREEN)✓ Containers restarted$(NC)"

logs: ## View live logs from all containers
	@echo "$(BLUE)Showing logs (Ctrl+C to exit)...$(NC)"
	$(COMPOSE) logs -f

logs-api: ## View API container logs only
	@echo "$(BLUE)Showing API logs (Ctrl+C to exit)...$(NC)"
	$(COMPOSE) logs -f $(PROJECT)

logs-db: ## View database container logs only
	@echo "$(BLUE)Showing database logs (Ctrl+C to exit)...$(NC)"
	$(COMPOSE) logs -f postgres

logs-redis: ## View Redis container logs only
	@echo "$(BLUE)Showing Redis logs (Ctrl+C to exit)...$(NC)"
	$(COMPOSE) logs -f redis

# ============================================
# Build and Deployment
# ============================================

build-local: ## Build application locally (.NET)
	@echo "$(BLUE)Building .NET application...$(NC)"
	$(DOTNET) build -c Release
	@echo "$(GREEN)✓ Build complete$(NC)"

test: ## Run all tests
	@echo "$(BLUE)Running tests...$(NC)"
	$(DOTNET) test -c Release --no-build --logger "console;verbosity=minimal"
	@echo "$(GREEN)✓ Tests passed$(NC)"

test-coverage: ## Run tests with coverage
	@echo "$(BLUE)Running tests with coverage...$(NC)"
	$(DOTNET) test -c Release --no-build /p:CollectCoverage=true
	@echo "$(GREEN)✓ Coverage generated$(NC)"

publish: ## Publish application
	@echo "$(BLUE)Publishing application...$(NC)"
	$(DOTNET) publish -c Release -o ./publish
	@echo "$(GREEN)✓ Application published$(NC)"

# ============================================
# Health and Status
# ============================================

health: ## Check application health
	@echo "$(BLUE)Checking health...$(NC)"
	@$(COMPOSE) ps
	@echo ""
	@echo "$(BLUE)Health endpoints:$(NC)"
	@curl -s http://localhost:7001/health | jq . || echo "$(RED)✗ API not responding$(NC)"

status: ## Show container status
	@echo "$(BLUE)Container Status:$(NC)"
	@$(COMPOSE) ps
	@echo ""
	@echo "$(BLUE)Resource Usage:$(NC)"
	@$(DOCKER) stats --no-stream $$($(DOCKER) ps --format '{{.Names}}' | grep tadaol)

ps: ## Show running containers
	@$(COMPOSE) ps

# ============================================
# Database Commands
# ============================================

db-shell: ## Connect to database shell
	@echo "$(BLUE)Connecting to database...$(NC)"
	@$(COMPOSE) exec postgres psql -U tadaol_user -d tadaol_db

db-backup: ## Backup database
	@echo "$(BLUE)Backing up database...$(NC)"
	@mkdir -p ./backups
	@$(COMPOSE) exec -T postgres pg_dump -U tadaol_user tadaol_db > ./backups/tadaol_backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "$(GREEN)✓ Backup complete$(NC)"

db-restore: ## Restore database from backup (requires BACKUP_FILE variable)
	@if [ -z "$(BACKUP_FILE)" ]; then \
		echo "$(RED)Error: BACKUP_FILE variable not set$(NC)"; \
		exit 1; \
	fi
	@echo "$(BLUE)Restoring database from $(BACKUP_FILE)...$(NC)"
	@$(COMPOSE) exec -T postgres psql -U tadaol_user tadaol_db < $(BACKUP_FILE)
	@echo "$(GREEN)✓ Restore complete$(NC)"

db-clean: ## Delete database and start fresh
	@echo "$(RED)WARNING: This will delete all data!$(NC)"
	@read -p "Are you sure? (yes/no) " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		$(COMPOSE) down -v; \
		echo "$(GREEN)✓ Database cleaned$(NC)"; \
	else \
		echo "$(YELLOW)Cancelled$(NC)"; \
	fi

# ============================================
# Redis Commands
# ============================================

redis-cli: ## Connect to Redis CLI
	@echo "$(BLUE)Connecting to Redis...$(NC)"
	@$(COMPOSE) exec redis redis-cli

redis-flush: ## Flush all Redis data
	@echo "$(RED)WARNING: This will delete all cache data!$(NC)"
	@read -p "Are you sure? (yes/no) " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		$(COMPOSE) exec redis redis-cli FLUSHALL; \
		echo "$(GREEN)✓ Redis flushed$(NC)"; \
	else \
		echo "$(YELLOW)Cancelled$(NC)"; \
	fi

# ============================================
# Maintenance
# ============================================

clean: ## Remove containers and volumes
	@echo "$(RED)WARNING: This will delete all containers and data!$(NC)"
	@read -p "Are you sure? (yes/no) " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		$(COMPOSE) down -v; \
		$(DOCKER) system prune -f; \
		echo "$(GREEN)✓ Cleanup complete$(NC)"; \
	else \
		echo "$(YELLOW)Cancelled$(NC)"; \
	fi

images: ## List Docker images
	@echo "$(BLUE)Docker Images:$(NC)"
	@$(DOCKER) images | grep -E "tadaol|postgres|redis|alpine|aspnet|sdk"

volumes: ## List volumes
	@echo "$(BLUE)Volumes:$(NC)"
	@$(DOCKER) volume ls | grep tadaol

prune: ## Clean up unused Docker resources
	@echo "$(BLUE)Cleaning up unused resources...$(NC)"
	@$(DOCKER) system prune -f
	@echo "$(GREEN)✓ Cleanup complete$(NC)"

# ============================================
# Development
# ============================================

dev-setup: ## Set up development environment
	@echo "$(BLUE)Setting up development environment...$(NC)"
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "$(GREEN)✓ .env file created$(NC)"; \
	fi
	@$(COMPOSE) up -d
	@echo "$(GREEN)✓ Development environment ready$(NC)"

migrate: ## Run database migrations
	@echo "$(BLUE)Running migrations...$(NC)"
	@$(DOTNET) ef database update --project src/Tadaol.Infrastructure --startup-project src/Tadaol.API
	@echo "$(GREEN)✓ Migrations complete$(NC)"

seed: ## Seed database with sample data
	@echo "$(BLUE)Seeding database...$(NC)"
	@$(DOTNET) run --project src/Tadaol.API --seed
	@echo "$(GREEN)✓ Seeding complete$(NC)"

watch: ## Watch for code changes and rebuild
	@echo "$(BLUE)Watching for changes (Ctrl+C to exit)...$(NC)"
	@$(DOTNET) watch run --project src/Tadaol.API

format: ## Format code
	@echo "$(BLUE)Formatting code...$(NC)"
	@$(DOTNET) format
	@echo "$(GREEN)✓ Formatting complete$(NC)"

# ============================================
# Documentation
# ============================================

docs: ## Open documentation
	@echo "$(BLUE)Available Documentation:$(NC)"
	@echo "  • Quick Start:       QUICK_START.md"
	@echo "  • Startup Guide:     STARTUP_GUIDE.md"
	@echo "  • Docker Guide:      DOCKER_PRODUCTION_GUIDE.md"
	@echo "  • Binance Guide:     BINANCE_INTEGRATION_GUIDE.md"
	@echo "  • Getting Started:   00_START_HERE.md"

# ============================================
# Help and Info
# ============================================

version: ## Show version information
	@echo "$(BLUE)TADAOL Platform - Version Information:$(NC)"
	@echo "  .NET:          $$($(DOTNET) --version)"
	@echo "  Docker:        $$($(DOCKER) --version)"
	@echo "  Docker Compose: $$($(COMPOSE) --version)"

info: ## Show deployment information
	@echo "$(BLUE)╔════════════════════════════════════════════════════════════╗$(NC)"
	@echo "$(BLUE)║            TADAOL Platform - Status Information             ║$(NC)"
	@echo "$(BLUE)╚════════════════════════════════════════════════════════════╝$(NC)"
	@echo ""
	@echo "$(YELLOW)Containers:$(NC)"
	@$(COMPOSE) ps
	@echo ""
	@echo "$(YELLOW)URLs:$(NC)"
	@echo "  • API:        http://localhost:7001"
	@echo "  • Swagger:    http://localhost:7001/swagger"
	@echo "  • Health:     http://localhost:7001/health"
	@echo "  • Database:   localhost:5432"
	@echo "  • Redis:      localhost:6379"
	@echo ""
	@echo "$(YELLOW)Commands:$(NC)"
	@echo "  • View logs:  make logs"
	@echo "  • Check health: make health"
	@echo "  • Stop all:   make down"
	@echo ""

# Default target
.DEFAULT_GOAL := help
