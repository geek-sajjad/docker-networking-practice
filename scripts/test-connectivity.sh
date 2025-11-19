#!/bin/bash

# Docker Networking Connectivity Test Script
# Tests network connectivity between all services

echo "🧪 Docker Networking Connectivity Test"
echo "======================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if containers are running
echo "1️⃣  Checking if containers are running..."
BACKEND=$(docker ps -q -f name=docker-net-backend)
FRONTEND=$(docker ps -q -f name=docker-net-frontend)
DB=$(docker ps -q -f name=docker-net-db)

if [ -z "$BACKEND" ]; then
    echo -e "${RED}❌ Backend container is not running${NC}"
    exit 1
fi

if [ -z "$FRONTEND" ]; then
    echo -e "${RED}❌ Frontend container is not running${NC}"
    exit 1
fi

if [ -z "$DB" ]; then
    echo -e "${RED}❌ Database container is not running${NC}"
    exit 1
fi

echo -e "${GREEN}✅ All containers are running${NC}"
echo ""

# Test DNS resolution
echo "2️⃣  Testing DNS resolution..."
if docker exec docker-net-backend nslookup db > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Backend can resolve 'db' hostname${NC}"
else
    echo -e "${RED}❌ Backend cannot resolve 'db' hostname${NC}"
fi

if docker exec docker-net-frontend nslookup backend > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Frontend can resolve 'backend' hostname${NC}"
else
    echo -e "${RED}❌ Frontend cannot resolve 'backend' hostname${NC}"
fi
echo ""

# Test network connectivity
echo "3️⃣  Testing network connectivity..."
if docker exec docker-net-backend nc -zv db 5432 2>&1 | grep -q "open"; then
    echo -e "${GREEN}✅ Backend can connect to database (port 5432)${NC}"
else
    echo -e "${RED}❌ Backend cannot connect to database${NC}"
fi

if docker exec docker-net-frontend nc -zv backend 5000 2>&1 | grep -q "open"; then
    echo -e "${GREEN}✅ Frontend can connect to backend (port 5000)${NC}"
else
    echo -e "${RED}❌ Frontend cannot connect to backend${NC}"
fi
echo ""

# Test API health
echo "4️⃣  Testing API health endpoint..."
HEALTH_RESPONSE=$(curl -s http://localhost:5000/api/health)
if echo "$HEALTH_RESPONSE" | grep -q "healthy"; then
    echo -e "${GREEN}✅ Backend API is healthy${NC}"
else
    echo -e "${RED}❌ Backend API is not responding${NC}"
fi
echo ""

# Test database connectivity from backend
echo "5️⃣  Testing database connectivity from backend..."
if docker exec docker-net-backend sh -c "nc -zv db 5432" > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Backend can reach database${NC}"
else
    echo -e "${RED}❌ Backend cannot reach database${NC}"
fi
echo ""

# Show IP addresses
echo "6️⃣  Container IP addresses:"
BACKEND_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' docker-net-backend)
FRONTEND_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' docker-net-frontend)
DB_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' docker-net-db)

echo -e "   Frontend:  ${YELLOW}${FRONTEND_IP}${NC}"
echo -e "   Backend:   ${YELLOW}${BACKEND_IP}${NC}"
echo -e "   Database:  ${YELLOW}${DB_IP}${NC}"
echo ""

# Test external connectivity
echo "7️⃣  Testing external network access..."
if docker exec docker-net-backend wget -q --spider https://www.google.com; then
    echo -e "${GREEN}✅ Containers can access external networks${NC}"
else
    echo -e "${RED}❌ Containers cannot access external networks${NC}"
fi
echo ""

echo "======================================"
echo -e "${GREEN}✅ Connectivity tests completed!${NC}"

