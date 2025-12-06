# ⚡ دليل سريع للمطورين (Quick Reference)

## 🚀 الإعداد السريع (2 دقائق)

```bash
# 1. استنساخ المستودع
git clone https://github.com/ayyashcom/tadaol-platform.git
cd tadaol-platform

# 2. تشغيل البنية التحتية
docker-compose up -d

# 3. استعادة الحزم (NuGet packages)
dotnet restore

# 4. تطبيق Migrations
cd src/Tadaol.API
dotnet ef database update

# 5. تشغيل التطبيق
dotnet run

# 6. تشغيل Frontend (في terminal منفصل)
cd TadaolFrontend
npm install
npm start
```

---

## 🏗️ بنية المشروع (في لمحة)

```
src/
├── Tadaol.Domain/           ← منطق الأعمال والكيانات
│   ├── Entities/            (Order, Account, Position, etc.)
│   ├── Services/            (PortfolioManager, PositionService)
│   ├── ValueObjects/        (Money, Price)
│   └── Events/              (OrderPlaced, AiSignal, etc.)
│
├── Tadaol.Application/      ← حالات الاستخدام (CQRS)
│   ├── Commands/            (CreateOrder, CancelOrder)
│   ├── Queries/             (GetAccountBalance, GetOrders)
│   ├── Behaviors/           (ValidationBehavior, RiskValidation)
│   └── DTOs/                (OrderDto, TradeDto)
│
├── Tadaol.Infrastructure/   ← الخدمات الخارجية والبيانات
│   ├── Repositories/        (Database access)
│   ├── ExternalServices/    (BinanceAdapter, EmailService)
│   ├── Services/            (AuthenticationService, CacheService)
│   └── Background/          (Hosted services)
│
├── Tadaol.API/              ← REST API و SignalR
│   ├── Controllers/         (OrdersController, AccountsController)
│   ├── Hubs/                (TradingHub - real-time)
│   ├── Middleware/          (Auth, Logging, Exception handling)
│   └── Program.cs           (Startup configuration)
│
└── Tadaol.AI/               ← Machine Learning
    └── Services/            (SignalPredictor, FeatureExtractor)

TadaolFrontend/              ← React 18 + Redux
├── src/
│   ├── pages/               (Dashboard, Trading, Analytics)
│   ├── components/          (OrderForm, Charts, Positions)
│   ├── store/               (Redux slices and reducers)
│   └── services/            (API client, WebSocket)
└── package.json
```

---

## 🔑 المفاهيم الرئيسية

### 1️⃣ Clean Architecture
```
المشروع يتبع نموذج نظيف:
  • Entities (Domain) - مستقل تماماً
  • Use Cases (Application) - يعتمد على Domain
  • External (Infrastructure) - يعتمد على الاثنين
  • API (Presentation) - يعتمد على جميعها
```

### 2️⃣ CQRS Pattern
```
Command (Write):     CreateOrderCommand → OrderDomainService
Query (Read):        GetAccountBalanceQuery → Repository
Benefit:             فصل القراءة والكتابة
```

### 3️⃣ Domain-Driven Design (DDD)
```
Domain Layer:        Business logic مستقل عن التكنولوجيا
Value Objects:       Money, Price (مع validation)
Aggregates:          Account (مع Orders و Positions)
Repository Pattern:  فقط للـ Aggregate roots
```

### 4️⃣ Dependency Injection
```csharp
// في Program.cs
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddScoped<PortfolioManager>();
builder.Services.AddMediatR(cfg => {...});

// في Controller
public OrdersController(
    IMediator mediator,
    IAccountRepository accountRepo)
{
    // الـ DI container يوفر الـ instances
}
```

---

## 🔧 الأوامر الأساسية

### بناء واختبار
```bash
# بناء الحل كاملاً
dotnet build

# تشغيل الاختبارات
dotnet test

# نشر للإنتاج
dotnet publish -c Release

# تنظيف الملفات المؤقتة
dotnet clean
```

### Entity Framework
```bash
cd src/Tadaol.API

# إنشاء migration جديد
dotnet ef migrations add MigrationName

# تطبيق migrations
dotnet ef database update

# حذف آخر migration
dotnet ef migrations remove

# عرض sql من migration
dotnet ef migrations script
```

### Docker
```bash
# بناء image
docker build -f src/Tadaol.API/Dockerfile -t tadaol-api:latest .

# تشغيل container
docker run -d -p 7001:80 tadaol-api:latest

# عرض السجلات
docker logs -f container-name

# توقف container
docker stop container-name
```

---

## 📊 تدفق Request المعتاد

```
1. Browser Request
   ↓
2. API Route (Controllers/Orders)
   ↓
3. MediatR Command/Query
   ↓
4. Validation Behavior (FluentValidation)
   ↓
5. Risk Validation Behavior (Domain Rules)
   ↓
6. Domain Service (Business Logic)
   ↓
7. Repository (Database Access)
   ↓
8. Event Published (MediatR)
   ↓
9. Event Handlers (Services)
   ↓
10. SignalR Broadcast (Real-time Updates)
   ↓
11. Response DTO to Client
```

---

## ⚠️ المشاكل الشائعة وحلولها

### مشكلة: "Connection string not found"
```bash
# تأكد من:
1. ملف .env موجود
2. متغير البيئة معرّف: DB_CONNECTION
3. PostgreSQL running: docker-compose up -d db
4. إعادة تشغيل التطبيق
```

### مشكلة: "Migration errors"
```bash
# الحل:
dotnet ef database drop --force
dotnet ef database update
# أو من Visual Studio Package Manager Console:
# Update-Database -Force
# Update-Database
```

### مشكلة: "Port already in use"
```bash
# المنفذ 7001 مشغول
# الحل 1: اغلق التطبيق القديم
# الحل 2: غير port في launchSettings.json
# الحل 3: غير port في docker-compose.yml
```

### مشكلة: "Frontend not connecting to API"
```bash
# تأكد من:
1. API running على http://localhost:7001
2. proxy في TadaolFrontend/package.json صحيح
3. CORS enabled في API (Program.cs)
4. WebSocket connection يعمل (SignalR)
```

---

## 🧪 كتابة الاختبارات

### Unit Test مثال
```csharp
[Fact]
public async Task CreateOrder_WithValidRequest_ShouldReturnSuccess()
{
    // Arrange
    var accountId = Guid.NewGuid();
    var command = new CreateOrderCommand(
        accountId, "BTCUSDT", OrderSide.Buy, 
        new Price(45000), quantity: 0.1m);
    
    // Act
    var result = await _mediator.Send(command);
    
    // Assert
    result.Should().NotBeNull();
    result.OrderId.Should().NotBeEmpty();
    result.Status.Should().Be(OrderStatus.Pending);
}

[Theory]
[InlineData(0)]      // invalid price
[InlineData(-100)]   // negative
public void CreateOrder_WithInvalidPrice_ShouldThrow(decimal price)
{
    // Arrange & Act & Assert
    var order = () => new Order(
        Guid.NewGuid(), OrderType.Limit, 
        new Price(price), 1, "BTC");
    
    order.Should().Throw<ArgumentException>();
}
```

### Integration Test مثال
```csharp
[Fact]
public async Task CreateOrder_ShouldPersistToDatabase()
{
    // Arrange
    var options = new DbContextOptionsBuilder<TadaolDbContext>()
        .UseInMemoryDatabase("TestDb")
        .Options;
    
    using (var context = new TadaolDbContext(options))
    {
        var repository = new OrderRepository(context);
        var order = new Order(...);
        
        // Act
        await repository.AddAsync(order);
        await context.SaveChangesAsync();
        
        // Assert
        var saved = await repository.GetByIdAsync(order.Id);
        saved.Should().NotBeNull();
        saved.Symbol.Should().Be("BTCUSDT");
    }
}
```

---

## 📚 الملفات المهمة

```
Program.cs              ← كل configuration والـ DI setup
appsettings.json        ← التكوينات العامة
appsettings.Development.json ← تكوينات التطوير
.env                    ← متغيرات البيئة الحساسة
Dockerfile              ← بناء Docker image
docker-compose.yml      ← تشغيل البنية التحتية المحلية
TadaolDbContext.cs      ← Entity Framework configuration
```

---

## 🔗 الروابط المهمة

```
API Documentation:     http://localhost:7001/swagger
Health Check:          http://localhost:7001/health
Frontend:              http://localhost:3000
Database:              localhost:5432 (pgAdmin: :5050)
Redis:                 localhost:6379
```

---

## 💡 نصائح للمطورين

1. **استخدم Swagger** - اختبر الـ API مباشرة
2. **استخدم Redux DevTools** - debug الـ state
3. **استخدم Entity Framework Profiler** - راقب الـ queries
4. **اقرأ Error Messages** - غالباً توضح المشكلة
5. **استخدم breakpoints** - في Visual Studio Debugger
6. **اختبر محلياً أولاً** - قبل الـ commit

---

## 🎯 قائمة مراجعة قبل الـ Commit

```
□ الكود يبني بنجاح (no errors)
□ جميع الاختبارات تمر
□ لا توجد warnings
□ الكود يتبع naming conventions
□ علقت الأجزاء المعقدة
□ لا توجد hardcoded values
□ لا توجد secrets
□ الـ commit message واضح
□ Reviewed بواسطة الفريق
```

---

## 📞 من تسأل عند الحاجة

```
Backend Issues:    → Backend Lead
Frontend Issues:   → Frontend Lead
Database Issues:   → DevOps Engineer
Architecture Q:    → Architecture Lead
Urgent Issues:     → Scrum Master / Manager
```

---

**آخر تحديث**: 21 نوفمبر 2025  
**النسخة**: 1.0  

🚀 **Happy Coding!**
