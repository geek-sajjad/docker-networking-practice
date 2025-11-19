# 🎯 Docker Networking Hands-On Exercises

## Getting Started

Start the application before attempting exercises:

```bash
docker-compose up -d
```

---

## 📝 Exercise 1: Basic Network Inspection

**Objective**: Understand the default Docker network setup

**Tasks**:

1. List all Docker networks on your system
2. Identify the network created by docker-compose
3. Inspect the network and identify:
   - Network subnet
   - Gateway IP
   - Connected containers
4. Find the IP address of each container

**Commands to use**:

```bash
docker network ls
docker network inspect <network-name>
docker inspect <container> --format='{{.NetworkSettings.IPAddress}}'
```

**Questions**:

- What is the subnet of the app-network?
- What are the IP addresses of frontend, backend, and db?
- Can you identify the default gateway?

---

## 📝 Exercise 2: DNS Resolution

**Objective**: Understand Docker's built-in DNS service

**Tasks**:

1. Enter the backend container shell
2. Try to resolve the hostname 'db'
3. Try to resolve the hostname 'frontend'
4. Check the DNS configuration inside the container
5. Try to ping the database using its service name

**Commands**:

```bash
docker exec -it docker-net-backend sh
nslookup db
nslookup frontend
cat /etc/resolv.conf
ping db
exit
```

**Questions**:

- What IP address does 'db' resolve to?
- What is the DNS server address in /etc/resolv.conf?
- Can you ping the services by name? Why or why not?

---

## 📝 Exercise 3: Port Mapping Analysis

**Objective**: Understand how Docker maps ports from containers to the host

**Tasks**:

1. List all running containers with their port mappings
2. Identify which host ports map to which container ports
3. Try accessing each service from your host machine
4. Try accessing the backend from inside the frontend container

**Commands**:

```bash
docker ps
docker port docker-net-backend
docker port docker-net-frontend
docker port docker-net-db
curl http://localhost:5000/api/health
curl http://localhost:3000
docker exec docker-net-frontend curl http://backend:5000/api/health
```

**Questions**:

- Why can you access services using localhost from the host?
- Why can containers access each other without using localhost?
- What would happen if you didn't map ports?

---

## 📝 Exercise 4: Container-to-Container Communication

**Objective**: Test connectivity between containers

**Tasks**:

1. From the backend container, check connectivity to the database
2. From the frontend container, check connectivity to the backend
3. Try to directly connect from frontend to database (should work on default setup)
4. Test the actual application flow by creating a user

**Commands**:

```bash
docker exec docker-net-backend nc -zv db 5432
docker exec docker-net-backend psql -h db -U postgres -d dockernetworking -c "SELECT 1;"
docker exec docker-net-frontend nc -zv backend 5000
curl -X POST http://localhost:5000/api/users \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@test.com"}'
```

**Questions**:

- Why does nc (netcat) work for testing connectivity?
- How does the backend know where to find the database?
- What role does DNS play in this communication?

---

## 📝 Exercise 5: Network Isolation

**Objective**: Understand network segmentation for security

**Tasks**:

1. Stop the default setup: `docker-compose down`
2. Start the multi-network setup: `docker-compose -f docker-compose.multi-network.yml up -d`
3. Try to ping the database from the frontend
4. Try to ping the backend from the frontend
5. Try to ping the database from the backend

**Commands**:

```bash
docker-compose down
docker-compose -f docker-compose.multi-network.yml up -d
docker exec docker-net-frontend-multi ping -c 3 db
docker exec docker-net-frontend-multi ping -c 3 backend
docker exec docker-net-backend-multi ping -c 3 db
```

**Questions**:

- Why can't the frontend reach the database directly?
- How does the backend access both frontend and database?
- What are the security benefits of this architecture?

---

## 📝 Exercise 6: Custom Network Creation

**Objective**: Learn to create and manage custom networks

**Tasks**:

1. Create a new custom bridge network named 'test-network'
2. Create the network with a specific subnet: 172.30.0.0/16
3. Run a test nginx container on this network
4. Run another alpine container on the same network
5. Test connectivity between them
6. Clean up (remove containers and network)

**Commands**:

```bash
docker network create test-network
docker network create --subnet=172.30.0.0/16 test-network-custom
docker run -d --name test-nginx --network test-network nginx:alpine
docker run -d --name test-alpine --network test-network alpine sleep 3600
docker exec test-alpine ping -c 3 test-nginx
docker exec test-alpine wget -O- http://test-nginx
docker rm -f test-nginx test-alpine
docker network rm test-network test-network-custom
```

**Questions**:

- How do containers on the same custom network discover each other?
- What's the difference between the default bridge and custom bridges?
- Can containers on different custom networks communicate by default?

---

## 📝 Exercise 7: Network Troubleshooting

**Objective**: Practice debugging network issues

**Scenario**: The frontend reports it cannot connect to the backend.

**Tasks**:

1. Check if the backend container is running
2. Verify the backend is listening on the correct port
3. Check if frontend and backend are on the same network
4. Test connectivity from frontend to backend
5. Check backend logs for errors
6. Verify DNS resolution works

**Commands**:

```bash
docker ps | grep backend
docker exec docker-net-backend netstat -tlnp
docker inspect docker-net-frontend | jq '.[0].NetworkSettings.Networks'
docker inspect docker-net-backend | jq '.[0].NetworkSettings.Networks'
docker exec docker-net-frontend nc -zv backend 5000
docker logs docker-net-backend
docker exec docker-net-frontend nslookup backend
```

**Questions**:

- What are the most common causes of connectivity issues?
- How can you verify a service is listening on a port?
- Why is DNS resolution important for troubleshooting?

---

## 📝 Exercise 8: Simulating Network Failures

**Objective**: Understand service behavior during network issues

**Tasks**:

1. Disconnect the backend from the network
2. Try to access the API from the host
3. Check the frontend behavior
4. Reconnect the backend to the network
5. Verify services recover automatically

**Commands**:

```bash
docker network disconnect docker-networking-multi-container_app-network docker-net-backend
curl http://localhost:5000/api/health
# Check frontend in browser at http://localhost:3000
docker network connect docker-networking-multi-container_app-network docker-net-backend
curl http://localhost:5000/api/health
```

**Questions**:

- What error message did you see?
- How did the frontend react to the backend being unavailable?
- What happens to existing connections when a container is disconnected?

---

## 📝 Exercise 9: Scaling and Load Balancing

**Objective**: Understand how Docker handles multiple instances

**Tasks**:

1. Scale the backend to 3 instances
2. Check how many backend containers are running
3. Try to connect to the backend multiple times
4. Observe which backend instance handles the request

**Commands**:

```bash
docker-compose up -d --scale backend=3
docker ps | grep backend
curl http://localhost:5000/api/network-info
curl http://localhost:5000/api/network-info
curl http://localhost:5000/api/network-info
```

**Questions**:

- How does Docker handle port conflicts when scaling?
- Does Docker automatically load balance between instances?
- What's the hostname of each backend instance?

---

## 📝 Exercise 10: Host Networking Mode

**Objective**: Understand host networking (Linux only)

⚠️ **Note**: This exercise only works on Linux hosts

**Tasks**:

1. Stop the default setup
2. Start with host networking mode
3. Check the network mode of containers
4. Compare performance with bridge networking
5. Understand the security implications

**Commands**:

```bash
docker-compose down
docker-compose -f docker-compose.host.yml up -d
docker inspect docker-net-backend-host --format='{{.HostConfig.NetworkMode}}'
docker exec docker-net-backend-host ip addr
# Compare with host
ip addr
curl http://localhost:5000/api/health
```

**Questions**:

- What's the difference in network interfaces?
- Why is host networking faster?
- What are the security trade-offs?

---

## 📝 Exercise 11: Network Performance Testing

**Objective**: Measure network performance

**Tasks**:

1. Install network testing tools
2. Test bandwidth between containers
3. Measure latency between services
4. Compare bridge vs host networking performance

**Commands**:

```bash
# Install tools
docker exec docker-net-backend apk add --no-cache iperf3 curl

# Latency test
docker exec docker-net-backend sh -c "time curl -s http://db:5432 > /dev/null"

# Multiple requests
for i in {1..100}; do
  curl -s http://localhost:5000/api/health > /dev/null
done
```

**Questions**:

- What's the average latency between services?
- How does container networking affect performance?
- When should you use host networking?

---

## 📝 Exercise 12: External Network Access

**Objective**: Understand container access to external networks

**Tasks**:

1. Try accessing an external API from a container
2. Check the container's public IP
3. Understand how Docker handles outbound traffic
4. Test DNS resolution for external domains

**Commands**:

```bash
docker exec docker-net-backend curl https://api.github.com
docker exec docker-net-backend curl https://ifconfig.me
docker exec docker-net-backend nslookup github.com
docker exec docker-net-backend ping -c 3 8.8.8.8
```

**Questions**:

- Can containers access the internet by default?
- What IP address do external services see?
- How does Docker handle NAT for outbound connections?

---

## 🎓 Bonus Challenge: Complete Application Network Design

**Objective**: Design a production-ready network architecture

**Scenario**: You're deploying a microservices application with:

- Public-facing web frontend
- Internal API gateway
- Multiple backend services
- Database cluster (primary + replica)
- Cache layer (Redis)
- Message queue (RabbitMQ)

**Tasks**:

1. Design the network architecture with multiple networks
2. Determine which services should communicate with each other
3. Decide which ports should be exposed to the host
4. Implement network isolation for security
5. Create a docker-compose.yml for this architecture

**Requirements**:

- Frontend can only access API gateway
- API gateway can access all backend services
- Backend services can access database and cache
- Database replica can only be accessed by backend
- Message queue is internal only

---

## 📊 Self-Assessment Checklist

After completing these exercises, you should be able to:

- [ ] Explain what a Docker network is
- [ ] Create and manage custom networks
- [ ] Understand DNS resolution in Docker
- [ ] Configure port mappings correctly
- [ ] Troubleshoot connectivity issues
- [ ] Implement network isolation
- [ ] Understand different network drivers
- [ ] Design secure multi-tier architectures
- [ ] Use docker-compose networking features
- [ ] Measure and optimize network performance

---

## 🚀 Next Steps

1. **Practice with real applications**: Deploy your own multi-container apps
2. **Learn Docker Swarm**: Explore overlay networks for multi-host setups
3. **Study Kubernetes**: Advanced networking with CNI plugins
4. **Read about Service Mesh**: Istio, Linkerd for advanced scenarios
5. **Explore network policies**: Implement fine-grained access control

---

## 💡 Tips for Success

1. **Read error messages carefully** - They often tell you exactly what's wrong
2. **Use docker inspect liberally** - It's your best friend for debugging
3. **Draw network diagrams** - Visual representation helps understanding
4. **Experiment safely** - Use `docker-compose down -v` to clean up
5. **Read the logs** - `docker-compose logs -f` shows real-time activity

Happy learning! 🎉
