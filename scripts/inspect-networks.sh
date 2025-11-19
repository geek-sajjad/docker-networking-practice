#!/bin/bash

# Docker Network Inspection Script
# Provides detailed information about Docker networks and containers

echo "🔍 Docker Network Inspector"
echo "=========================="
echo ""

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# List all networks
echo -e "${BLUE}📡 Available Docker Networks:${NC}"
docker network ls
echo ""

# Inspect app network
NETWORK_NAME=$(docker network ls | grep "docker-networking-multi-container" | grep "app-network" | awk '{print $2}')

if [ -z "$NETWORK_NAME" ]; then
    echo -e "${YELLOW}⚠️  App network not found. Is the application running?${NC}"
    echo "Start it with: docker-compose up -d"
    exit 0
fi

echo -e "${BLUE}🌐 Network Details: ${NETWORK_NAME}${NC}"
echo ""

# Get network subnet and gateway
SUBNET=$(docker network inspect $NETWORK_NAME --format='{{range .IPAM.Config}}{{.Subnet}}{{end}}')
GATEWAY=$(docker network inspect $NETWORK_NAME --format='{{range .IPAM.Config}}{{.Gateway}}{{end}}')

echo -e "  Subnet:  ${GREEN}${SUBNET}${NC}"
echo -e "  Gateway: ${GREEN}${GATEWAY}${NC}"
echo ""

# List containers on the network
echo -e "${BLUE}📦 Containers on this network:${NC}"
docker network inspect $NETWORK_NAME --format='{{range $k, $v := .Containers}}{{printf "  %-30s %s\n" $v.Name $v.IPv4Address}}{{end}}'
echo ""

# Detailed container information
echo -e "${BLUE}🔎 Container Network Details:${NC}"
echo ""

for container in docker-net-frontend docker-net-backend docker-net-db; do
    if docker ps -q -f name=$container > /dev/null 2>&1; then
        echo -e "${YELLOW}Container: $container${NC}"
        
        # Get IP address
        IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $container 2>/dev/null)
        echo "  IP Address: $IP"
        
        # Get MAC address
        MAC=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.MacAddress}}{{end}}' $container 2>/dev/null)
        echo "  MAC Address: $MAC"
        
        # Get network name
        NET=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}' $container 2>/dev/null)
        echo "  Network: $NET"
        
        # Get ports
        PORTS=$(docker inspect -f '{{range $p, $conf := .NetworkSettings.Ports}}{{if $conf}}{{$p}} -> {{(index $conf 0).HostPort}} {{end}}{{end}}' $container 2>/dev/null)
        if [ ! -z "$PORTS" ]; then
            echo "  Port Mappings: $PORTS"
        fi
        
        echo ""
    fi
done

# Show network graph
echo -e "${BLUE}📊 Network Topology:${NC}"
echo ""
echo "  ┌─────────────────────────────────────┐"
echo "  │    Docker Bridge Network            │"
echo "  │    ($NETWORK_NAME)"
echo "  │                                     │"
echo "  │  ┌──────────┐  ┌──────────┐  ┌────────┐"
echo "  │  │ Frontend │  │ Backend  │  │   DB   │"
echo "  │  │  (Nginx) │→ │(Express) │→ │  (PG)  │"
echo "  │  └────┬─────┘  └────┬─────┘  └───┬────┘"
echo "  └───────┼─────────────┼─────────────┼─────┘"
echo "          │             │             │"
echo "       :3000         :5000         :5432"
echo ""

# Network statistics
echo -e "${BLUE}📈 Network Statistics:${NC}"
TOTAL_NETWORKS=$(docker network ls | wc -l)
BRIDGE_NETWORKS=$(docker network ls --filter driver=bridge | wc -l)
echo "  Total Networks: $((TOTAL_NETWORKS - 1))"
echo "  Bridge Networks: $((BRIDGE_NETWORKS - 1))"
echo ""

echo "=========================="
echo -e "${GREEN}✅ Inspection complete!${NC}"

