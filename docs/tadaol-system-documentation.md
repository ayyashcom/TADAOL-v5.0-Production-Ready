# توثيق نظام TADAOL - دليل شامل

## 📋 نظرة عامة على النظام

TADAOL هو نظام تداول ذكي متطور مبني على بنية .NET 9.0 الحديثة مع React TypeScript في الواجهة الأمامية. يركز النظام على تحقيق الربحية (>15% عائد سنوي) مع إدارة مخاطر متقدمة وتداول آلي مدعوم بالذكاء الاصطناعي.

## 🏗️ الهيكلية المعمارية

### الطبقات الثلاث (Three-Layer Architecture)

```
┌─────────────────────────────────────────────────────────────────┐
│                    API Layer                              │
│  (Controllers, Middleware, Authentication)              │
├─────────────────────────────────────────────────────────────────┤
│                Application Layer                          │
│   (CQRS, MediatR, Behaviors, DTOs, Validators)    │
├─────────────────────────────────────────────────────────────────┤
│                 Domain Layer                              │
│   (Entities, Value Objects, Events, Interfaces)        │
├─────────────────────────────────────────────────────────────────┤
│              Infrastructure Layer                         │
│   (EF Core, Repositories, External Services)           │
└─────────────────────────────────────────────────────────────────┘
```

### المكونات الرئيسية

#### 1. **Market Analysts Layer**
- **المسؤولية**: تحليل الأسواق واستخراج المميزات
- **الخدمات**: 
  - `FeatureExtractor` - استخراج مميزات السوق
  - `SignalPredictor` - توليد إشارات التداول عبر ML.NET
- **الكيانات**: `MarketData`, `AiAction`

#### 2. **Portfolio Manager Layer**
- **المسؤولية**: إدارة محافظ المستثمرين وتطبيق قواعد المخاطر
- **الخدمات**:
  - `OrderDomainService` - منطق الأوامر المتقدم
  - `RiskValidationBehavior` - التحقق من المخاطر
- **الكيانات**: `Account`, `Position`, `Trade`

#### 3. **Broker Layer**
- **المسؤولية**: تنفيذ الأوامر وإرسال الإشعارات
- **الخدمات**:
  - `BinanceAdapter` - التكامل مع Binance API
  - `TelegramNotifier` - إشعارات فورية عبر Telegram
- **الكيانات**: `Order`, `TradeAudit`

## 🗄️ مخطط قاعدة البيانات

### الكيانات الرئيسية

```mermaid
erDiagram
    Tenant ||--o{ User : contains
    User ||--o{ Account : owns
    Account ||--o{ Order : places
    Account ||--o{ Position : has
    Account ||--o{ Trade : executes
    Order ||--o{ Trade : results_in
    
    Tenant {
        Guid Id PK
        string Identifier UK
        string Name
        string AdminEmail
        SubscriptionPlan Plan
        bool IsActive
        DateTime CreatedAt
    }
    
    User {
        Guid Id PK
        Guid TenantId FK
        string Email UK
        string FirstName
        string LastName
        UserRole Role
        bool IsActive
        Guid? TradingLevelId FK
        DateTime CreatedAt
    }
    
    Account {
        Guid Id PK
        Guid UserId FK
        Guid TenantId FK
        string Name
        AccountType Type
        decimal Balance
        string Currency
        bool AiConsent
        RiskLevel RiskLevel
        decimal DailyLossLimit
        decimal MaxPositionSize
        int MaxOpenPositions
        bool IsActive
        DateTime CreatedAt
    }
    
    Order {
        Guid Id PK
        Guid AccountId FK
        OrderType Type
        OrderStatus Status
        decimal Quantity
        Price Price
        DateTime CreatedAt
        DateTime? ExecutedAt
    }
    
    Trade {
        Guid Id PK
        Guid OrderId FK
        Guid AccountId FK
        TradeType Type
        decimal Quantity
        decimal Price
        decimal Fee
        DateTime ExecutedAt
    }
```

## 🔄 تدفق المعاملات

### 1. تدفق طلب التداول

```mermaid
sequenceDiagram
    participant UI as React Frontend
    participant API as API Controller
    participant APP as Application Layer
    participant DOMAIN as Domain Layer
    participant INFRA as Infrastructure
    participant BINANCE as Binance API
    
    UI->>API: POST /api/v1.0/orders
    API->>APP: CreateOrderCommand
    APP->>APP: ValidationBehavior
    APP->>APP: RiskValidationBehavior
    APP->>DOMAIN: OrderDomainService.Validate
    APP->>INFRA: OrderRepository.AddAsync
    INFRA->>BINANCE: PlaceOrder
    BINANCE-->>INFRA: OrderResult
    INFRA-->>APP: Order
    APP-->>API: OrderDto
    API-->>UI: 201 Created
```

### 2. تدفق إشارة الذكاء الاصطناعي

```mermaid
sequenceDiagram
    participant AI as AI Service
    participant MARKET as Market Data
    participant PREDICTOR as Signal Predictor
    participant NOTIFIER as Telegram
    participant DB as Database
    
    AI->>MARKET: FetchMarketData()
    MARKET-->>AI: RawMarketData
    AI->>AI: FeatureExtractor.Extract()
    AI->>PREDICTOR: SignalPredictor.Predict()
    PREDICTOR-->>AI: TradingSignal
    AI->>DB: SaveAiAction()
    AI->>NOTIFIER: TelegramNotifier.Notify()
    NOTIFIER-->>AI: Sent
```

## 🎯 مؤشرات الأداء الرئيسية (KPIs)

### KPIs الأداء التقني
| المؤشر | الهدف | القياس |
|---------|--------|---------|
| **API Response Time** | <100ms | متوسط زمن الاستجابة |
| **Database Queries** | <50ms | متوسط وقت التنفيذ |
| **Memory Usage** | <500MB/service | أقصى استخدام للذاكرة |
| **CPU Usage** | <70% | متوسط استخدام المعالج |
| **Build Time** | <5 minutes | وقت بناء الحل الكامل |

### KPIs الأعمال
| المؤشر | الهدف | القياس |
|---------|--------|---------|
| **Annual Return** | >15% | P&L على 12 شهر |
| **Signal Accuracy** | >85% | دقة التنبؤات الذكاء الاصطناعي |
| **Sharpe Ratio** | >1.5 | العائد المخاطر المنظم |
| **Max Drawdown** | <20% | أقصى خسارة المحفظة |
| **User Satisfaction** | >4.5/5 | رضا المستخدمين |

## 🔧 مكونات النظام

### الكيانات (Entities)

#### **Core Entities**
- `Tenant` - المستأجر للنظام متعدد المستأجرين
- `User` - مستخدمي النظام مع أدوار مختلفة
- `Account` - حسابات التداول (Live, Demo, Paper)
- `Order` - أوامر التداول
- `Trade` - صفقات تم تنفيذها
- `Position` - مراكز مفتوحة

#### **AI & Analytics Entities**
- `AiAction` - إجراءات الذكاء الاصطناعي
- `MarketData` - بيانات السوق
- `TradeAudit` - سجل تدقيق الصفقات

#### **Configuration Entities**
- `SystemDefault` - إعدادات النظام
- `TradingLevel` - مستويات التداول

### الخدمات (Services)

#### **Domain Services**
- `OrderDomainService` - منطق الأعمال الخاص بالأوامر
- `RiskValidationBehavior` - التحقق من المخاطر

#### **Infrastructure Services**
- `BinanceAdapter` - التكامل مع Binance
- `TelegramNotifier` - إشعارات Telegram
- `BacktestService` - اختبار الاستراتيجيات

#### **AI Services**
- `FeatureExtractor` - استخراج مميزات السوق
- `SignalPredictor` - التنبؤ بالإشارات

## 🔐 الأمان والامتثال

### GDPR Compliance
- **Data Minimization**: جمع البيانات الضرورية فقط
- **Right to Erasure**: حذف البيانات عند الطلب
- **Consent Management**: موافقة صريحة للمستخدمين
- **Audit Trails**: سجل كامل للوصول والتعديلات

### Security Measures
- **Authentication**: JWT مع refresh tokens
- **Authorization**: Role-based access control
- **Encryption**: TLS 1.3 للاتصالات
- **Input Validation**: FluentValidation للمدخلات

## 🚀 النشر والتشغيل

### Docker Containerization
```yaml
# docker-compose.yml
services:
  tadaol-api:
    build: src/Tadaol.API
    environment:
      - DB_CONNECTION=Server=sql-server;Database=TadaolDB;...
      - DB_PROVIDER=SqlServer
    ports:
      - "7001:80"
  
  tadaol-frontend:
    build: TadaolFrontend
    ports:
      - "3000:80"
  
  redis:
    image: redis:alpine
    ports:
      - "6379:6379"
```

### Kubernetes Deployment
```yaml
# k8s/api-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tadaol-api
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
```

## 🧪 الاختبار والجودة

### استراتيجية الاختبار
- **Unit Tests**: xUnit للـ Backend (>90% تغطية)
- **Integration Tests**: اختبارات تكامل API
- **Frontend Tests**: Jest لـ React
- **Performance Tests**: Load tests لـ 1000+ مستخدم

### أدوات الجودة
- **Code Analysis**: SonarQube
- **CI/CD**: GitHub Actions
- **Monitoring**: Serilog + Sentry
- **Health Checks**: ASP.NET Core Health Checks

## 📱 الواجهة الأمامية

### بنية React TypeScript
```
src/
├── components/     # مكونات قابلة لإعادة الاستخدام
├── pages/         # الصفحات الرئيسية
├── store/         # Redux Toolkit state management
├── services/      # API services و WebSocket
├── hooks/         # Custom React hooks
├── utils/         # دوال مساعدة
└── types/         # TypeScript type definitions
```

### الحالة (State Management)
- `authSlice` - المصادقة والتفويض
- `tradingSlice` - بيانات التداول
- `notificationsSlice` - الإشعارات
- `analyticsSlice` - التحليلات والإحصائيات

## 🔄 دورة حياة التطوير

### Git Workflow
- **Main Branch**: فرع الاستقرار
- **Develop Branch**: فرع التكامل
- **Feature Branches**: `feature/feature-name`
- **Release Branches**: `release/vX.X.X`

### Code Review Process
1. **Pull Request** مع مراجعة الكود
2. **Automated Tests** يجب تمريرها بنجاح
3. **KPIs Validation** عبر `validate-kpis.ps1`
4. **Merge** إلى develop ثم main

## 📊 المراقبة والتسجيل

### التسجيل (Logging)
```csharp
// Serilog configuration
Log.Logger = new LoggerConfiguration()
    .ReadFrom.Configuration(configuration)
    .Enrich.FromLogContext()
    .WriteTo.Console()
    .WriteTo.File("logs/tadaol-.txt", rollingInterval: RollingInterval.Day)
    .WriteTo.Sentry("YOUR-SENTRY-DSN")
    .CreateLogger();
```

### المراقبة (Monitoring)
- **Application Metrics**: Prometheus + Grafana
- **Error Tracking**: Sentry
- **Performance Monitoring**: Application Insights
- **Health Monitoring**: Health Checks

## 🎚️ الخلاصة

TADAOL هو نظام تداول متكامل يجمع بين:
- **العمارة الحديثة**: Clean Architecture مع CQRS
- **الذكاء الاصطناعي**: ML.NET للتنبؤ بالإشارات
- **الأداء العالي**: <100ms استجابة API
- **الأمان الكامل**: GDPR compliance و role-based access
- **القابلية للتوسع**: Kubernetes و microservices
- **الجودة العالية**: >90% تغطية اختبارات

النظام مصمم لتحقيق **>15% عائد سنوي** مع **>85% دقة إشارات** و **<100ms زمن استجابة**.

---

*آخر تحديث: 14 نوفمبر 2025*  
*الإصدار: v5.0*  
*الحالة: قيد التطوير*
