#!/bin/bash
# Deploy using Docker Compose (alternative to Kubernetes)

set -e

echo "Deploying Banking Services with Docker Compose..."

# Start infrastructure
docker-compose -f infrastructure.yml up -d

# Wait for MySQL to be ready
echo "Waiting for MySQL..."
sleep 15

# Deploy services
docker-compose -f docker-compose.yml up -d

echo ""
echo "Services deployed:"
echo "  - Audit Service:        http://localhost:8081"
echo "  - Notification Service: http://localhost:8082"
echo "  - MySQL:                localhost:3306"
echo "  - Kafka:                localhost:9092"
