# 🚀 TADAOL v5.0 - دليل الإعداد السريع للمطورين

## 📋 نظرة عامة
**TADAOL v5.0** هو منصة تداول متقدمة مبنية بـ .NET 9.0 و React 18 مع بنية Clean Architecture و Domain-Driven Design.

---

## 🔧 المتطلبات الأساسية

### البرامج المطلوبة:
```bash
# .NET 9.0 SDK
dotnet --version

# Node.js 18+
node --version

# PostgreSQL 15+
psql --version

# Docker & Docker Compose
docker --version
docker-compose --version

# Git
git --version
```

---

## 🌐 البيئة والتكوين

### 1. ملفات البيئة الحيوية (.env)

#### **ملف `.env` الأساسي:**
```env
# 🗄️ قاعدة البيانات
DB_CONNECTION_STRING=postgresql://postgres:12345@localhost:5432/tadaol_db
DB_HOST=localhost
DB_PORT=5432
DB_NAME=tadaol_db
DB_USER=postgres
DB_PASSWORD=12345

# 🔐 المصادقة
JWT_SECRET=your-super-secret-jwt-key-here-change-in-production
JWT_EXPIRY_HOURS=24
BCRYPT_WORK_FACTOR=12

# 🌐 API Configuration
API_BASE_URL=http://localhost:7001
API_PORT=7001
API_HOST=localhost

# 🔗 الخدمات الخارجية
BINANCE_API_KEY=your-binance-api-key
BINANCE_SECRET_KEY=your-binance-secret-key
TELEGRAM_BOT_TOKEN=your-telegram-bot-token
TELEGRAM_CHAT_ID=your-telegram-chat-id

# 📊 Redis Cache
REDIS_CONNECTION_STRING=localhost:6379
REDIS_DEFAULT_DB=0

# 📱 Feature Flags
UNLEASH_API_URL=http://localhost:4242/api
UNLEASH_INSTANCE_ID=tadaol-dev-instance

# 📊 Observability
SEQ_URL=http://localhost:5341
PROMETHEUS_URL=http://localhost:9090
GRAFANA_URL=http://localhost:3000

# 🐳 Docker
DOCKER_REGISTRY=tadaol-registry
DOCKER_TAG=latest

# 📧 الإشعارات
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password

# 🎯 AI/ML Configuration
AI_MODEL_PATH=./models/
AI_CONFIDENCE_THRESHOLD=0.75
AI_UPDATE_INTERVAL_MINUTES=5

# 📈 Performance & Monitoring
MAX_CONCURRENT_REQUESTS=100
REQUEST_TIMEOUT_SECONDS=30
HEALTH_CHECK_INTERVAL_SECONDS=30
```

#### **ملف `.env.example` للنسخ:**
```env
# نسخ هذا الملف إلى .env واعدل القيم
cp .env.example .env
```

---

## 🚀 البورتات والخدمات

### **الخدمات المحلية والبورتات:**
| الخدمة | البورت | الرابط | الوصف |
|---------|--------|--------|--------|
| **API Backend** | 7001 | http://localhost:7001 | .NET Web API |
| **Frontend** | 3000 | http://localhost:3000 | React Application |
| **PostgreSQL** | 5432 | localhost:5432 | قاعدة البيانات |
| **Redis** | 6379 | localhost:6379 | التخزين المؤقت |
| **Swagger UI** | 7001 | http://localhost:7001/swagger | API Documentation |
| **Health Check** | 7001 | http://localhost:7001/health | فحص صحة النظام |
| **Seq Logging** | 5341 | http://localhost:5341 | مراقبة السجلات |
| **Prometheus** | 9090 | http://localhost:9090 | المقاييس |
| **Grafana** | 3000 | http://localhost:3000 | لوحة المراقبة |
| **Unleash** | 4242 | http://localhost:4242 | Feature Flags |

---

## 🏗️ الهيكل البرمجي الأساسي

### **Clean Architecture Layers:**
```
src/
├── 📁 Tadaol.Domain/           # منطق العمل والكيانات
├── 📁 Tadaol.Application/       # الأوامر والاستعلامات
├── 📁 Tadaol.Infrastructure/    # التنفيذ الخارجي
├── 📁 Tadaol.API/             # واجهة API
├── 📁 SharedKernel/            # كود مشترك
└── 📁 Tadaol.AI/              # الذكاء الاصطناعي
```

### **قواعد البيانات الرئيسية:**
- **SSOT**: `postgresql://postgres:12345@localhost:5432/tadaol_db`
- **Migrations**: `src/Tadaol.Infrastructure/Persistence/Migrations/`
- **Seed Data**: `src/Tadaol.Infrastructure/Data/`

---

## 🚀 تشغيل النظام

### **الطريقة 1: السكربت السريع:**
```bash
# تشغيل كامل النظام
./scripts/start-tadaol.bat

# إيقاف النظام
./scripts/stop-tadaol.bat
```

### **الطريقة 2: Docker Compose:**
```bash
# التشغيل الكامل
docker-compose up -d

# التشغيل مع المراقبة
docker-compose -f docker-compose.observability.yml up -d

# إيقاف
docker-compose down
```

### **الطريقة 3: التطوير المحلي:**
```bash
# تشغيل API
cd src/Tadaol.API
dotnet run --urls="http://localhost:7001"

# تشغيل Frontend
cd TadaolFrontend
npm start

# تشغيل الاختبارات
dotnet test
```

---

## 📊 المراقبة والصيانة

### **فحص صحة النظام:**
```bash
# Health Check
curl http://localhost:7001/health

# API Response
curl http://localhost:7001/api/health

# Database Connection
psql -h localhost -p 5432 -U postgres -d tadaol_db
```

### **السجلات والمراقبة:**
- **Seq Logs**: http://localhost:5341
- **Grafana Dashboard**: http://localhost:3000 (admin/admin)
- **Prometheus Metrics**: http://localhost:9090

---

## 🔧 المهام الشائعة

### **قاعدة البيانات:**
```bash
# إنشاء قاعدة البيانات
./scripts/setup-database.bat

# تشغيل Migrations
dotnet ef database update

# إنشاء Migration جديدة
dotnet ef migrations add AddNewFeature
```

### **الاختبارات:**
```bash
# تشغيل كل الاختبارات
dotnet test

# اختبارات الوحدة
dotnet test tests/Tadaol.Domain.Tests/

# اختبارات التكامل
dotnet test tests/Tadaol.API.IntegrationTests/
```

### **البناء والنشر:**
```bash
# البناء الكامل
dotnet build

# النشر Docker
docker build -t tadaol-api .

# النشر Kubernetes
kubectl apply -f k8s/
```

---

## 🛡️ الأمان والإعدادات

### **مفاتيح الأمان المطلوبة:**
- `JWT_SECRET`: لتشفير التوكنات
- `BINANCE_API_KEY`: مفتاح Binance API
- `BINANCE_SECRET_KEY`: مفتاح Binance السري
- `TELEGRAM_BOT_TOKEN**: توكن بوت Telegram
- `SMTP_PASSWORD`: كلمة مرور البريد

### **إعدادات الإنتاج:**
```env
# Production .env
ENVIRONMENT=Production
ASPNETCORE_ENVIRONMENT=Production
LOG_LEVEL=Warning
```

---

## 📞 الدعم والمساعدة

### **روابط هامة:**
- **API Documentation**: http://localhost:7001/swagger
- **Health Monitoring**: http://localhost:7001/health
- **System Dashboard**: http://localhost:3000
- **Logs Viewer**: http://localhost:5341

### **ملفات المساعدة:**
- `README.md` - معلومات المشروع
- `docs/` - توثيق شامل
- `scripts/` - سكربتات الأتمتة
- `k8s/` - تكوينات Kubernetes

### **الأخطاء الشائعة:**
1. **Database Connection**: تأكد من PostgreSQL يعمل على البورت 5432
2. **Port Conflicts**: غير البورتات إذا مستخدمة
3. **Environment Variables**: تأكد من وجود `.env`
4. **Docker Issues**: `docker-compose down -v` ثم إعادة التشغيل

---

## 🎯 الخطوات التالية

1. **إنشاء قاعدة البيانات**: `./scripts/setup-database.bat`
2. **إعداد `.env`**: نسخ من `.env.example`
3. **تشغيل النظام**: `./scripts/start-tadaol.bat`
4. **الوصول للواجهة**: http://localhost:7001/swagger
5. **التحقق من الصحة**: http://localhost:7001/health

---

## 📈 KPIs والأداء

### **المؤشرات المستهدفة:**
- **API Response**: <100ms
- **Database Query**: <50ms
- **Memory Usage**: <500MB
- **Test Coverage**: >90%
- **Uptime**: >99.9%

### **المراقبة المستمرة:**
- Health Checks كل 30 ثانية
- Logs جمع تلقائي
- Metrics تجميع مستمر
- Alerts للمشاكل الحرجة

---

**🎉 تم إعداد النظام بنجاح! جاهز للتطوير والإنتاج.**

*لأي استفسار، راجع `docs/` أو `scripts/` للمزيد من المعلومات* 🚀
