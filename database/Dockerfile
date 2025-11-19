# Database Dockerfile - PostgreSQL with initialization script
FROM postgres:16-alpine

# Copy initialization script
# Scripts in /docker-entrypoint-initdb.d/ are automatically executed on first startup
COPY init.sql /docker-entrypoint-initdb.d/

# Set default environment variables
ENV POSTGRES_DB=dockernetworking
ENV POSTGRES_USER=postgres
ENV POSTGRES_PASSWORD=postgres

# Expose PostgreSQL port
EXPOSE 5432

