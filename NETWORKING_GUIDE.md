# 🌐 Docker Networking Quick Reference Guide

## Network Types Comparison

| Network Type | Isolation | DNS | Performance | Use Case |
|-------------|-----------|-----|-------------|----------|
| **Bridge** | High | Yes | Good | Default, most apps |
| **Host** | None | No | Best | High-performance apps |
| **Overlay** | High | Yes | Good | Multi-host deployments |
| **Macvlan** | Medium | No | Best | Legacy apps needing MAC |
| **None** | Complete | No | N/A | Isolated apps |

## Common Networking Commands

### Inspect Networks

```bash
# List all networks
docker network ls

# Detailed network info
docker network inspect <network-name>

# Show networks in a specific format
docker network ls --format "{{.ID}}: {{.Name}} ({{.Driver}})"

# Filter networks by driver
docker network ls --filter driver=bridge
```

### Manage Networks

```bash
# Create a bridge network
docker network create my-network

# Create with custom subnet
docker network create --subnet=172.18.0.0/16 my-network

# Create with gateway
docker network create \
  --driver bridge \
  --subnet 172.19.0.0/16 \
  --gateway 172.19.0.1 \
  my-network

# Remove a network
docker network rm my-network

# Remove all unused networks
docker network prune
```

### Connect/Disconnect Containers

```bash
# Connect container to network
docker network connect my-network my-container

# Disconnect from network
docker network disconnect my-network my-container

# Connect with specific IP
docker network connect --ip 172.18.0.10 my-network my-container

# Connect with alias
docker network connect --alias db-master my-network my-container
```

## Container Communication Patterns

### 1. Container to Container (Same Network)

```bash
# Using service name (DNS)
curl http://backend:5000

# Using container name
curl http://my-backend-container:5000

# Using IP address (not recommended)
curl http://172.18.0.5:5000
```

### 2. Container to Host

```bash
# From container to host machine
curl http://host.docker.internal:8080

# Linux: use host IP
curl http://172.17.0.1:8080
```

### 3. Host to Container

```bash
# Using published ports
curl http://localhost:5000

# Using container IP (bridge network)
curl http://172.18.0.5:5000
```

### 4. Container to External Network

```bash
# Container can access internet by default
curl https://api.github.com
```

## DNS Resolution in Docker

### How DNS Works

1. Container makes DNS query
2. Docker's embedded DNS server (127.0.0.11) responds
3. DNS maps service names to container IPs
4. Connection is established

### DNS Testing

```bash
# Check DNS configuration
docker exec my-container cat /etc/resolv.conf

# Test DNS resolution
docker exec my-container nslookup service-name

# Get IP from hostname
docker exec my-container getent hosts service-name

# Use dig for detailed info
docker exec my-container dig service-name
```

### DNS Features

- **Service Discovery**: Automatic registration of container names
- **Load Balancing**: Round-robin DNS for scaled services
- **Network Scoping**: DNS is per-network
- **Custom DNS**: Can override with `--dns` flag

## Port Mapping

### Syntax

```bash
# -p host_port:container_port
docker run -p 8080:80 nginx

# Multiple ports
docker run -p 8080:80 -p 8443:443 nginx

# All interfaces
docker run -p 0.0.0.0:8080:80 nginx

# Specific interface
docker run -p 127.0.0.1:8080:80 nginx

# Random host port
docker run -p 80 nginx

# UDP port
docker run -p 53:53/udp dns-server
```

### Port Mapping in Compose

```yaml
services:
  web:
    ports:
      # Short syntax
      - "8080:80"
      
      # Long syntax
      - target: 80
        published: 8080
        protocol: tcp
        mode: host
```

### Check Port Mappings

```bash
# Show all port mappings
docker ps --format "table {{.Names}}\t{{.Ports}}"

# Show ports for specific container
docker port my-container

# Check if port is in use on host
sudo lsof -i :8080
netstat -tulpn | grep 8080
```

## Network Troubleshooting

### Connectivity Tests

```bash
# Ping container
docker exec container1 ping container2

# Check port connectivity
docker exec container1 nc -zv container2 80

# Test HTTP endpoint
docker exec container1 curl http://container2:80

# Telnet to port
docker exec container1 telnet container2 80
```

### Network Debugging Tools

```bash
# Install network tools in Alpine
apk add --no-cache curl wget bind-tools net-tools tcpdump

# Install in Debian/Ubuntu
apt-get update && apt-get install -y curl wget dnsutils net-tools tcpdump

# Check listening ports
netstat -tlnp

# Show network interfaces
ip addr
ifconfig

# Show routing table
ip route
route -n

# Capture network traffic
tcpdump -i eth0 -n
```

### Common Issues & Solutions

#### Issue: Cannot resolve service name

```bash
# Check if on same network
docker inspect container1 | jq '.[0].NetworkSettings.Networks'
docker inspect container2 | jq '.[0].NetworkSettings.Networks'

# Check DNS
docker exec container1 cat /etc/resolv.conf

# Solution: Ensure containers are on same custom network
docker network connect my-network container1
```

#### Issue: Connection refused

```bash
# Check if service is listening
docker exec container netstat -tlnp

# Check if port is exposed
docker inspect container | jq '.[0].Config.ExposedPorts'

# Check firewall
iptables -L -n
```

#### Issue: Port already in use

```bash
# Find process using port
sudo lsof -i :8080

# Kill process
kill -9 <PID>

# Use different port
docker run -p 8081:80 nginx
```

## Docker Compose Networking

### Default Behavior

- Creates a default network named `<project>_default`
- All services join this network
- Services can reach each other using service names

### Custom Networks

```yaml
services:
  web:
    networks:
      - frontend
      - backend
  
  api:
    networks:
      - backend
  
  db:
    networks:
      - backend

networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/16
```

### Network Aliases

```yaml
services:
  db:
    networks:
      backend:
        aliases:
          - database
          - postgres-db
```

## Security Best Practices

### Network Segmentation

```yaml
# Separate networks for different tiers
networks:
  frontend:   # Public-facing
  backend:    # Internal services
  database:   # Data tier
```

### Internal Networks

```yaml
# Network not accessible from host
networks:
  internal-net:
    internal: true
```

### Limit Port Exposure

```yaml
services:
  db:
    # Don't expose database port to host
    expose:
      - "5432"  # Only accessible to other services
    # Instead of:
    # ports:
    #   - "5432:5432"
```

### Use Custom Networks

```bash
# Don't use default bridge
# Create custom networks for better isolation
docker network create --driver bridge my-app-net
```

## Performance Tips

1. **Use host networking** for high-performance requirements (Linux only)
2. **Avoid unnecessary port mappings** - use internal communication
3. **Use overlay networks** for multi-host setups
4. **Enable IPv6** if needed for dual-stack
5. **Tune MTU** for specific network environments

## Useful Scripts

### Get All Container IPs

```bash
#!/bin/bash
for container in $(docker ps --format "{{.Names}}"); do
    ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $container)
    echo "$container: $ip"
done
```

### Test All Services

```bash
#!/bin/bash
services=("frontend:3000" "backend:5000" "db:5432")
for service in "${services[@]}"; do
    IFS=':' read -r name port <<< "$service"
    if docker exec docker-net-backend nc -zv $name $port 2>/dev/null; then
        echo "✅ $name is reachable"
    else
        echo "❌ $name is unreachable"
    fi
done
```

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────┐
│              Docker Networking Cheat Sheet              │
├─────────────────────────────────────────────────────────┤
│ Network Basics                                          │
│  docker network ls              List networks           │
│  docker network inspect <net>  Network details         │
│  docker network create <net>   Create network          │
│  docker network rm <net>       Remove network          │
│  docker network prune          Remove unused networks  │
│                                                          │
│ Container Networks                                      │
│  docker network connect         Connect container      │
│  docker network disconnect      Disconnect container   │
│  docker inspect <container>     Container network info │
│  docker port <container>        Show port mappings     │
│                                                          │
│ Common Patterns                                         │
│  Service → Service:  curl http://service-name:port     │
│  Container → Host:   curl http://host.docker.internal  │
│  Host → Container:   curl http://localhost:port        │
│                                                          │
│ Troubleshooting                                         │
│  ping <container>               Test connectivity      │
│  nc -zv <host> <port>          Test port              │
│  nslookup <service>            Test DNS               │
│  netstat -tlnp                 Show listening ports   │
└─────────────────────────────────────────────────────────┘
```

## Additional Resources

- [Docker Networking Documentation](https://docs.docker.com/network/)
- [Docker Compose Networking](https://docs.docker.com/compose/networking/)
- [Network Drivers](https://docs.docker.com/network/drivers/)
- [Networking Tutorial](https://docs.docker.com/network/network-tutorial-standalone/)

