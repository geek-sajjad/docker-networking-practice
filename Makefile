# Makefile for Docker Networking Demo
# Convenient shortcuts for common operations

.PHONY: help up down logs build restart clean test-network

help: ## Show this help message
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Available targets:'
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

up: ## Start all services (default bridge network)
	docker-compose up -d
	@echo "✅ Services started!"
	@echo "Frontend: http://localhost:3000"
	@echo "Backend:  http://localhost:5000"
	@echo "Database: localhost:5432"

up-host: ## Start with host networking (Linux only)
	docker-compose -f docker-compose.host.yml up -d
	@echo "✅ Services started with host networking!"

up-multi: ## Start with multiple networks (network isolation demo)
	docker-compose -f docker-compose.multi-network.yml up -d
	@echo "✅ Services started with network isolation!"

down: ## Stop all services
	docker-compose down
	docker-compose -f docker-compose.host.yml down 2>/dev/null || true
	docker-compose -f docker-compose.multi-network.yml down 2>/dev/null || true
	@echo "✅ Services stopped!"

logs: ## View logs from all services
	docker-compose logs -f

logs-backend: ## View backend logs only
	docker logs -f docker-net-backend

logs-frontend: ## View frontend logs only
	docker logs -f docker-net-frontend

logs-db: ## View database logs only
	docker logs -f docker-net-db

build: ## Build all images
	docker-compose build --no-cache

restart: ## Restart all services
	docker-compose restart

restart-backend: ## Restart backend only
	docker-compose restart backend

clean: ## Remove containers, networks, and volumes
	docker-compose down -v
	docker-compose -f docker-compose.host.yml down -v 2>/dev/null || true
	docker-compose -f docker-compose.multi-network.yml down -v 2>/dev/null || true
	@echo "✅ Cleaned up containers, networks, and volumes!"

clean-all: clean ## Remove everything including images
	docker system prune -af
	@echo "✅ Cleaned up everything!"

test-network: ## Test network connectivity
	@echo "Testing network connectivity..."
	@echo "\n1. Testing DNS resolution (backend -> db):"
	docker exec docker-net-backend nslookup db || echo "❌ DNS resolution failed"
	@echo "\n2. Testing connectivity (backend -> db):"
	docker exec docker-net-backend nc -zv db 5432 || echo "❌ Connection failed"
	@echo "\n3. Testing API health:"
	curl -s http://localhost:5000/api/health | jq . || echo "❌ API not responding"
	@echo "\n✅ Network tests completed!"

inspect-network: ## Inspect the Docker network
	@docker network ls | grep docker-networking
	@echo "\nDetailed network information:"
	@docker network inspect docker-networking-multi-container_app-network 2>/dev/null || echo "Network not found. Start services first with 'make up'"

inspect-containers: ## Show container network details
	@echo "Container network information:"
	@docker ps --format "table {{.Names}}\t{{.Ports}}\t{{.Networks}}" | grep docker-net || echo "No containers running. Start services first with 'make up'"

shell-backend: ## Open shell in backend container
	docker exec -it docker-net-backend sh

shell-frontend: ## Open shell in frontend container
	docker exec -it docker-net-frontend sh

shell-db: ## Open psql shell in database
	docker exec -it docker-net-db psql -U postgres -d dockernetworking

stats: ## Show container resource usage
	docker stats --no-stream

health: ## Check health of all services
	@echo "Service Health Status:"
	@echo "\nBackend API:"
	@curl -s http://localhost:5000/api/health | jq .status || echo "❌ Backend unhealthy"
	@echo "\nFrontend:"
	@curl -s -o /dev/null -w "HTTP Status: %{http_code}\n" http://localhost:3000 || echo "❌ Frontend unhealthy"
	@echo "\nDatabase:"
	@docker exec docker-net-db pg_isready -U postgres || echo "❌ Database unhealthy"

ps: ## Show running containers
	docker-compose ps

ip: ## Show IP addresses of containers
	@echo "Container IP Addresses:"
	@docker inspect -f '{{.Name}} - {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $$(docker ps -q) | grep docker-net

rebuild: down build up ## Rebuild and restart all services
	@echo "✅ Services rebuilt and started!"

dev: ## Start in development mode with logs
	docker-compose up --build

