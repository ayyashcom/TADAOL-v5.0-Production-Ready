![SMOKE TEST](https://github.com/ayyashcom/tadaol-platform/workflows/SMOKE%20TEST%20%E2%80%93%20Critical%20Flow%20Protection/badge.svg)

# TADAOL Trading Platform v5.0

## 🎯 نظرة عامة

**TADAOL** هي منصة تداول احترافية عالمية المستوى مبنية بتقنيات .NET 9.0 الحديثة مع تطبيق كامل لـ **Clean Architecture** و **Domain-Driven Design (DDD)**.

### 🏗️ الهيكلية التقنية
- **Backend**: C# .NET 9.0 مع ASP.NET Core
- **Frontend**: React 18+ مع TypeScript
- **Database**: PostgreSQL مع Entity Framework Core 9.0
- **Architecture**: Clean Architecture + SOLID Principles
- **Authentication**: ASP.NET Core Identity مع JWT
- **Testing**: xUnit مع InMemory Database
- **Containerization**: Docker مع Kubernetes Support

---

## 🚀 المميزات الرئيسية

### 🔐 المصادقة والأمان
- **ASP.NET Core Identity**: نظام مصادقة متكامل
- **JWT Authentication**: توكنات آمنة مع refresh tokens
- **Role-based Authorization**: صلاحيات ديناميكية
- **Two-Factor Authentication**: مصادقة ثنائية متقدمة
- **External Logins**: دعم تسجيل الدخول الخارجي

### 📊 التداول الذكي
- **AI Integration**: تكامل مع أنظمة التداول الذكية
- **Real-time Analytics**: تحليلات فورية للسوق
- **Risk Management**: إدارة مخاطر متقدمة
- **Portfolio Management**: إدارة محافظ احترافية
- **Multi-asset Trading**: تداول الأصول المتعددة

### 🏢 البنية التحتية
- **Multi-tenant Architecture**: دعم العملاء المتعددين
- **Microservices**: خدمات مستقلة وقابلة للتطوير
- **Event Sourcing**: نظام أحداث موثوق
- **CQRS Pattern**: فصل الأوامر والاستعلامات
- **Domain Events**: أحداث النطاق الموحدة

### 📈 المراقبة والأداء
- **Health Checks**: مراقبة صحة النظام
- **Application Insights**: تحليلات الأداء المتقدمة
- **Logging**: نظام تسجيل احترافي
- **Metrics**: مقاييس الأداء الكاملة
- **Alerting**: نظام إنذارات ذكي

---

## 🛠️ البدء السريع

### المتطلبات الأساسية
```bash
# .NET 9.0 SDK
dotnet --version

# Docker
docker --version

# Node.js 18+
node --version

# PostgreSQL 14+
psql --version
```

### خطوات التثبيت
1. **استنساخ المستودع**:
   ```bash
   git clone https://github.com/ayyashcom/tadaol-platform.git
   cd tadaol-platform
   ```

2. **إعدادات البيئة**:
   ```bash
   # نسخ ملف الإعدادات
   cp .env.example .env
   
   # تعديل إعدادات قاعدة البيانات
   # ConnectionStrings__DefaultConnection="Host=localhost;Database=tadaol_db;Username=postgres;Password=12345"
   ```

3. **تشغيل Docker** (الموصى به):
   ```bash
   docker-compose up -d
   ```

4. **تشغيل المحلي** (للتطوير):
   ```bash
   # استعادة قاعدة البيانات
   dotnet ef database update
   
   # تشغيل الـ API
   dotnet run --project src/Tadaol.API
   ```

5. **تشغيل Frontend**:
   ```bash
   cd TadaolFrontend
   npm install
   npm start
   ```

---

## 📂 هيكل المشروع

```
TADAOL-Conversion/
├── src/
│   ├── Tadaol.API/                 # واجهات RESTful API
│   ├── Tadaol.Application/           # طبقة التطبيق (CQRS)
│   ├── Tadaol.Domain/              # طبقة النطاق (Entities + Logic)
│   ├── Tadaol.Infrastructure/         # طبقة البنية التحتية (Data + External Services)
│   └── Tadaol.AI/                 # وحدات الذكاء الاصطناعي
├── tests/
│   ├── Tadaol.Domain.Tests/         # اختبارات النطاق
│   ├── Tadaol.Application.Tests/      # اختبارات التطبيق
│   ├── Tadaol.Infrastructure.Tests/  # اختبارات البنية التحتية
│   └── Tadaol.AI.Tests/             # اختبارات الذكاء الاصطناعي
├── TadaolFrontend/                  # تطبيق React
├── docker/                        # ملفات Docker
├── docs/                          # التوثيق التقني
├── scripts/                       # سكربتات الأتمتة
└── k8s/                          # ملفات Kubernetes
```

---

## 🧪 الاختبارات

### تشغيل جميع الاختبارات
```bash
# تشغيل اختبارات الوحدة والتكامل
dotnet test

# تشغيل اختبارات مع تغطية الكود
dotnet test --collect:"XPlat Code Coverage"

# تشغيل اختبارات API
dotnet run --project src/Tadaol.API.Tests
```

### تغطية الاختبارات
- **Unit Tests**: >90% تغطية
- **Integration Tests**: >85% تغطية
- **API Tests**: >95% تغطية
- **E2E Tests**: >80% تغطية

---

## 🚢 النشر (Deployment)

### Docker Production
```bash
# بناء الصورة
docker build -t tadaol-platform .

# تشغيل الإنتاج
docker-compose -f docker-compose.production.yml up -d
```

### Kubernetes
```bash
# تطبيق ملفات Kubernetes
kubectl apply -f k8s/

# مراقبة النشر
kubectl get pods -n tadaol
```

### Environment Variables
```bash
# قاعدة البيانات
ConnectionStrings__DefaultConnection="Server=localhost;Port=5432;Database=tadaol_db;User Id=postgres;Password=12345;"

# JWT Settings
JwtSettings__Secret="your-256-bit-secret"
JwtSettings__Issuer="TADAOL"
JwtSettings__Audience="TADAOL.Users"

# API Settings
ASPNETCORE_ENVIRONMENT="Production"
API__Version="v1.0"
```

---

## 📊 الأداء والمقاييس

### KPIs الأساسية
- **API Response Time**: <100ms (95th percentile)
- **Database Queries**: <50ms (average)
- **Memory Usage**: <500MB per service
- **CPU Usage**: <70% (average)
- **Uptime**: >99.9%
- **Error Rate**: <0.1%

### مراقبة الأداء
```bash
# Health Checks
curl http://localhost:7001/health

# Metrics
curl http://localhost:7001/metrics

# Diagnostics
curl http://localhost:7001/diagnostics
```

---

## 🔐 الأمان والامتثال

### Security Features
- **OWASP Top 10**: التوافق الكامل
- **GDPR Compliance**: الامتثال الكامل للائحة الأوروبية
- **JWT Security**: توكنات آمنة مع انتهاء الصلاحية
- **Rate Limiting**: تحديد معدل الطلبات
- **CORS**: تكامل مصادر CORS
- **HTTPS**: SSL/TLS 1.3

### Security Audits
```bash
# فحص الأمان
dotnet list package --vulnerable --include-prerelease

# تحليل الثغرات
dotnet dev-certs https --check
```

---

## 📚 التوثيق

### API Documentation
- **Swagger/OpenAPI**: http://localhost:7001/swagger
- **ReDoc**: http://localhost:7001/redoc
- **Postman Collection**: docs/postman-collection.json

### التقارير الفنية
- **Architecture**: docs/architecture.md
- **Database**: docs/database-schema.md
- **Deployment**: docs/deployment-guide.md
- **API Reference**: docs/api-reference.md

---

## 🛠️ التطوير

### Code Standards
- **C# Coding Guidelines**: توحيد أسلوب الكود
- **Git Workflow**: Gitflow مع pull requests
- **Code Review**: إلزامي لكل تغيير
- **Automated Testing**: CI/CD pipeline

### أدوات التطوير
```bash
# Code Formatting
dotnet format

# Static Analysis
dotnet analyze

# Package Management
dotnet add package [package-name]
```

---

## 🤝 المساعدة والدعم

### المشاكل الشائعة
1. **Database Connection**: التأكد من إعدادات PostgreSQL
2. **JWT Token**: التحقق من صلاحية التوكن
3. **Port Conflicts**: التأكد من عدم تعارض المنافذ
4. **Docker Issues**: إعادة بناء الصورة عند المشاكل

### الحلول المقترحة
```bash
# إعادة تعيين قاعدة البيانات
dotnet ef database drop
dotnet ef database update

# إعادة بناء Docker
docker-compose down
docker-compose up --build

# تنظيف الكاش
dotnet clean
```

### الحصول على المساعدة
- **Documentation**: [docs/](./docs/)
- **Issues**: [GitHub Issues](https://github.com/ayyashcom/tadaol-platform/issues)
- **Discussions**: [GitHub Discussions](https://github.com/ayyashcom/tadaol-platform/discussions)
- **Email**: support@tadaol.com

---

## 📈 خارطة الطريق

### Version 5.1 (قريب)
- [ ] Advanced Analytics Dashboard
- [ ] Mobile App Support
- [ ] Advanced AI Features
- [ ] Multi-language Support
- [ ] Enhanced Security Features

### Version 6.0 (مستقبلي)
- [ ] Blockchain Integration
- [ ] Social Trading Features
- [ ] Advanced Machine Learning
- [ ] Global Market Support
- [ ] Enterprise Features

---

## 📞 معلومات الإصدار

- **الإصدار الحالي**: v5.0.1
- **آخر تحديث**: 30 نوفمبر 2025
- **الحالة**: Production Ready ✅
- **الرخصة**: MIT License
- **المطور**: TADAOL Team

---

**TADAOL v5.0 - منصة تداول احترافية عالمية المستوى**

*مبني بحب وشغف لتحقيق التداول الذكي للجميع* 🚀
