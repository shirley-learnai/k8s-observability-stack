#!/bin/bash
# Deploy Banking Services to Kubernetes

set -e

echo "=========================================="
echo "  Banking Services K8s Deployment"
echo "=========================================="

# Check prerequisites
command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed."; exit 1; }
command -v kustomize >/dev/null 2>&1 || { echo "kustomize is required but not installed."; exit 1; }

ENV=${1:-dev}
NAMESPACE="banking"

echo "Deploying environment: $ENV"

# Apply monitoring stack first
echo "Deploying monitoring stack..."
kubectl apply -f monitoring/namespace.yaml
kubectl apply -f monitoring/prometheus-config.yaml
kubectl apply -f monitoring/prometheus-deployment.yaml
kubectl apply -f monitoring/grafana-deployment.yaml
kubectl apply -f monitoring/grafana-datasources.yaml
kubectl apply -f monitoring/grafana-dashboards.yaml

# Deploy banking services using kustomize
echo "Deploying banking services..."
kubectl apply -k k8s/overlays/$ENV

# Wait for pods to be ready
echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=mysql -n $NAMESPACE --timeout=120s
kubectl wait --for=condition=ready pod -l app=zookeeper -n $NAMESPACE --timeout=120s
kubectl wait --for=condition=ready pod -l app=kafka -n $NAMESPACE --timeout=120s
kubectl wait --for=condition=ready pod -l app=audit-service -n $NAMESPACE --timeout=180s
kubectl wait --for=condition=ready pod -l app=notification-service -n $NAMESPACE --timeout=180s

echo ""
echo "=========================================="
echo "  Deployment Complete!"
echo "=========================================="
echo ""
echo "Services:"
echo "  - Audit Service:        http://localhost:8081"
echo "  - Notification Service: http://localhost:8082"
echo "  - Prometheus:           http://localhost:9090"
echo "  - Grafana:              http://localhost:3000"
echo ""
echo "Monitoring:"
kubectl get pods -n monitoring
echo ""
echo "Banking Services:"
kubectl get pods -n $NAMESPACE
