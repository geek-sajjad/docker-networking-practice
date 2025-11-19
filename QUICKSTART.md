# 🚀 Quick Start Guide

Get up and running in 5 minutes!

## Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+

Check versions:
```bash
docker --version
docker-compose --version
```

## 30-Second Start

```bash
# Navigate to project directory
cd /home/sajad/Documents/home-lab/docker-networking-multi-container

# Start everything
docker-compose up -d

# Wait ~10 seconds for services to initialize
# Open browser to http://localhost:3000
```

That's it! 🎉

## What Just Happened?

You just started:
- **Frontend** (Nginx) on http://localhost:3000
- **Backend** (Node.js/Express) on http://localhost:5000
- **Database** (PostgreSQL) on localhost:5432

All three containers are running on a custom bridge network and can communicate with each other.

## Quick Tests

### Test 1: Check if everything is running

```bash
docker ps
```

You should see 3 containers running.

### Test 2: Test the API

```bash
curl http://localhost:5000/api/health
```

Should return JSON with status: "healthy"

### Test 3: Open the Frontend

Open your browser to: http://localhost:3000

Click "Load Users" to see data from the database!

### Test 4: Add a user

```bash
curl -X POST http://localhost:5000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Your Name","email":"your@email.com"}'
```

Then refresh the frontend to see your new user.

## View Logs

```bash
# All services
docker-compose logs -f

# Just one service
docker logs -f docker-net-backend
```

## Stop Everything

```bash
docker-compose down
```

To also remove volumes (database data):

```bash
docker-compose down -v
```

## Using the Makefile (Easier!)

If you have `make` installed:

```bash
# Start
make up

# View logs
make logs

# Stop
make down

# Clean everything
make clean

# See all options
make help
```

## Common Issues

### Port already in use

If ports 3000, 5000, or 5432 are already in use:

```bash
# Find what's using the port
sudo lsof -i :5000

# Kill it or change ports in docker-compose.yml
```

### Cannot connect to Docker daemon

```bash
# Start Docker service (Linux)
sudo systemctl start docker

# Or restart
sudo systemctl restart docker
```

### Permission denied

```bash
# Add your user to docker group (Linux)
sudo usermod -aG docker $USER
# Then logout and login again
```

## Next Steps

1. **Read the README** - Comprehensive guide: `README.md`
2. **Try exercises** - Hands-on learning: `EXERCISES.md`
3. **Network reference** - Quick commands: `NETWORKING_GUIDE.md`
4. **Experiment** - Try different network configurations

## Learning Path

1. ✅ **Start here** - Get it running (You are here!)
2. 📚 **Read README.md** - Understand the architecture
3. 🎯 **Do EXERCISES.md** - Hands-on practice (highly recommended!)
4. 📖 **Reference NETWORKING_GUIDE.md** - Command reference
5. 🔧 **Experiment** - Try different configurations

## Useful Commands

```bash
# See all containers
docker ps

# See networks
docker network ls

# Inspect a network
docker network inspect docker-networking-multi-container_app-network

# Get container IP
docker inspect docker-net-backend --format='{{.NetworkSettings.IPAddress}}'

# Enter a container
docker exec -it docker-net-backend sh

# View resource usage
docker stats

# Clean up everything
docker-compose down -v
docker system prune -a
```

## Architecture Overview

```
┌──────────────────────────────────────────────┐
│               Docker Host                    │
│                                              │
│  ┌────────────────────────────────────────┐ │
│  │      app-network (Bridge)              │ │
│  │                                        │ │
│  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ │ │
│  │  │Frontend │ │ Backend │ │   DB    │ │ │
│  │  │ (Nginx) │→│(Express)│→│ (PG)    │ │ │
│  │  └────┬────┘ └────┬────┘ └────┬────┘ │ │
│  │       │           │           │      │ │
│  └───────┼───────────┼───────────┼──────┘ │
│          │           │           │        │
│     port:3000   port:5000   port:5432     │
└──────────────────────────────────────────────┘
           ▼           ▼           ▼
      localhost:3000  :5000     :5432
```

## Support

If you run into issues:

1. Check `docker-compose logs -f` for errors
2. Read the README.md troubleshooting section
3. Verify all containers are running: `docker ps`
4. Check network connectivity: `make test-network`

Happy learning! 🐳

