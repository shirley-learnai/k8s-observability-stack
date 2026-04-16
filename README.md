# Kubernetes Observability Stack

Production-grade Kubernetes manifests + Prometheus/Grafana monitoring for microservice architectures.

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Kubernetes Cluster                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────────────────┐  │
│  │   Ingress   │───▶│ Audit Svc   │───▶│        MySQL           │  │
│  │   (NGINX)   │    │  (HPA: 2-10)│    │     (StatefulSet)      │  │
│  └─────────────┘    └─────────────┘    └─────────────────────────┘  │
│                           │                                        │
│                           ▼                                        │
│                    ┌─────────────┐    ┌─────────────┐              │
│                    │    Kafka    │───▶│Notification │              │
│                    │ (1 Broker)  │    │  Service    │              │
│                    └─────────────┘    │ (HPA: 2-10) │              │
│                           │           └─────────────┘              │
│                           │                                        │
│                           ▼                                        │
├─────────────────────────────────────────────────────────────────────┤
│                      Monitoring Stack                               │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────────────────┐  │
│  │ Prometheus │◀───│   Pods      │    │       Grafana           │  │
│  │ (Scrape 15s│    │  (Metrics)  │    │  (Dashboards + Alerts)  │  │
│  └─────────────┘    └─────────────┘    └─────────────────────────┘  │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

## 📦 What's Included

| Component | Description |
|-----------|-------------|
| **Kubernetes Manifests** | Production-ready Deployments, Services, HPA, Ingress |
| **Kustomize Overlays** | Dev (1 replica) & Prod (3 replicas) environments |
| **Prometheus** | Metrics collection with auto-discovery |
| **Grafana** | Pre-built banking services dashboard |
| **Docker Compose** | Local development alternative |

## 🚀 Quick Start

### Option 1: Kubernetes (Minikube/Kind)

```bash
# Start cluster
minikube start

# Deploy dev environment
./scripts/deploy.sh dev

# Or production
./scripts/deploy.sh prod

# Check status
kubectl get pods -n banking
kubectl get pods -n monitoring
```

### Option 2: Docker Compose (Local Development)

```bash
# Start monitoring stack
docker-compose -f docker-compose-monitoring.yml up -d

# Access
# - Prometheus: http://localhost:9090
# - Grafana: http://localhost:3000 (admin/admin123)
```

## 📊 Monitoring Dashboards

### Pre-built Panels

| Panel | Metric | Alert Threshold |
|-------|--------|----------------|
| Request Rate | `rate(http_requests_total[5m])` | > 1000 rps |
| Response Time (p95) | `histogram_quantile(0.95, ...)` | > 500ms |
| Error Rate | `rate(http_requests_errors[5m])` | > 1% |
| CPU/Memory | `container_memory_usage_bytes` | > 80% |
| Pod Distribution | `kube_pod_info` | N/A |

### Key Grafana Dashboards

1. **Banking Services Overview** — Combined view of all microservices
2. **Audit Service Metrics** — Request rate, latency, error rate
3. **Notification Service Metrics** — Message throughput, delivery status
4. **Kubernetes Resources** — Pod count, node resources, PVC usage

## 📁 Project Structure

```
k8s-observability-stack/
├── k8s/
│   ├── base/                           # Base Kubernetes manifests
│   │   ├── namespace.yaml
│   │   ├── configmap.yaml
│   │   ├── mysql-deployment.yaml
│   │   ├── zookeeper-deployment.yaml
│   │   ├── kafka-deployment.yaml
│   │   ├── audit-service-deployment.yaml
│   │   ├── notification-service-deployment.yaml
│   │   └── ingress.yaml
│   └── overlays/                       # Environment-specific
│       ├── dev/                        # Dev: 1 replica, debug logs
│       └── prod/                       # Prod: 3 replicas, HPA tuned
├── monitoring/                         # Prometheus + Grafana
│   ├── prometheus-config.yaml         # Scrape configs
│   ├── prometheus-deployment.yaml
│   ├── grafana-deployment.yaml
│   ├── grafana-datasources.yaml
│   ├── grafana-dashboards.yaml
│   └── banking-services-dashboard.json
├── scripts/
│   ├── deploy.sh                      # K8s deployment script
│   ├── build-images.sh                # Build & push Docker images
│   └── deploy-docker-compose.sh       # Docker Compose alternative
├── docker-compose-monitoring.yml
└── README.md
```

## 🔧 Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SPRING_DATASOURCE_URL` | `jdbc:mysql://mysql:3306/audit_db` | MySQL connection |
| `SPRING_KAFKA_BOOTSTRAP_SERVERS` | `kafka:9092` | Kafka broker |
| `PROMETHEUS_RETENTION` | `15d` | Metrics retention |
| `GRAFANA_ADMIN_PASSWORD` | `admin123` | Grafana password |

### Resource Limits

| Service | CPU Request | CPU Limit | Memory |
|---------|-------------|-----------|--------|
| MySQL | 250m | 500m | 1Gi |
| Kafka | 250m | 500m | 1Gi |
| Audit Service | 250m | 500m | 1Gi |
| Notification Service | 100m | 250m | 512Mi |
| Prometheus | 250m | 500m | 1Gi |
| Grafana | 100m | 250m | 512Mi |

## 📈 Scaling

### Horizontal Pod Autoscaler (HPA)

```yaml
# audit-service HPA
minReplicas: 2
maxReplicas: 10
metrics:
- type: Resource
  resource:
    name: cpu
    target:
      type: Utilization
      averageUtilization: 70
```

### Manual Scaling

```bash
# Scale audit service
kubectl scale deployment audit-service --replicas=5 -n banking

# Scale notification service
kubectl scale deployment notification-service --replicas=5 -n banking
```

## 🔍 Troubleshooting

```bash
# Check pod logs
kubectl logs -f deployment/audit-service -n banking

# Check all pods
kubectl get pods -n banking -o wide

# Check events
kubectl get events -n banking --sort-by='.lastTimestamp'

# Port forward for local access
kubectl port-forward svc/audit-service 8081:8081 -n banking
kubectl port-forward svc/prometheus 9090:9090 -n monitoring
kubectl port-forward svc/grafana 3000:3000 -n monitoring
```

## 🔐 Security

- [ ] Enable RBAC
- [ ] Use Secrets for credentials
- [ ] Enable TLS on Ingress
- [ ] Network policies to restrict pod-to-pod communication
- [ ] Pod Security Policies/Standards
- [ ] Regular vulnerability scanning

## 🚢 Deployment Checklist

- [ ] Build and push Docker images
- [ ] Update image tags in kustomization
- [ ] Run `./scripts/deploy.sh prod`
- [ ] Verify all pods are Running
- [ ] Check Prometheus targets
- [ ] Verify Grafana dashboards
- [ ] Test ingress endpoints

## 📚 References

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Prometheus Operator](https://prometheus-operator.dev/)
- [Grafana Kubernetes App](https://grafana.com/docs/grafana/latest/datasources/kubernetes/)
- [Kustomize Handbook](https://kubectl.docs.kubernetes.io/guides/introduction/kustomize/)
