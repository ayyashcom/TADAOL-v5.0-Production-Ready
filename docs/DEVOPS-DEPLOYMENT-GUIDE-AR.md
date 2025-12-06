# 🚀 خطة التشغيل والنشر (DevOps & Deployment Plan)

## جدول المحتويات
1. [متطلبات البيئة](#متطلبات-البيئة)
2. [إعداد التطوير المحلي](#إعداد-التطوير-المحلي)
3. [بناء وتشغيل التطبيق](#بناء-وتشغيل-التطبيق)
4. [اختبار التطبيق](#اختبار-التطبيق)
5. [نشر في Staging](#نشر-في-staging)
6. [نشر في Production](#نشر-في-production)
7. [مراقبة وصيانة](#مراقبة-وصيانة)
8. [استكشاف الأخطاء](#استكشاف-الأخطاء)

---

## متطلبات البيئة

### الحد الأدنى من المتطلبات
```
Operating System:
  - Windows 10/11 (Development)
  - Ubuntu 20.04+ (Production)
  - macOS 12+ (Development)

Hardware:
  Development:
    - CPU: 4+ cores
    - RAM: 8+ GB
    - Disk: 50+ GB SSD
  
  Production:
    - CPU: 8+ cores (per instance)
    - RAM: 16+ GB (per instance)
    - Disk: 100+ GB SSD (per instance)
```

### البرامج المطلوبة

#### أدوات التطوير
```
✅ .NET 9.0 SDK
   Windows: https://dot.net/download
   Linux: sudo apt-get install dotnet-sdk-9.0
   Mac: brew install dotnet

✅ Node.js 18+
   https://nodejs.org/

✅ PostgreSQL 15+
   Windows: https://www.postgresql.org/download/windows/
   Linux: sudo apt-get install postgresql-15
   macOS: brew install postgresql@15

✅ Redis 7+
   Windows: https://github.com/microsoftarchive/redis/releases
   Linux: sudo apt-get install redis-server
   macOS: brew install redis

✅ Docker & Docker Compose
   https://www.docker.com/products/docker-desktop

✅ Git
   https://git-scm.com/

✅ IDE/Editor
   - Visual Studio 2022 (Recommended)
   - VS Code + extensions
   - JetBrains Rider
```

#### IDE Extensions (Visual Studio)
```
□ GitTools
□ Database.SqlServer (if using SQL Server)
□ Entity Framework Power Tools
□ CodeMetrics
□ SonarLint
□ GitHub Copilot
```

---

## إعداد التطوير المحلي

### خطوة 1: استنساخ المستودع
```powershell
# Open PowerShell as Administrator
cd C:\Projects
git clone https://github.com/ayyashcom/tadaol-platform.git
cd tadaol-platform
git checkout master
```

### خطوة 2: تثبيت الأدوات المطلوبة
```powershell
# التحقق من تثبيت الأدوات
dotnet --version          # يجب أن يكون 9.0+
node --version            # يجب أن يكون 18+
npm --version             # يجب أن يكون 9+
psql --version            # يجب أن يكون 15+
docker --version
docker-compose --version

# إذا لم تكن مثبتة، ثبتها من الروابط أعلاه
```

### خطوة 3: إعداد قاعدة البيانات
```powershell
# 🔧 الطريقة الأولى: استخدام Docker (موصى به)
cd tadaol-platform
docker-compose up -d db redis

# أو 🔧 الطريقة الثانية: تثبيت محلي
# تشغيل PostgreSQL
pg_ctl -D "C:\Program Files\PostgreSQL\15\data" start

# إنشاء قاعدة البيانات
psql -U postgres -h localhost
# في psql:
CREATE DATABASE tadaol_db;
CREATE USER tadaol_user WITH PASSWORD 'secure_password_123';
GRANT ALL PRIVILEGES ON DATABASE tadaol_db TO tadaol_user;
```

### خطوة 4: تهيئة البيانات
```powershell
# تطبيق Entity Framework migrations
cd src/Tadaol.API

# حذف migrations القديمة إن وجدت
Remove-Item -Recurse -Force Migrations

# إنشاء أول migration
dotnet ef migrations add InitialCreate

# تطبيق migrations على قاعدة البيانات
dotnet ef database update

# أو استخدام script
./scripts/setup-database.bat
```

### خطوة 5: إعداد متغيرات البيئة
```powershell
# في مجلد المشروع، أنشئ ملف .env

# نسخ من template
cp .env.example .env

# عدّل القيم في .env:
# المهم جداً:
DB_CONNECTION="Host=localhost;Database=tadaol_db;Username=postgres;Password=12345"
DB_PROVIDER="Npgsql"
REDIS_CONNECTION="localhost:6379"

JWT_SECRET="your-super-secret-key-change-in-production-32-chars-min"
JWT_EXPIRY_HOURS="24"

BINANCE_API_KEY="your-binance-api-key"
BINANCE_SECRET_KEY="your-binance-secret-key"

ASPNETCORE_ENVIRONMENT="Development"
```

### خطوة 6: استعادة الـ NuGet packages
```powershell
cd src/Tadaol.API
dotnet restore

# أو من مجلد المشروع الرئيسي
dotnet restore
```

---

## بناء وتشغيل التطبيق

### تشغيل Backend

#### الطريقة 1: من Visual Studio
```
1. فتح TadaolTradingPlatform.sln
2. تعيين Tadaol.API كـ Startup Project
3. اختيار https (development)
4. اضغط F5 أو Ctrl+F5
5. البرنامج سيفتح على https://localhost:7001
```

#### الطريقة 2: من Terminal
```powershell
cd src/Tadaol.API
dotnet run --configuration Debug

# النتيجة:
# Listening on:
#   http://localhost:5001
#   https://localhost:7001
```

#### الطريقة 3: Docker
```powershell
docker-compose up -d api

# تحقق من السجلات
docker logs -f tadaol-api
```

### تشغيل Frontend

```powershell
cd TadaolFrontend

# تثبيت الـ dependencies
npm install

# تشغيل development server
npm start

# سيفتح على http://localhost:3000
```

### التحقق من التشغيل
```powershell
# اختبر Backend
curl https://localhost:7001/health

# اختبر Frontend
curl http://localhost:3000

# اختبر Database
psql -h localhost -U postgres -d tadaol_db -c "SELECT 1;"

# اختبر Redis
redis-cli ping
# يجب أن تحصل على: PONG
```

---

## اختبار التطبيق

### اختبار الوحدة (Unit Tests)
```powershell
# تشغيل جميع الاختبارات
dotnet test --configuration Release

# تشغيل اختبارات محددة
dotnet test --filter "Category=Domain"

# مع coverage
dotnet test /p:CollectCoverage=true
```

### الاختبارات اليدوية (Manual Testing)

#### اختبار الـ API
```powershell
# استخدام Postman أو curl

# 1. التسجيل
curl -X POST https://localhost:7001/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Password123!",
    "firstName": "Test",
    "lastName": "User"
  }'

# النتيجة المتوقعة: Status 200 مع JWT token

# 2. تسجيل الدخول
curl -X POST https://localhost:7001/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "Password123!"
  }'

# 3. الحصول على الحسابات
curl -X GET https://localhost:7001/api/accounts \
  -H "Authorization: Bearer YOUR_TOKEN"

# 4. إنشاء طلب
curl -X POST https://localhost:7001/api/orders \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "accountId": "guid-here",
    "symbol": "BTCUSDT",
    "side": "Buy",
    "type": "Limit",
    "price": 45000,
    "quantity": 0.1
  }'
```

#### اختبار الـ WebSocket
```javascript
// من console في Browser
const socket = io('https://localhost:7001', {
  auth: {
    token: 'YOUR_JWT_TOKEN'
  }
});

socket.on('OrderUpdated', (order) => {
  console.log('Order updated:', order);
});

socket.emit('SubscribeToAccount', { accountId: 'guid-here' });
```

#### اختبار الـ UI
```
1. افتح http://localhost:3000
2. سجل حسابك الجديد
3. اختبر المعلومات الأساسية:
   □ Dashboard loads
   □ Real-time data updates
   □ Can create an order
   □ Order appears in list
   □ Chart updates in real-time
4. اختبر Navigation:
   □ All menus work
   □ Links navigate correctly
```

---

## نشر في Staging

### المتطلبات الأساسية
```
- AWS Account أو Google Cloud Account
- Database instance (RDS / CloudSQL)
- Redis instance (ElastiCache / Memorystore)
- Docker Registry (Docker Hub أو ECR)
- Kubernetes cluster (EKS / GKE) أو Docker Swarm
```

### الخطوات

#### 1. إعداد قاعدة البيانات في السحابة
```bash
# على AWS
aws rds create-db-instance \
  --db-instance-identifier tadaol-staging-db \
  --db-instance-class db.t3.micro \
  --engine postgres \
  --master-username postgres \
  --allocated-storage 20 \
  --publicly-accessible false

# احصل على الـ endpoint
aws rds describe-db-instances \
  --query 'DBInstances[0].Endpoint.Address'
```

#### 2. بناء Docker Image
```bash
# من مجلد المشروع الرئيسي
docker build -f src/Tadaol.API/Dockerfile \
  -t tadaol-api:staging \
  -t tadaol-api:staging-$(date +%Y%m%d-%H%M%S) \
  .

# رفع إلى Registry
docker tag tadaol-api:staging your-registry/tadaol-api:staging
docker push your-registry/tadaol-api:staging
```

#### 3. نشر في Kubernetes
```bash
# إنشاء secrets
kubectl create secret generic tadaol-secrets \
  --from-literal=database-connection="your-connection-string" \
  --from-literal=jwt-secret="your-jwt-secret" \
  --from-literal=redis-connection="your-redis-connection" \
  -n staging

# تطبيق الـ deployments
kubectl apply -f k8s/api-deployment.yaml -n staging
kubectl apply -f k8s/ingress.yaml -n staging

# تحقق من الحالة
kubectl get deployments -n staging
kubectl logs -f deployment/tadaol-api -n staging
```

#### 4. اختبر البيئة الـ Staging
```bash
# احصل على الـ URL
kubectl get ingress -n staging

# اختبر الـ API
curl https://staging.tadaol.io/health

# اختبر database connection
curl https://staging.tadaol.io/api/health/db
```

---

## نشر في Production

### Pre-Production Checklist

#### الأمان 🔒
```
□ جميع secrets في Key Vault
□ Database backup configured
□ SSL/TLS certificates installed
□ WAF (Web Application Firewall) enabled
□ DDoS protection enabled
□ API rate limiting configured
□ CORS properly restricted
□ Security headers configured
□ Authentication tested
□ Authorization tested
```

#### الأداء 📈
```
□ Database indexed properly
□ Caching configured
□ CDN configured (for frontend)
□ Load balancer configured
□ Auto-scaling configured
□ Database replicas configured
□ Backup & recovery tested
□ Disaster recovery plan ready
```

#### الرصد والتنبيهات 📊
```
□ Logging configured
□ Metrics collection enabled
□ Dashboards created
□ Alerts configured
□ On-call rotation setup
□ Runbooks created
□ Escalation procedures defined
```

### نشر Canary (10% من traffic)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: tadaol-api-canary
spec:
  selector:
    app: tadaol-api
    version: canary
  ports:
    - port: 80

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tadaol-api-canary
spec:
  replicas: 1
  selector:
    matchLabels:
      app: tadaol-api
      version: canary
  template:
    metadata:
      labels:
        app: tadaol-api
        version: canary
    spec:
      containers:
      - name: tadaol-api
        image: tadaol-api:v1.0.0-new
        # ... rest of config
```

### نشر Blue-Green

```bash
# الـ Blue deployment (الحالي)
kubectl get deployment tadaol-api -n production

# الـ Green deployment (الجديد)
kubectl create deployment tadaol-api-green \
  --image=your-registry/tadaol-api:v1.0.0-new \
  -n production

# انتظر حتى يصبح جاهزاً
kubectl rollout status deployment/tadaol-api-green -n production

# اختبر الـ Green
kubectl port-forward svc/tadaol-api-green 8080:80 -n production
# اختبر على http://localhost:8080

# تبديل traffic من Blue إلى Green
kubectl patch service tadaol-api \
  -p '{"spec":{"selector":{"deployment":"green"}}}' \
  -n production

# حافظ على Blue للـ rollback إن لزم الأمر
# بعد التأكد من نجاح Green:
kubectl delete deployment tadaol-api-blue -n production
```

---

## مراقبة وصيانة

### المؤشرات الرئيسية (KPIs)

#### الأداء
```
متوسط استجابة API:
  ✅ الهدف: < 200ms
  ⚠️  تنبيه: > 500ms
  🔴 حرج: > 1s

معدل الأخطاء:
  ✅ الهدف: < 0.1%
  ⚠️  تنبيه: > 0.5%
  🔴 حرج: > 1%

Uptime:
  ✅ الهدف: 99.9%
  ⚠️  تنبيه: < 99.5%

Database Connection Pool:
  ✅ الهدف: < 80% استخدام
  ⚠️  تنبيه: > 90%
```

#### الأمان
```
Failed login attempts:
  ⚠️  تنبيه: > 10 محاولات من نفس IP في 5 دقائق
  
SQL Injection attempts:
  🔴 حرج: أي محاولة
  
Unauthorized API access:
  ⚠️  تنبيه: > 100 طلب بدون token
```

### فحوصات الصحة (Health Checks)

```bash
# Health Check API
curl https://tadaol.io/health

# الاستجابة المتوقعة:
{
  "status": "healthy",
  "services": {
    "database": {
      "status": "ok",
      "responseTime": "45ms"
    },
    "redis": {
      "status": "ok",
      "responseTime": "2ms"
    },
    "binance_api": {
      "status": "ok",
      "responseTime": "150ms"
    }
  },
  "uptime": "15d 3h 22m",
  "version": "1.0.0"
}
```

### النسخ الاحتياطية

#### Database Backups
```bash
# إنشاء نسخة احتياطية يدوية
pg_dump -h prod-db.aws.com -U postgres tadaol_db \
  > backup_$(date +%Y%m%d_%H%M%S).sql

# الجدولة اليومية (cron job)
0 2 * * * pg_dump -h prod-db.aws.com -U postgres tadaol_db | \
  gzip > /backups/tadaol_$(date +\%Y\%m\%d).sql.gz
```

#### استعادة من النسخة الاحتياطية
```bash
psql -h prod-db.aws.com -U postgres tadaol_db < backup.sql
```

### استكشاف الأخطاء (Troubleshooting)

#### مشكلة: API بطيء جداً

```bash
# 1. تحقق من الاتصال بقاعدة البيانات
kubectl exec -it deployment/tadaol-api -n production -- \
  /bin/bash -c "psql -h postgres-service -U postgres -d tadaol_db -c 'SELECT 1;'"

# 2. تحقق من استخدام الموارد
kubectl top pods -n production
kubectl top nodes

# 3. تحقق من السجلات
kubectl logs -f deployment/tadaol-api -n production | grep -i "error\|slow\|timeout"

# 4. حلل استعلامات قاعدة البيانات البطيئة
# في PostgreSQL:
SELECT query, mean_time, calls 
FROM pg_stat_statements 
ORDER BY mean_time DESC 
LIMIT 10;

# 5. أضف indexes إذا لزم الأمر
CREATE INDEX idx_orders_account_created 
ON orders(account_id, created_at) 
WHERE status = 'Filled';
```

#### مشكلة: Database Connection Pool Exhausted

```csharp
// في Startup
services.AddDbContext<TadaolDbContext>(options =>
    options.UseNpgsql(connectionString, npgsqlOptions =>
    {
        npgsqlOptions.CommandTimeout(30);
        npgsqlOptions.EnableRetryOnFailure(3);
    }));

// في appsettings.json
{
  "ConnectionStrings": {
    "Default": "Host=...;Max Pool Size=20;Min Pool Size=5;"
  }
}
```

#### مشكلة: Memory Leak

```bash
# قياس استخدام الذاكرة على الوقت
kubectl top pods deployment/tadaol-api -n production --containers

# إذا زادت الذاكرة بشكل مستمر:
# 1. تحقق من open connections
# 2. تحقق من cached objects
# 3. قم برمي الـ pod وأعد تشغيله
kubectl rollout restart deployment/tadaol-api -n production
```

---

## مهام الصيانة الدورية

### يومياً 📅
```
□ فحص السجلات عن أخطاء
□ التحقق من uptime
□ التحقق من معدل الأخطاء
□ التحقق من أداء البيانات
```

### أسبوعياً 📊
```
□ تحليل الأداء الأسبوعية
□ مراجعة استخدام الموارد
□ فحص النسخ الاحتياطية
□ تحديث الـ certificates إذا كانت قريبة من الانتهاء
□ مراجعة سجلات الأمان
```

### شهرياً 📈
```
□ تحليل الأداء الشهري
□ تحديث التبعيات
□ اختبار Disaster Recovery
□ مراجعة والتحقق من النسخ الاحتياطية
□ تحديث الأمان والـ patches
□ مراجعة التكاليف والموارد
```

---

## قائمة مراجعة التشغيل النهائية

### قبل النشر في Production

```
الاختبارات:
  ✅ جميع Unit Tests تمر
  ✅ Integration Tests تمر
  ✅ E2E Tests تمر
  ✅ Performance tests OK
  ✅ Security tests OK
  ✅ Load tests (1000 req/sec) OK

التوثيق:
  ✅ README محدث
  ✅ API docs كامل
  ✅ Deployment guide موجود
  ✅ Runbooks موجودة
  ✅ Architecture documented

الأمان:
  ✅ No hardcoded secrets
  ✅ All deps updated
  ✅ Security scan passed
  ✅ Rate limiting enabled
  ✅ CORS configured
  ✅ WAF configured

التنظيم:
  ✅ Monitoring configured
  ✅ Logging configured
  ✅ Alerts configured
  ✅ Backup configured
  ✅ Disaster recovery tested

Performance:
  ✅ Database optimized
  ✅ Caching configured
  ✅ CDN configured
  ✅ Auto-scaling configured
  ✅ Load balancing configured
```

---

**Document Version**: 1.0
**Last Updated**: November 21, 2025
**Status**: Ready for Implementation
**Contact**: DevOps Team
