# 🐳 Docker Networking Multi-Container Demo

A comprehensive hands-on project to learn and practice Docker networking concepts with a real multi-container application.

## 📋 Project Overview

This project consists of three containerized services:

- **Frontend**: Simple HTML/CSS/JS application served by Nginx
- **Backend**: Node.js + Express REST API
- **Database**: PostgreSQL with sample data

## 🎯 Learning Objectives

Master these Docker networking concepts:

1. **Bridge Networks** - Default networking mode for containers
2. **Host Networking** - Container shares host network namespace
3. **Custom Networks** - Creating isolated network segments
4. **DNS Resolution** - Service discovery using container names
5. **Port Mapping** - Exposing container ports to host
6. **Network Isolation** - Segmenting services for security

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Host Machine                         │
│                                                           │
│  ┌─────────────────────────────────────────────────┐   │
│  │           Docker Bridge Network                  │   │
│  │                                                   │   │
│  │  ┌─────────────┐  ┌──────────────┐  ┌────────┐ │   │
│  │  │  Frontend   │  │   Backend    │  │   DB   │ │   │
│  │  │   (Nginx)   │─▶│   (Express)  │─▶│ (PG)   │ │   │
│  │  │  Port: 80   │  │  Port: 5000  │  │ 5432   │ │   │
│  │  └──────┬──────┘  └──────┬───────┘  └───┬────┘ │   │
│  │         │                 │               │      │   │
│  └─────────┼─────────────────┼───────────────┼──────┘   │
│            │                 │               │          │
│       localhost:3000    localhost:5000  localhost:5432  │
└─────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+

### 1. Clone and Navigate

```bash
cd /home/sajad/Documents/home-lab/docker-networking-multi-container
```

### 2. Start the Application (Default Bridge Network)

```bash
docker-compose up --build
```

### 3. Access the Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000/api/health
- **Database**: localhost:5432 (use pgAdmin or psql)

### 4. Stop the Application

```bash
docker-compose down
```

## 📚 Docker Networking Exercises

### Exercise 1: Understanding Bridge Networks

The default configuration uses a bridge network where all containers can communicate.

**Start the application:**

```bash
docker-compose up -d
```

**Inspect the network:**

```bash
# List all networks
docker network ls

# Inspect the bridge network created by compose
docker network inspect docker-networking-multi-container_app-network

# See which containers are connected
docker network inspect docker-networking-multi-container_app-network --format='{{range .Containers}}{{.Name}} {{end}}'
```

**Test DNS resolution:**

```bash
# Enter backend container
docker exec -it docker-net-backend sh

# Ping the database using service name
ping db

# Check if we can resolve the hostname
nslookup db

# Exit container
exit
```

**Key Learning Points:**
- Service names (db, backend, frontend) act as hostnames
- Docker's internal DNS resolves service names to container IPs
- Containers on the same bridge network can communicate freely

---

### Exercise 2: Port Mapping

Understanding how ports are exposed from containers to the host.

**Check port mappings:**

```bash
# List all containers with their ports
docker ps --format "table {{.Names}}\t{{.Ports}}"

# Inspect specific container port
docker port docker-net-backend
docker port docker-net-frontend
docker port docker-net-db
```

**Test access from host:**

```bash
# Test backend API from host
curl http://localhost:5000/api/health

# Test database from host (requires psql)
psql -h localhost -p 5432 -U postgres -d dockernetworking

# Inside psql:
# \dt                    -- List tables
# SELECT * FROM users;   -- View users
# \q                     -- Quit
```

**Key Learning Points:**
- `-p host_port:container_port` maps container ports to host
- Multiple containers can use the same container port (e.g., all use port 80) but must map to different host ports
- Without port mapping, services are only accessible within Docker networks

---

### Exercise 3: Host Networking Mode

⚠️ **Note**: Host networking only works on Linux hosts, not on Docker Desktop for Mac/Windows.

**Start with host networking:**

```bash
# Stop default setup
docker-compose down

# Start with host network mode
docker-compose -f docker-compose.host.yml up -d
```

**Understand the differences:**

```bash
# Inspect network mode
docker inspect docker-net-backend-host --format='{{.HostConfig.NetworkMode}}'

# List network interfaces from inside container (same as host)
docker exec docker-net-backend-host ip addr

# Compare with host
ip addr
```

**Access services:**

```bash
# Services run directly on host ports
curl http://localhost:5000/api/health

# Frontend on port 80
curl http://localhost/
```

**Key Learning Points:**
- Containers share the host's network namespace
- No network isolation between container and host
- No port mapping needed (containers bind directly to host ports)
- Better network performance but less isolation
- Port conflicts possible if host is using the same ports

**Cleanup:**

```bash
docker-compose -f docker-compose.host.yml down
```

---

### Exercise 4: Multiple Networks & Isolation

Demonstrate network segmentation for security.

**Start multi-network setup:**

```bash
docker-compose -f docker-compose.multi-network.yml up -d
```

**Inspect the networks:**

```bash
# List networks
docker network ls | grep docker-networking

# Inspect frontend network
docker network inspect docker-networking-multi-container_frontend-network

# Inspect backend network
docker network inspect docker-networking-multi-container_backend-network
```

**Test network isolation:**

```bash
# Frontend CANNOT reach database directly
docker exec docker-net-frontend-multi ping db
# This should fail or timeout

# Frontend CAN reach backend
docker exec docker-net-frontend-multi ping backend
# This should work

# Backend CAN reach database
docker exec docker-net-backend-multi ping db
# This should work
```

**Verify connectivity:**

```bash
# Check which networks each container is connected to
docker inspect docker-net-frontend-multi --format='{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}'
docker inspect docker-net-backend-multi --format='{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}'
docker inspect docker-net-db-multi --format='{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}'
```

**Key Learning Points:**
- Services can be connected to multiple networks
- Network segmentation provides security isolation
- Frontend → Backend → Database (layered architecture)
- Database is isolated from direct frontend access
- Backend acts as a gateway between networks

**Cleanup:**

```bash
docker-compose -f docker-compose.multi-network.yml down
```

---

### Exercise 5: DNS and Service Discovery

Understanding Docker's built-in DNS server.

**Start the application:**

```bash
docker-compose up -d
```

**Explore DNS resolution:**

```bash
# Check DNS configuration inside a container
docker exec docker-net-backend cat /etc/resolv.conf

# The nameserver should be Docker's DNS (usually 127.0.0.11)

# Test DNS lookup
docker exec docker-net-backend nslookup db
docker exec docker-net-backend nslookup backend

# Get the IP address of a service
docker exec docker-net-backend getent hosts db
```

**Verify in application code:**

Check `backend/server.js` - notice how we use service name:

```javascript
const pool = new Pool({
  host: process.env.DB_HOST || 'db',  // Service name, not IP!
  // ...
});
```

**Key Learning Points:**
- Docker provides an embedded DNS server (127.0.0.11)
- Service names are automatically registered as DNS names
- DNS is scoped to the network (different networks have different DNS)
- Allows dynamic scaling without IP management

---

### Exercise 6: Network Inspection & Troubleshooting

**Start the application:**

```bash
docker-compose up -d
```

**Comprehensive network debugging:**

```bash
# 1. View all network-related info for a container
docker inspect docker-net-backend | jq '.[0].NetworkSettings'

# 2. Get container IP address
docker inspect docker-net-backend --format='{{range $k, $v := .NetworkSettings.Networks}}{{$k}}: {{$v.IPAddress}}{{end}}'

# 3. Check connectivity between containers
docker exec docker-net-backend curl http://db:5432
docker exec docker-net-backend curl http://frontend:80

# 4. View network traffic (install tcpdump if needed)
docker exec docker-net-backend apk add --no-cache tcpdump
docker exec docker-net-backend tcpdump -i eth0 -c 10

# 5. Check listening ports inside container
docker exec docker-net-backend netstat -tlnp

# 6. Test database connectivity
docker exec docker-net-backend nc -zv db 5432
```

**View logs for network issues:**

```bash
# Backend logs (will show database connection status)
docker logs docker-net-backend

# All services
docker-compose logs
```

**Common troubleshooting commands:**

```bash
# Restart a service
docker-compose restart backend

# Rebuild a service
docker-compose up -d --build backend

# Remove and recreate network
docker-compose down
docker network prune
docker-compose up -d
```

---

### Exercise 7: Creating Custom Networks Manually

**Create networks manually:**

```bash
# Create a custom bridge network
docker network create \
  --driver bridge \
  --subnet 172.25.0.0/16 \
  --gateway 172.25.0.1 \
  my-custom-network

# Create with specific options
docker network create \
  --driver bridge \
  --subnet 172.26.0.0/16 \
  --ip-range 172.26.5.0/24 \
  --gateway 172.26.5.1 \
  my-restricted-network

# List networks
docker network ls
```

**Run containers on custom network:**

```bash
# Run a test container
docker run -d --name test-nginx \
  --network my-custom-network \
  --ip 172.25.0.10 \
  nginx:alpine

# Run another container
docker run -d --name test-app \
  --network my-custom-network \
  alpine sleep 3600

# Test connectivity
docker exec test-app ping test-nginx

# Connect existing container to network
docker network connect my-restricted-network test-app

# Disconnect from network
docker network disconnect my-restricted-network test-app
```

**Cleanup:**

```bash
docker rm -f test-nginx test-app
docker network rm my-custom-network my-restricted-network
```

---

### Exercise 8: Container Communication Patterns

**Test different communication methods:**

```bash
docker-compose up -d

# 1. Container → Container (using service name)
docker exec docker-net-backend curl http://db:5432

# 2. Container → Host
docker exec docker-net-backend curl http://host.docker.internal:8080

# 3. Host → Container
curl http://localhost:5000/api/health

# 4. Container → Internet
docker exec docker-net-backend curl https://api.github.com

# 5. External → Container (through port mapping)
curl http://your-server-ip:5000/api/health
```

---

## 🔧 Advanced Networking Topics

### Network Drivers

Docker supports several network drivers:

- **bridge**: Default driver for standalone containers
- **host**: Remove network isolation (Linux only)
- **overlay**: Multi-host networking (Docker Swarm/Kubernetes)
- **macvlan**: Assign MAC address to container (appears as physical device)
- **none**: Disable networking

### Overlay Networks (Docker Swarm)

For multi-host networking:

```bash
# Initialize swarm
docker swarm init

# Create overlay network
docker network create --driver overlay my-overlay-net

# Deploy stack with overlay network
docker stack deploy -c docker-compose.yml myapp
```

### Network Security Best Practices

1. **Use custom networks** instead of default bridge
2. **Segment networks** by security requirements
3. **Limit exposed ports** - only expose what's necessary
4. **Use internal networks** for backend services
5. **Implement network policies** in production

### Performance Considerations

1. **Bridge** - Good balance of isolation and performance
2. **Host** - Best performance, least isolation
3. **Overlay** - Adds encryption overhead
4. **IPvlan/Macvlan** - Best for high-throughput scenarios

---

## 📖 API Endpoints

### Health Check

```bash
GET http://localhost:5000/api/health
```

### Get All Users

```bash
GET http://localhost:5000/api/users
```

### Get Single User

```bash
GET http://localhost:5000/api/users/:id
```

### Create User

```bash
POST http://localhost:5000/api/users
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com"
}
```

### Update User

```bash
PUT http://localhost:5000/api/users/:id
Content-Type: application/json

{
  "name": "Jane Doe",
  "email": "jane@example.com"
}
```

### Delete User

```bash
DELETE http://localhost:5000/api/users/:id
```

### Network Info (Debugging)

```bash
GET http://localhost:5000/api/network-info
```

---

## 🛠️ Useful Commands

### Docker Compose

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild images
docker-compose build

# Scale a service
docker-compose up -d --scale backend=3

# Execute command in service
docker-compose exec backend sh
```

### Docker Network

```bash
# List networks
docker network ls

# Inspect network
docker network inspect <network-name>

# Create network
docker network create <network-name>

# Remove network
docker network rm <network-name>

# Prune unused networks
docker network prune

# Connect container to network
docker network connect <network> <container>

# Disconnect container from network
docker network disconnect <network> <container>
```

### Docker Container

```bash
# List containers
docker ps

# Inspect container
docker inspect <container>

# View logs
docker logs <container>

# Execute command
docker exec -it <container> sh

# Get container IP
docker inspect <container> --format='{{.NetworkSettings.IPAddress}}'
```

---

## 🧪 Testing Scenarios

### Scenario 1: Database Failover

```bash
# Stop database
docker stop docker-net-db

# Check backend logs (should show connection errors)
docker logs docker-net-backend -f

# Restart database
docker start docker-net-db

# Backend should reconnect automatically
```

### Scenario 2: Network Partition

```bash
# Disconnect backend from network
docker network disconnect docker-networking-multi-container_app-network docker-net-backend

# Try to access API (should fail)
curl http://localhost:5000/api/health

# Reconnect
docker network connect docker-networking-multi-container_app-network docker-net-backend

# Should work again
curl http://localhost:5000/api/health
```

### Scenario 3: Load Testing

```bash
# Install Apache Bench
sudo apt-get install apache2-utils

# Test backend API
ab -n 1000 -c 10 http://localhost:5000/api/health

# Monitor container stats
docker stats
```

---

## 📁 Project Structure

```
.
├── frontend/
│   ├── index.html           # Main HTML page
│   ├── styles.css           # Styling
│   ├── app.js              # JavaScript logic
│   ├── nginx.conf          # Nginx configuration
│   └── Dockerfile          # Frontend container image
├── backend/
│   ├── server.js           # Express API server
│   ├── package.json        # Node dependencies
│   ├── Dockerfile          # Backend container image
│   └── .dockerignore       # Docker ignore file
├── database/
│   ├── init.sql            # Database initialization
│   └── Dockerfile          # Database container image
├── docker-compose.yml                 # Default setup
├── docker-compose.host.yml            # Host networking
├── docker-compose.multi-network.yml   # Multi-network setup
├── .gitignore
└── README.md
```

---

## 🐛 Troubleshooting

### Cannot connect to database

```bash
# Check if database is running
docker ps | grep db

# Check database logs
docker logs docker-net-db

# Verify network connectivity
docker exec docker-net-backend ping db

# Check environment variables
docker exec docker-net-backend env | grep DB_
```

### Port already in use

```bash
# Find process using port
sudo lsof -i :5000

# Kill the process
kill -9 <PID>

# Or change the port in docker-compose.yml
```

### Frontend cannot reach backend

1. Check if backend is running: `docker ps`
2. Verify backend is accessible: `curl http://localhost:5000/api/health`
3. Check browser console for CORS errors
4. Verify API_BASE_URL in `frontend/app.js`

### Network not found

```bash
# Remove all containers
docker-compose down

# Prune networks
docker network prune

# Recreate
docker-compose up -d
```

---

## 🎓 Learning Resources

### Official Documentation

- [Docker Networking Overview](https://docs.docker.com/network/)
- [Docker Compose Networking](https://docs.docker.com/compose/networking/)
- [Bridge Network Driver](https://docs.docker.com/network/bridge/)

### Recommended Reading

1. Understanding Docker container networking
2. Service discovery in microservices
3. Network security in containerized environments
4. Docker networking in production

---

## 🚀 Next Steps

After completing these exercises, you can:

1. **Deploy to production** using Docker Swarm or Kubernetes
2. **Add monitoring** with Prometheus and Grafana
3. **Implement service mesh** with Istio or Linkerd
4. **Add load balancing** with Traefik or Nginx
5. **Implement CI/CD** pipeline with GitHub Actions or Jenkins

---

## 📝 License

This project is for educational purposes. Feel free to use and modify as needed.

---

## 🤝 Contributing

This is a learning project. Feel free to experiment, break things, and learn!

---

## ⭐ Tips for Learning

1. **Read the logs**: `docker-compose logs -f`
2. **Inspect everything**: Use `docker inspect` liberally
3. **Experiment**: Try breaking things intentionally
4. **Clean up regularly**: `docker system prune -a`
5. **Read the code**: Understanding > memorizing

Happy learning! 🐳🎉

