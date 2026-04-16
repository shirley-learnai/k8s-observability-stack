#!/bin/bash
# Build and push Docker images to Docker Hub

set -e

REGISTRY=${1:-docker.io/hafeez-learn}

echo "Building Docker images..."

# Build audit-service
echo "Building audit-service..."
cd ../audit-notification-service/audit-service
docker build -t $REGISTRY/audit-service:latest .

# Build notification-service
echo "Building notification-service..."
cd ../notification-service
docker build -t $REGISTRY/notification-service:latest .

echo ""
echo "Pushing images to registry..."
docker push $REGISTRY/audit-service:latest
docker push $REGISTRY/notification-service:latest

echo ""
echo "Images pushed successfully!"
docker images | grep $REGISTRY
