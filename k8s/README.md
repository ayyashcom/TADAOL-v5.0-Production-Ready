# TADAOL Kubernetes Deployment

## Overview
هذه الملفات تحتوي على تكوينات Kubernetes لنشر TADAOL في بيئة الإنتاج مع التوسع الأفقي.

## Files
- `api-deployment.yaml`: API deployment مع 3 replicas و resource limits

## Deployment Commands

### 1. Apply Kubernetes manifests
```bash
kubectl apply -f k8s/
```

### 2. Create database secret
```bash
kubectl create secret generic db-secret \
  --from-literal=connection="Host=postgres-service;Database=tadaol_db;Username=postgres;Password=your-password"
```

### 3. Check deployment status
```bash
kubectl get pods
kubectl get services
kubectl logs deployment/tadaol-api
```

## Scaling
### Horizontal scaling
```bash
kubectl scale deployment tadaol-api --replicas=5
```

### Auto-scaling (optional)
```bash
kubectl autoscale deployment tadaol-api --cpu-percent=70 --min=3 --max=10
```

## Monitoring
### Health checks
```bash
kubectl get pods -w
kubectl describe pod <pod-name>
```

### Logs
```bash
kubectl logs -f deployment/tadaol-api
```

## Resource Requirements
- **Memory**: 250Mi - 500Mi per pod
- **CPU**: 250m - 500m per pod
- **Replicas**: 3 (horizontal scaling ready)

## Production Considerations
1. Configure Ingress for SSL termination
2. Set up persistent volumes for database
3. Configure network policies
4. Enable RBAC for security
5. Set up monitoring with Prometheus/Grafana
