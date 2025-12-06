# TADAOL Deployment Guide

## 🚀 Deployment Overview

This guide covers deployment options for TADAOL trading platform across different environments.

## 📋 Prerequisites

### System Requirements

#### Minimum Requirements
- **CPU**: 2 cores
- **RAM**: 4GB
- **Storage**: 50GB SSD
- **Network**: 100 Mbps
- **OS**: Ubuntu 20.04+ / Windows Server 2019+

#### Recommended Requirements
- **CPU**: 4 cores
- **RAM**: 8GB
- **Storage**: 100GB SSD
- **Network**: 1 Gbps
- **OS**: Ubuntu 22.04 LTS

#### External Dependencies
- **PostgreSQL**: 14+ or SQL Server 2019+
- **Redis**: 6+
- **Docker**: 20.10+ (for containerized deployment)
- **Kubernetes**: 1.24+ (for cluster deployment)

## 🐳 Docker Deployment

### Quick Start with Docker Compose

```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:14
    environment:
      POSTGRES_DB: tadaol_production
      POSTGRES_USER: tadaol_user
      POSTGRES_PASSWORD: secure_password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./scripts/init-db.sql:/docker-entrypoint-initdb.d/init.sql
    networks:
      - tadaol-network

  redis:
    image: redis:6-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    networks:
      - tadaol-network

  api:
    build:
      context: .
      dockerfile: src/Tadaol.API/Dockerfile
    environment:
      - ASPNETCORE_ENVIRONMENT=Production
      - ConnectionStrings__DefaultConnection=Host=postgres;Database=tadaol_production;Username=tadaol_user;Password=secure_password;
      - Redis__ConnectionString=redis:6379
    ports:
      - "7001:80"
    depends_on:
      - postgres
      - redis
    networks:
      - tadaol-network

  frontend:
    build:
      context: ./TadaolFrontend
      dockerfile: Dockerfile
    ports:
      - "3000:80"
    depends_on:
      - api
    networks:
      - tadaol-network

volumes:
  postgres_data:
  redis_data:

networks:
  tadaol-network:
    driver: bridge
```

### Deployment Commands

```bash
# 1. Clone repository
git clone <repository-url>
cd TADAOL-Conversion

# 2. Configure environment
cp .env.example .env
# Edit .env with your settings

# 3. Build and start services
docker-compose up -d

# 4. Run database migrations
docker-compose exec api dotnet ef database update

# 5. Verify deployment
curl http://localhost:7001/health
```

## ☸️ Kubernetes Deployment

### Namespace and ConfigMaps

```yaml
# k8s/namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: tadaol

---
# k8s/configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: tadaol-config
  namespace: tadaol
data:
  ASPNETCORE_ENVIRONMENT: "Production"
  Redis__ConnectionString: "redis-service:6379"
  ConnectionStrings__DefaultConnection: "Host=postgres-service;Database=tadaol_production;Username=tadaol_user;Password=secure_password;"

---
# k8s/secret.yaml
apiVersion: v1
kind: Secret
metadata:
  name: tadaol-secrets
  namespace: tadaol
type: Opaque
data:
  JWT_SECRET: eW91ci1zdXBlci1zZWNyZXQtand0LWtleS1taW4tMjU2LWJpdHMtcHJvZHVjdGlvbg== # base64 encoded
  DB_PASSWORD: c2VjdXJlX3Bhc3N3b3Jk # base64 encoded
  BINANCE_API_KEY: <base64-encoded-api-key>
  BINANCE_SECRET_KEY: <base64-encoded-secret-key>
```

### Database Deployment

```yaml
# k8s/postgres.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
  namespace: tadaol
spec:
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
      - name: postgres
        image: postgres:14
        env:
        - name: POSTGRES_DB
          value: tadaol_production
        - name: POSTGRES_USER
          value: tadaol_user
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: tadaol-secrets
              key: DB_PASSWORD
        ports:
        - containerPort: 5432
        volumeMounts:
        - name: postgres-storage
          mountPath: /var/lib/postgresql/data
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
      volumes:
      - name: postgres-storage
        persistentVolumeClaim:
          claimName: postgres-pvc

---
apiVersion: v1
kind: Service
metadata:
  name: postgres-service
  namespace: tadaol
spec:
  selector:
    app: postgres
  ports:
  - port: 5432
    targetPort: 5432
  type: ClusterIP

---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: postgres-pvc
  namespace: tadaol
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
```

### API Deployment

```yaml
# k8s/api.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tadaol-api
  namespace: tadaol
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tadaol-api
  template:
    metadata:
      labels:
        app: tadaol-api
    spec:
      containers:
      - name: api
        image: tadaol/api:latest
        ports:
        - containerPort: 80
        envFrom:
        - configMapRef:
            name: tadaol-config
        - secretRef:
            name: tadaol-secrets
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health/live
            port: 80
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /health/ready
            port: 80
          initialDelaySeconds: 5
          periodSeconds: 5

---
apiVersion: v1
kind: Service
metadata:
  name: tadaol-api-service
  namespace: tadaol
spec:
  selector:
    app: tadaol-api
  ports:
  - port: 80
    targetPort: 80
  type: ClusterIP

---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: tadaol-api-hpa
  namespace: tadaol
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: tadaol-api
  minReplicas: 3
  maxReplicas: 20
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
```

### Ingress Configuration

```yaml
# k8s/ingress.yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: tadaol-ingress
  namespace: tadaol
  annotations:
    kubernetes.io/ingress.class: nginx
    cert-manager.io/cluster-issuer: letsencrypt-prod
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
    nginx.ingress.kubernetes.io/use-regex: "true"
spec:
  tls:
  - hosts:
    - api.tadaol.com
    - app.tadaol.com
    secretName: tadaol-tls
  rules:
  - host: api.tadaol.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: tadaol-api-service
            port:
              number: 80
  - host: app.tadaol.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: tadaol-frontend-service
            port:
              number: 80
```

### Deployment Commands

```bash
# 1. Apply all configurations
kubectl apply -f k8s/

# 2. Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=tadaol-api -n tadaol --timeout=300s

# 3. Check deployment status
kubectl get pods -n tadaol
kubectl get services -n tadaol

# 4. Run database migrations
kubectl exec -it deployment/tadaol-api -n tadaol -- dotnet ef database update

# 5. Verify deployment
kubectl logs -f deployment/tadaol-api -n tadaol
```

## 🖥️ Traditional Deployment

### Ubuntu/Debian Setup

```bash
#!/bin/bash
# deploy-ubuntu.sh

# Update system
sudo apt update && sudo apt upgrade -y

# Install dependencies
sudo apt install -y postgresql postgresql-contrib redis-server nginx

# Install .NET 9.0
wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
sudo apt-get update
sudo apt-get install -y aspnetcore-runtime-9.0

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Configure PostgreSQL
sudo -u postgres createdb tadaol_production
sudo -u postgres createuser tadaol_user
sudo -u postgres psql -c "ALTER USER tadaol_user PASSWORD 'secure_password';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE tadaol_production TO tadaol_user;"

# Configure Redis
sudo systemctl enable redis-server
sudo systemctl start redis-server

# Create application directory
sudo mkdir -p /opt/tadaol
sudo chown $USER:$USER /opt/tadaol

# Deploy application
cd /opt/tadaol
git clone <repository-url> .

# Build backend
cd src/Tadaol.API
dotnet publish -c Release -o /opt/tadaol/api

# Build frontend
cd ../../TadaolFrontend
npm install
npm run build

# Configure systemd service
sudo tee /etc/systemd/system/tadaol-api.service > /dev/null <<EOF
[Unit]
Description=TADAOL API
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/tadaol/api
ExecStart=/usr/bin/dotnet Tadaol.API.dll
Restart=always
RestartSec=10
KillSignal=SIGINT
SyslogIdentifier=tadaol-api
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=ConnectionStrings__DefaultConnection=Host=localhost;Database=tadaol_production;Username=tadaol_user;Password=secure_password;

[Install]
WantedBy=multi-user.target
EOF

# Configure Nginx
sudo tee /etc/nginx/sites-available/tadaol > /dev/null <<EOF
server {
    listen 80;
    server_name api.tadaol.com;

    location / {
        proxy_pass http://localhost:7001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}

server {
    listen 80;
    server_name app.tadaol.com;
    root /opt/tadaol/TadaolFrontend/build;
    index index.html;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    location /api {
        proxy_pass http://localhost:7001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
    }
}
EOF

# Enable site and restart services
sudo ln -s /etc/nginx/sites-available/tadaol /etc/nginx/sites-enabled/
sudo systemctl daemon-reload
sudo systemctl enable tadaol-api
sudo systemctl start tadaol-api
sudo systemctl restart nginx

# Run database migrations
cd /opt/tadaol/api
dotnet ef database update

echo "Deployment completed!"
echo "API: http://api.tadaol.com"
echo "Frontend: http://app.tadaol.com"
```

## 🔧 Configuration Management

### Environment Variables

```bash
# .env.production
# Database Configuration
ConnectionStrings__DefaultConnection=Host=localhost;Database=tadaol_production;Username=tadaol_user;Password=secure_password;
ConnectionStrings__Redis=localhost:6379

# JWT Configuration
JwtSettings__SecretKey=your-super-secret-jwt-key-min-256-bits-production
JwtSettings__Issuer=https://api.tadaol.com
JwtSettings__Audience=https://app.tadaol.com
JwtSettings__ExpirationMinutes=60

# External Services
BinanceSettings__ApiKey=your_binance_api_key
BinanceSettings__SecretKey=your_binance_secret_key
TelegramSettings__BotToken=your_telegram_bot_token
TelegramSettings__DefaultChatId=123456789

# Logging
Logging__LogLevel__Default=Information
Logging__LogLevel__Microsoft=Warning
Logging__LogLevel__System=Warning

# Performance
Performance__EnableDetailedLogging=false
Performance__SlowRequestThresholdMs=100

# AI Configuration
AI__ModelPath=/app/models/signal-model.zip
AI__EnableExplainability=true
AI__MinConfidenceThreshold=75
```

### Database Migration Scripts

```sql
-- scripts/init-db.sql
-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_orders_account_id ON orders(account_id);
CREATE INDEX IF NOT EXISTS idx_orders_symbol ON orders(symbol);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_trades_account_id ON trades(account_id);
CREATE INDEX IF NOT EXISTS idx_trades_symbol ON trades(symbol);
CREATE INDEX IF NOT EXISTS idx_trades_executed_at ON trades(executed_at);
CREATE INDEX IF NOT EXISTS idx_ai_actions_user_id ON ai_actions(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_actions_symbol ON ai_actions(symbol);
CREATE INDEX IF NOT EXISTS idx_trade_audit_order_id ON trade_audit(order_id);
CREATE INDEX IF NOT EXISTS idx_trade_audit_timestamp ON trade_audit(timestamp);

-- Create constraints
ALTER TABLE users ADD CONSTRAINT chk_users_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
ALTER TABLE accounts ADD CONSTRAINT chk_accounts_balance CHECK (balance >= 0);
ALTER TABLE orders ADD CONSTRAINT chk_orders_quantity CHECK (quantity > 0);
ALTER TABLE trades ADD CONSTRAINT chk_trades_quantity CHECK (quantity > 0);
ALTER TABLE ai_actions ADD CONSTRAINT chk_ai_actions_confidence CHECK (confidence >= 0 AND confidence <= 100);
```

## 📊 Monitoring Setup

### Prometheus Configuration

```yaml
# monitoring/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: 'tadaol-api'
    static_configs:
      - targets: ['localhost:7001']
    metrics_path: '/metrics'
    scrape_interval: 5s

  - job_name: 'postgres'
    static_configs:
      - targets: ['localhost:9187']

  - job_name: 'redis'
    static_configs:
      - targets: ['localhost:9121']

  - job_name: 'nginx'
    static_configs:
      - targets: ['localhost:9113']
```

### Grafana Dashboard

```json
{
  "dashboard": {
    "title": "TADAOL Trading Platform",
    "panels": [
      {
        "title": "API Response Time",
        "type": "graph",
        "targets": [
          {
            "expr": "histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))",
            "legendFormat": "95th percentile"
          },
          {
            "expr": "histogram_quantile(0.50, rate(http_request_duration_seconds_bucket[5m]))",
            "legendFormat": "50th percentile"
          }
        ]
      },
      {
        "title": "Orders per Minute",
        "type": "graph",
        "targets": [
          {
            "expr": "rate(orders_total[1m]) * 60",
            "legendFormat": "Orders/min"
          }
        ]
      },
      {
        "title": "Active Users",
        "type": "singlestat",
        "targets": [
          {
            "expr": "active_users_total",
            "legendFormat": "Active Users"
          }
        ]
      }
    ]
  }
}
```

## 🔒 Security Hardening

### SSL/TLS Setup

```bash
# Install Let's Encrypt
sudo apt install certbot python3-certbot-nginx

# Obtain SSL certificates
sudo certbot --nginx -d api.tadaol.com -d app.tadaol.com

# Auto-renewal
sudo crontab -e
# Add: 0 12 * * * /usr/bin/certbot renew --quiet
```

### Firewall Configuration

```bash
# UFW Firewall Rules
sudo ufw enable
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw deny 5432/tcp   # PostgreSQL (internal only)
sudo ufw deny 6379/tcp   # Redis (internal only)
```

### Security Headers

```nginx
# Add to Nginx configuration
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Referrer-Policy "no-referrer-when-downgrade" always;
add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
```

## 🔄 CI/CD Pipeline

### GitHub Actions

```yaml
# .github/workflows/deploy.yml
name: Deploy TADAOL

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - name: Setup .NET
      uses: actions/setup-dotnet@v3
      with:
        dotnet-version: 9.0.x
    - name: Restore dependencies
      run: dotnet restore
    - name: Build
      run: dotnet build --no-restore --configuration Release
    - name: Test
      run: dotnet test --no-build --configuration Release --verbosity normal

  deploy:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    steps:
    - uses: actions/checkout@v3
    - name: Deploy to Kubernetes
      run: |
        echo "${{ secrets.KUBECONFIG }}" | base64 -d > kubeconfig
        export KUBECONFIG=kubeconfig
        kubectl set image deployment/tadaol-api api=ghcr.io/your-org/tadaol/api:${{ github.sha }} -n tadaol
        kubectl rollout status deployment/tadaol-api -n tadaol
```

## 📋 Deployment Checklist

### Pre-Deployment Checklist

- [ ] Environment variables configured
- [ ] Database backup created
- [ ] SSL certificates obtained
- [ ] Firewall rules configured
- [ ] Monitoring setup complete
- [ ] Backup plan tested
- [ ] Rollback plan documented
- [ ] Performance baseline established

### Post-Deployment Checklist

- [ ] Health checks passing
- [ ] Database migrations applied
- [ ] SSL certificates valid
- [ ] Monitoring alerts configured
- [ ] Load balancing working
- [ ] Cache warming completed
- [ ] User acceptance testing passed
- [ ] Documentation updated

---

*Last Updated: November 10, 2025*
*Version: 1.0.0*
