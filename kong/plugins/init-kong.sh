#!/bin/bash

# Wait for Kong to start
echo "Waiting for Kong Admin API to be available..."
until curl -s http://kong:8001/status > /dev/null; do
  echo "Waiting for Kong Admin API..."
  sleep 2
done

echo "Setting up Kong services and routes..."

# Create services for each microservice
echo "Creating services..."

# Authentication Service
echo "Creating authentication service..."
curl -v -X POST http://kong:8001/services \
  --data name=authen-service \
  --data url=http://authen-service:3000

# Test Service
echo "Creating test service..."
curl -v -X POST http://kong:8001/services \
  --data name=test-service \
  --data url=http://test-service:3001

# Test2 Service
echo "Creating test2 service..."
curl -v -X POST http://kong:8001/services \
  --data name=test2-service \
  --data url=http://test2-service:3002

# Create routes
echo "Creating routes..."

# Authentication Service Route
echo "Creating authentication service route..."
curl -v -X POST http://kong:8001/services/authen-service/routes \
  --data name=authen-service-route \
  --data paths[]=/authen-service \
  --data strip_path=true

# Test Service Route
echo "Creating test service route..."
curl -v -X POST http://kong:8001/services/test-service/routes \
  --data name=test-service-route \
  --data paths[]=/test-service \
  --data strip_path=true

# Test2 Service Route
echo "Creating test2 service route..."
curl -v -X POST http://kong:8001/services/test2-service/routes \
  --data name=test2-service-route \
  --data paths[]=/test2-service \
  --data strip_path=true

# Enable JWT Auth Validator plugin for ALL services
echo "Enabling JWT Auth Validator plugin for all services..."

# For auth-service - ทุก request จะผ่าน validate
echo "Applying plugin to auth-service..."
curl -v -X POST http://kong:8001/services/authen-service/plugins \
  --data name=jwt-auth-validator

# For test-service
echo "Applying plugin to test-service..."
curl -v -X POST http://kong:8001/services/test-service/plugins \
  --data name=jwt-auth-validator

# For test2-service
echo "Applying plugin to test2-service..."
curl -v -X POST http://kong:8001/services/test2-service/plugins \
  --data name=jwt-auth-validator

echo "Kong initialization completed."