#!/bin/bash

# Start all services with docker-compose
echo "Starting services..."
docker compose up -d

# Wait for Kong database and migrations to complete
echo "Waiting for Kong database to be ready..."
timeout=30
counter=0
until docker exec kong-database pg_isready -U kong > /dev/null 2>&1; do
  echo "Waiting for database connection... ($counter/$timeout)"
  sleep 2
  counter=$((counter + 2))
  if [ $counter -ge $timeout ]; then
    echo "ERROR: Kong database did not start within $timeout seconds"
    exit 1
  fi
done
echo "Kong database is ready!"

echo "Waiting for Kong to be fully initialized..."
timeout=60
counter=0
until curl -s http://localhost:8001/status > /dev/null; do
  echo "Waiting for Kong Admin API... ($counter/$timeout)"
  sleep 3
  counter=$((counter + 3))
  if [ $counter -ge $timeout ]; then
    echo "ERROR: Kong Admin API did not start within $timeout seconds"
    echo "Please check Kong logs: docker logs kong"
    exit 1
  fi
done

# Run the Kong initialization script in the Kong container
if docker exec kong /bin/sh -c "/usr/local/share/lua/5.1/kong/plugins/init-kong.sh"; then
  echo "Kong initialization completed successfully!"
else
  echo "ERROR: Kong initialization failed!"
  exit 1
fi

echo "Kong setup completed!"
echo "You can access:"
echo "- Kong Admin API: http://localhost:8001"
echo "- Kong Manager (GUI): http://localhost:8002"
echo "- Kong Proxy: http://localhost:8000"
echo ""
echo "Test your services:"
echo "1. Get a token from authentication service:"
echo "   curl -X POST http://localhost:8000/authen-service/auth/login -H \"Content-Type: application/json\" -d '{\"username\":\"john\",\"password\":\"changeme\"}'"
echo ""
echo "2. Access protected services with the token:"
echo "   curl -H \"Authorization: Bearer YOUR_TOKEN\" http://localhost:8000/test-service"
echo "   curl -H \"Authorization: Bearer YOUR_TOKEN\" http://localhost:8000/test2-service"