# 📂 دليل تفصيلي للمجلدات والملفات - TADAOL v5.0

---

## 🎯 الملفات الأساسية في الجذر

### 1. **TadaolTradingPlatform.sln** (ملف الحل)
- ملف حل Visual Studio
- يحتوي على مشاريع:
  - ✅ Tadaol.Domain
  - ✅ Tadaol.Application
  - ✅ Tadaol.Infrastructure
  - ✅ Tadaol.AI
  - ✅ Tadaol.API
  - ✅ Tadaol.Backtest
  - ✅ جميع المشاريع الاختبارية

**الاستخدام**:
```bash
# فتح الحل
dotnet sln TadaolTradingPlatform.sln list

# بناء الحل الكامل
dotnet build
```

---

### 2. **package.json** (إدارة npm)
```json
{
  "name": "tadaol-platform",
  "version": "5.0.0",
  "scripts": {
    "smoke": "اختبار الحد الأدنى السريع",
    "start": "تشغيل API على البورت 7002",
    "build": "بناء الحل كاملاً",
    "test": "تشغيل جميع الاختبارات"
  }
}
```

**الاستخدام**:
```bash
npm run smoke     # اختبار سريع
npm run build     # بناء
npm run test      # اختبارات
```

---

### 3. **Directory.Packages.props** (إدارة الإصدارات المركزية)
- ملف مركزي لإدارة إصدارات جميع الحزم
- يمنع تضارب الإصدارات بين المشاريع
- يسهل تحديث الحزم عالمياً

---

### 4. **nuget.config** (إعدادات NuGet)
```xml
<!-- يحدد مصادر الحزم والعدادات -->
<!-- يدعم حزم إضافية من مصادر مخصصة -->
```

---

### 5. **docker-compose.yml** (التكوين الافتراضي)
```yaml
# يشغل:
# - SQL Server (المقبض الافتراضي)
# - PostgreSQL (اختياري)
# - API على البورت 7001
# - Frontend على البورت 3000
```

---

### 6. **Dockerfile** (صورة الـ Docker الرئيسية)
```dockerfile
# بناء متعدد المراحل (Multi-stage build):
# 1. بناء مرحلة: تجميع .NET 9.0
# 2. تشغيل مرحلة: تشغيل الـ API الجاهزة
```

---

### 7. **Makefile** (سكريبت البناء والتشغيل)
```makefile
make build        # بناء الحل
make test         # تشغيل الاختبارات
make run          # تشغيل API محلياً
make docker-build # بناء صورة Docker
make docker-run   # تشغيل الكونتيينر
```

---

### 8. **Taskfile.yml** (مهام التطوير)
```yaml
# مهام متقدمة:
# - setup: إعداد البيئة
# - build: بناء
# - test: اختبارات
# - deploy: نشر
```

---

### 9. **.env & .env.example** (المتغيرات)
```env
# قاعدة البيانات
DB_CONNECTION=Server=localhost;Database=tadaol_db;...

# المصادقة
JWT_SECRET_KEY=...
JWT_ISSUER=...

# الخدمات الخارجية
BINANCE_API_KEY=...
TELEGRAM_BOT_TOKEN=...
```

---

## 🏛️ مجلد src/Tadaol.Domain (النواة)

### الملفات الرئيسية

```
Tadaol.Domain/
├── Entities/
│   ├── Account.cs                    # الحساب الرئيسي
│   ├── Order.cs                      # تمثيل الأمر
│   ├── Trade.cs                      # الصفقة المنفذة
│   ├── Position.cs                   # المركز المفتوح
│   ├── User.cs                       # المستخدم
│   ├── Tenant.cs                     # الشركة (Multi-tenancy)
│   ├── Role.cs                       # الدور والصلاحيات
│   ├── AiAction.cs                   # قرار الذكاء الاصطناعي
│   ├── Strategy.cs                   # استراتيجية التداول
│   ├── MarketData.cs                 # بيانات السوق
│   ├── TradeAudit.cs                 # سجل التدقيق (Immutable)
│   ├── StrategySettings.cs           # إعدادات الاستراتيجية
│   ├── IndicatorSettings.cs          # إعدادات المؤشرات
│   └── ... (15 كيان آخر)
│
├── ValueObjects/
│   ├── Money.cs                      # تمثيل آمن للمبالغ
│   ├── Price.cs                      # تمثيل آمن للأسعار
│   └── ... (Equality by value)
│
├── Enums/
│   ├── OrderStatus.cs                # Pending, Filled, Cancelled...
│   ├── OrderType.cs                  # Buy, Sell, ...
│   ├── TradeDirection.cs             # Long, Short, ...
│   └── ...
│
├── Events/
│   ├── OrderCreatedEvent.cs          # عند إنشاء أمر
│   ├── TradeExecutedEvent.cs         # عند تنفيذ صفقة
│   ├── PositionClosedEvent.cs        # عند إغلاق مركز
│   └── ...
│
├── Services/
│   ├── RiskCalculationService.cs     # حسابات المخاطر
│   ├── OrderDomainService.cs         # منطق الأوامر
│   ├── AccountManagementService.cs   # إدارة الحسابات
│   └── ...
│
├── Interfaces/
│   ├── IRepository.cs                # عقد الريبوزتوري
│   ├── IUnitOfWork.cs                # عقد الوحدة
│   └── ...
│
└── Tadaol.Domain.csproj             # ملف المشروع
```

### مثال على كيان (Entity)

```csharp
public class Order : AuditableEntity
{
    // المعرّف والبيانات الأساسية
    public Guid Id { get; private set; }
    public Guid AccountId { get; private set; }
    
    // نوع الأمر والحجم والسعر
    public OrderType Type { get; private set; }
    public Money Amount { get; private set; }
    public Price Price { get; private set; }
    
    // حالة الأمر
    public OrderStatus Status { get; private set; }
    
    // العلاقات
    public virtual Account Account { get; private set; }
    public virtual List<Trade> Trades { get; private set; }
    
    // المُنشئ
    private Order() { }
    
    public Order(Guid accountId, OrderType type, Money amount, Price price)
    {
        // التحقق من الصحة
        if (accountId == Guid.Empty)
            throw new ArgumentException("Account ID is required");
        
        // الإسناد
        Id = Guid.NewGuid();
        AccountId = accountId;
        Type = type;
        Amount = amount;
        Price = price;
        Status = OrderStatus.Pending;
    }
    
    // الطرق تفرض القيود
    public void Fill(decimal filledAmount)
    {
        if (Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be filled");
        
        Status = OrderStatus.Filled;
        RaiseDomainEvent(new OrderFilledEvent(Id, filledAmount));
    }
    
    public void Cancel()
    {
        if (Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be canceled");
        
        Status = OrderStatus.Cancelled;
        RaiseDomainEvent(new OrderCancelledEvent(Id));
    }
}
```

---

## 🔧 مجلد src/Tadaol.Application (CQRS)

```
Tadaol.Application/
├── Commands/
│   ├── CreateOrderCommand.cs         # الأمر
│   │   └── CreateOrderCommandHandler.cs
│   ├── ExecuteTradeCommand.cs
│   │   └── ExecuteTradeCommandHandler.cs
│   ├── EvaluateSignalAndPlaceOrderCommand.cs
│   │   └── EvaluateSignalAndPlaceOrderHandler.cs
│   └── ... (10+ أوامر)
│
├── Queries/
│   ├── GetAccountBalanceQuery.cs     # الاستعلام
│   │   └── GetAccountBalanceHandler.cs
│   ├── GetOpenPositionsQuery.cs
│   │   └── GetOpenPositionsHandler.cs
│   ├── GetTradesHistoryQuery.cs
│   │   └── GetTradesHistoryHandler.cs
│   └── ... (8+ استعلامات)
│
├── DTOs/
│   ├── CreateOrderDto.cs             # نقل البيانات
│   ├── TradeDto.cs
│   ├── AccountDto.cs
│   ├── OrderDto.cs
│   ├── PositionDto.cs
│   ├── UserDto.cs
│   ├── RiskAnalysisDto.cs
│   └── ... (30+ DTO)
│
├── Validators/
│   ├── CreateOrderValidator.cs       # قواعد التحقق
│   ├── UpdateAccountValidator.cs
│   ├── ExecuteTradeValidator.cs
│   └── ...
│
├── Behaviors/
│   ├── ValidationBehavior.cs         # التحقق التلقائي
│   ├── TransactionBehavior.cs        # المعاملات
│   ├── LoggingBehavior.cs           # التسجيل
│   ├── PerformanceBehavior.cs       # الأداء
│   └── ...
│
├── Services/
│   ├── AuthenticationService.cs      # المصادقة
│   ├── TradingService.cs            # تنسيق التداول
│   ├── AnalyticsService.cs          # التحليلات
│   └── ...
│
└── Tadaol.Application.csproj
```

### مثال على أمر (Command)

```csharp
// تعريف الأمر
public class CreateOrderCommand : IRequest<Guid>
{
    public Guid AccountId { get; set; }
    public OrderType Type { get; set; }
    public decimal Amount { get; set; }
    public decimal Price { get; set; }
}

// المدقق
public class CreateOrderValidator : AbstractValidator<CreateOrderCommand>
{
    public CreateOrderValidator()
    {
        RuleFor(x => x.AccountId)
            .NotEmpty().WithMessage("Account ID is required");
        
        RuleFor(x => x.Amount)
            .GreaterThan(0).WithMessage("Amount must be greater than 0");
        
        RuleFor(x => x.Price)
            .GreaterThan(0).WithMessage("Price must be greater than 0");
    }
}

// المعالج
public class CreateOrderCommandHandler : IRequestHandler<CreateOrderCommand, Guid>
{
    private readonly IOrderRepository _orderRepository;
    
    public CreateOrderCommandHandler(IOrderRepository orderRepository)
    {
        _orderRepository = orderRepository;
    }
    
    public async Task<Guid> Handle(CreateOrderCommand request, CancellationToken cancellationToken)
    {
        // بناء الكائن
        var order = new Order(
            request.AccountId,
            request.Type,
            new Money(request.Amount),
            new Price(request.Price)
        );
        
        // الحفظ
        await _orderRepository.AddAsync(order);
        
        // إرجاع المعرّف
        return order.Id;
    }
}
```

---

## 💾 مجلد src/Tadaol.Infrastructure (البيانات)

```
Tadaol.Infrastructure/
├── Persistence/
│   ├── TadaolDbContext.cs            # DbContext الرئيسي
│   ├── TadaolDbContextFactory.cs     # مصنع DbContext
│   ├── Repositories/
│   │   ├── IAccountRepository.cs
│   │   ├── AccountRepository.cs
│   │   ├── IOrderRepository.cs
│   │   ├── OrderRepository.cs
│   │   ├── ITradeRepository.cs
│   │   ├── TradeRepository.cs
│   │   └── ... (10+ ريبوزتوري)
│   └── Migrations/
│       ├── 20251129021750_InitialCreate.cs
│       ├── ... (صفحات إضافية عند الحاجة)
│       └── TadaolDbContextModelSnapshot.cs
│
├── ExternalServices/
│   ├── BinanceApiService.cs         # تكامل بينانس
│   ├── TelegramNotificationService.cs # إشعارات تليجرام
│   ├── EmailService.cs              # البريد الإلكتروني
│   ├── ProcessMarketDataService.cs  # معالجة البيانات
│   ├── SignalProcessingService.cs   # معالجة الإشارات
│   └── ...
│
├── Services/
│   ├── TradeAuditService.cs         # تدقيق الصفقات
│   ├── AnalyticsService.cs          # الحسابات والتحليلات
│   └── ...
│
├── Configuration/
│   ├── DatabaseConfiguration.cs
│   ├── ServiceConfiguration.cs
│   └── ...
│
├── Settings/
│   ├── JwtSettings.cs               # إعدادات JWT
│   ├── ApiSettings.cs               # إعدادات API
│   ├── BinanceSettings.cs           # إعدادات بينانس
│   └── ...
│
├── Logging/
│   ├── SerilogConfiguration.cs      # إعدادات Serilog
│   └── ...
│
└── Tadaol.Infrastructure.csproj
```

### مثال على Dbcontext

```csharp
public class TadaolDbContext : DbContext
{
    public TadaolDbContext(DbContextOptions<TadaolDbContext> options)
        : base(options)
    {
    }
    
    // الجداول الرئيسية
    public DbSet<User> Users { get; set; }
    public DbSet<Account> Accounts { get; set; }
    public DbSet<Order> Orders { get; set; }
    public DbSet<Trade> Trades { get; set; }
    public DbSet<Position> Positions { get; set; }
    public DbSet<AiAction> AiActions { get; set; }
    public DbSet<MarketData> MarketData { get; set; }
    public DbSet<TradeAudit> TradeAudits { get; set; }
    // ... جداول إضافية
    
    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
    {
        // دعم SQL Server و PostgreSQL
        if (!optionsBuilder.IsConfigured)
        {
            var provider = Environment.GetEnvironmentVariable("DB_PROVIDER") ?? "SqlServer";
            var connectionString = Environment.GetEnvironmentVariable("DB_CONNECTION");
            
            if (provider == "PostgreSQL")
                optionsBuilder.UseNpgsql(connectionString);
            else
                optionsBuilder.UseSqlServer(connectionString);
        }
    }
    
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        
        // تكوين الكيانات
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(TadaolDbContext).Assembly);
    }
}
```

### مثال على Repository

```csharp
public class OrderRepository : IOrderRepository
{
    private readonly TadaolDbContext _context;
    
    public OrderRepository(TadaolDbContext context)
    {
        _context = context;
    }
    
    public async Task<Order> GetByIdAsync(Guid id)
    {
        return await _context.Orders
            .Include(o => o.Trades)
            .FirstOrDefaultAsync(o => o.Id == id);
    }
    
    public async Task<List<Order>> GetByAccountIdAsync(Guid accountId)
    {
        return await _context.Orders
            .Where(o => o.AccountId == accountId)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();
    }
    
    public async Task AddAsync(Order order)
    {
        await _context.Orders.AddAsync(order);
    }
    
    public async Task SaveChangesAsync()
    {
        await _context.SaveChangesAsync();
    }
}
```

---

## 🌐 مجلد src/Tadaol.API (الواجهة)

```
Tadaol.API/
├── Controllers/
│   ├── AccountController.cs          # إدارة الحسابات
│   ├── OrderController.cs            # إدارة الأوامر
│   ├── TradeController.cs            # الصفقات
│   ├── TradeAuditController.cs       # التدقيق
│   ├── AuthController.cs             # المصادقة
│   ├── AdminController.cs            # إدارة النظام
│   ├── RiskController.cs             # تحليل المخاطر
│   ├── AnalyticsController.cs        # التحليلات
│   └── ... (10+ controller)
│
├── Endpoints/                        # Minimal APIs
│   ├── AccountEndpoints.cs
│   └── ...
│
├── Filters/
│   ├── ApiKeyAuthenticationFilter.cs
│   ├── ExceptionHandlingFilter.cs
│   └── ...
│
├── Middleware/
│   ├── AuthenticationMiddleware.cs
│   ├── ErrorHandlingMiddleware.cs
│   ├── CorsMiddleware.cs
│   └── ...
│
├── Hubs/
│   ├── TradingHub.cs               # تحديثات فورية عبر SignalR
│   └── ...
│
├── Configuration/
│   ├── ServiceRegistration.cs      # تسجيل الخدمات
│   ├── HealthCheckConfiguration.cs
│   └── ...
│
├── Models/
│   ├── ApiResponse.cs              # نموذج الرد الموحد
│   ├── ErrorResponse.cs            # نموذج الخطأ
│   └── ...
│
├── Program.cs                       # نقطة الدخول الرئيسية
├── appsettings.json                # الإعدادات
├── appsettings.Development.json    # إعدادات التطوير
└── Tadaol.API.csproj
```

### مثال على Controller

```csharp
[ApiController]
[Route("api/v1.0/[controller]")]
public class OrderController : ControllerBase
{
    private readonly IMediator _mediator;
    
    public OrderController(IMediator mediator)
    {
        _mediator = mediator;
    }
    
    [HttpPost]
    public async Task<ActionResult<OrderDto>> CreateOrder(CreateOrderDto request)
    {
        var command = new CreateOrderCommand
        {
            AccountId = request.AccountId,
            Type = request.Type,
            Amount = request.Amount,
            Price = request.Price
        };
        
        var result = await _mediator.Send(command);
        return CreatedAtAction(nameof(GetOrder), new { id = result }, result);
    }
    
    [HttpGet("{id}")]
    public async Task<ActionResult<OrderDto>> GetOrder(Guid id)
    {
        var query = new GetOrderQuery { OrderId = id };
        var result = await _mediator.Send(query);
        return Ok(result);
    }
    
    [HttpGet]
    public async Task<ActionResult<List<OrderDto>>> GetOrders()
    {
        var query = new GetOrdersQuery();
        var result = await _mediator.Send(query);
        return Ok(result);
    }
}
```

### مثال على Program.cs

```csharp
var builder = WebApplication.CreateBuilder(args);

// 1. قاعدة البيانات
builder.Services.AddDbContext<TadaolDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

// 2. CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFrontend", builder =>
    {
        builder.WithOrigins("http://localhost:3000")
               .AllowAnyMethod()
               .AllowAnyHeader()
               .AllowCredentials();
    });
});

// 3. المصادقة
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options => { /* ... */ });

// 4. MediatR
builder.Services.AddMediatR(typeof(Program).Assembly);

// 5. الخدمات
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddScoped<IAccountRepository, AccountRepository>();
builder.Services.AddScoped<RiskCalculationService>();

// 6. التطبيق
var app = builder.Build();

app.UseRouting();
app.UseCors("AllowFrontend");
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

await app.RunAsync();
```

---

## 🤖 مجلد src/Tadaol.AI (الذكاء الاصطناعي)

```
Tadaol.AI/
├── Services/
│   ├── SignalGenerationService.cs    # توليد الإشارات
│   ├── PriceMovementAnalyzer.cs      # تحليل الحركة
│   ├── IndicatorCalculator.cs       # حساب المؤشرات
│   │   ├── RSICalculator
│   │   ├── MACDCalculator
│   │   ├── BollingerBandsCalculator
│   │   └── ...
│   ├── NewsAnalysisService.cs       # تحليل الأخبار
│   ├── PatternRecognitionService.cs # التعرف على الأنماط
│   └── ...
│
├── Models/
│   ├── ML.NET Models               # نماذج التعلم الآلي
│   └── Neural Networks             # الشبكات العصبية
│
└── Tadaol.AI.csproj
```

### مثال على AI Service

```csharp
public class SignalGenerationService
{
    private readonly IndicatorCalculator _indicatorCalc;
    private readonly PriceMovementAnalyzer _analyzer;
    
    public async Task<Signal> GenerateSignalAsync(string symbol, List<MarketData> data)
    {
        // حساب المؤشرات
        var rsi = _indicatorCalc.CalculateRSI(data);
        var macd = _indicatorCalc.CalculateMACD(data);
        var bb = _indicatorCalc.CalculateBollingerBands(data);
        
        // تحليل الاتجاه
        var trend = _analyzer.AnalyzeTrend(data);
        
        // توليد الإشارة
        if (rsi < 30 && trend == Trend.Bullish)
        {
            return new Signal
            {
                Type = SignalType.Buy,
                Confidence = 0.85m,
                Timestamp = DateTime.UtcNow
            };
        }
        
        return null;
    }
}
```

---

## 📁 مجلد TadaolFrontend (React)

```
TadaolFrontend/
├── src/
│   ├── components/
│   │   ├── Dashboard/
│   │   │   ├── Dashboard.tsx
│   │   │   ├── PortfolioCard.tsx
│   │   │   ├── PerformanceChart.tsx
│   │   │   └── ...
│   │   ├── Trading/
│   │   │   ├── TradeExecutor.tsx
│   │   │   ├── OrderForm.tsx
│   │   │   ├── ActiveOrders.tsx
│   │   │   └── ...
│   │   ├── Portfolio/
│   │   │   ├── PositionsList.tsx
│   │   │   ├── HistoryTable.tsx
│   │   │   └── Statistics.tsx
│   │   ├── Analytics/
│   │   │   ├── PerformanceMetrics.tsx
│   │   │   ├── RiskAnalysis.tsx
│   │   │   └── Charts.tsx
│   │   └── Common/
│   │       ├── Header.tsx
│   │       ├── Navigation.tsx
│   │       └── Footer.tsx
│   │
│   ├── pages/
│   │   ├── Home.tsx
│   │   ├── Trading.tsx
│   │   ├── Portfolio.tsx
│   │   ├── Analytics.tsx
│   │   ├── Account.tsx
│   │   └── Admin.tsx
│   │
│   ├── services/
│   │   ├── api.ts              # axios config
│   │   ├── tradingService.ts
│   │   ├── authService.ts
│   │   ├── accountService.ts
│   │   ├── analyticsService.ts
│   │   └── notificationService.ts
│   │
│   ├── store/
│   │   ├── slices/
│   │   │   ├── authSlice.ts
│   │   │   ├── tradingSlice.ts
│   │   │   ├── portfolioSlice.ts
│   │   │   └── uiSlice.ts
│   │   └── index.ts
│   │
│   ├── types/
│   │   ├── api.ts
│   │   ├── trade.ts
│   │   ├── account.ts
│   │   └── ...
│   │
│   ├── styles/
│   │   ├── globals.css
│   │   ├── dashboard.module.css
│   │   └── ...
│   │
│   ├── App.tsx
│   ├── index.tsx
│   └── ...
│
├── public/
│   ├── index.html
│   ├── favicon.ico
│   └── ...
│
├── package.json
├── tsconfig.json
└── Dockerfile
```

---

## 🧪 مجلد tests/

```
tests/
├── Tadaol.Domain.Tests/
│   ├── Entities/
│   │   ├── OrderTests.cs           # 20+ اختبار
│   │   ├── AccountTests.cs         # 15+ اختبار
│   │   ├── TradeTests.cs           # 12+ اختبار
│   │   └── ...
│   ├── Services/
│   │   ├── RiskCalculationServiceTests.cs
│   │   └── OrderDomainServiceTests.cs
│   └── ValueObjects/
│       ├── MoneyTests.cs
│       └── PriceTests.cs
│
├── Tadaol.Application.Tests/
│   ├── Commands/
│   │   ├── CreateOrderCommandTests.cs      # 15+ اختبار
│   │   ├── ExecuteTradeCommandTests.cs     # 12+ اختبار
│   │   └── ...
│   ├── Queries/
│   │   ├── GetAccountBalanceQueryTests.cs  # 10+ اختبار
│   │   └── ...
│   └── Validators/
│       ├── CreateOrderValidatorTests.cs
│       └── ...
│
├── Tadaol.Infrastructure.Tests/
│   ├── Repositories/
│   │   ├── OrderRepositoryTests.cs         # 12+ اختبار
│   │   ├── AccountRepositoryTests.cs       # 10+ اختبار
│   │   └── ...
│   └── ExternalServices/
│       ├── BinanceApiServiceTests.cs
│       ├── TelegramServiceTests.cs
│       └── ...
│
├── Tadaol.AI.Tests/
│   ├── SignalGenerationServiceTests.cs     # 15+ اختبار
│   ├── IndicatorCalculatorTests.cs        # 20+ اختبار
│   └── PatternRecognitionTests.cs         # 12+ اختبار
│
├── Tadaol.API.IntegrationTests/
│   ├── AccountControllerTests.cs           # 10+ اختبار
│   ├── OrderControllerTests.cs            # 15+ اختبار
│   ├── TradeControllerTests.cs            # 12+ اختبار
│   └── ...
│
└── smoke/
    └── smoke-test.ps1             # اختبار سريع
```

### مثال على Unit Test

```csharp
public class OrderTests
{
    [Fact]
    public void Constructor_WithValidData_CreatesOrder()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var amount = new Money(100);
        var price = new Price(50);
        
        // Act
        var order = new Order(accountId, OrderType.Buy, amount, price);
        
        // Assert
        Assert.NotEqual(Guid.Empty, order.Id);
        Assert.Equal(accountId, order.AccountId);
        Assert.Equal(OrderStatus.Pending, order.Status);
    }
    
    [Fact]
    public void Fill_WithValidOrder_ChangesStatus()
    {
        // Arrange
        var order = new Order(Guid.NewGuid(), OrderType.Buy, 
            new Money(100), new Price(50));
        
        // Act
        order.Fill(51);
        
        // Assert
        Assert.Equal(OrderStatus.Filled, order.Status);
    }
    
    [Fact]
    public void Fill_WithFilledOrder_ThrowsException()
    {
        // Arrange
        var order = new Order(Guid.NewGuid(), OrderType.Buy, 
            new Money(100), new Price(50));
        order.Fill(51);
        
        // Act & Assert
        Assert.Throws<InvalidOperationException>(() => order.Fill(52));
    }
}
```

---

## 📚 مجلد docs/ (التوثيق)

```
docs/
├── 00-START-HERE.md                      # نقطة البداية
├── ARCHITECTURE-DIAGRAMS-AR.md           # الرسوم البيانية
├── BACKEND-DOCUMENTATION-COMPLETE.md    # التوثيق الشامل
├── DATA-MODELS-REFERENCE.md             # نماذج البيانات
├── ERROR-HANDLING-GUIDE.md              # معالجة الأخطاء
├── API-REFERENCE.md                     # مرجع API
├── FRONTEND-QUICK-START.md              # البدء السريع
├── SWAGGER-USAGE-GUIDE.md               # استخدام Swagger
├── BACKEND-DOCUMENTATION-INDEX.md       # الفهرس
├── BACKEND-DOCUMENTATION-SUMMARY.md     # الملخص
├── DOCUMENTATION-MANIFEST.md            # قائمة الملفات
├── COMPREHENSIVE-PROJECT-ANALYSIS-AR.md # التحليل الشامل
└── ... (20+ ملف توثيق)
```

---

## 🐳 مجلد docker/

```
docker/
├── Dockerfile                      # الصورة الرئيسية
├── Dockerfile.dev                  # صورة التطوير
├── Dockerfile.multi-stage          # بناء متعدد المراحل
├── docker-compose.yml              # الإعدادات الافتراضية
├── docker-compose.dev.yml          # إعدادات التطوير
├── docker-compose.full.yml         # الحل الكامل
├── docker-compose.production.yml   # الإنتاج
├── docker-compose.observability.yml # المراقبة (ELK Stack)
└── ... (5+ ملف إضافي)
```

---

## ☸️ مجلد k8s/ (Kubernetes)

```
k8s/
├── deployment.yaml                # Deployment
├── service.yaml                    # Service
├── configmap.yaml                  # ConfigMap
├── secret.yaml                     # Secret
├── ingress.yaml                    # Ingress
├── hpa.yaml                        # Horizontal Pod Autoscaler
└── ... (إعدادات إضافية)
```

---

## 📝 المتغيرات والملفات المرجعية

| الملف | المحتوى | الاستخدام |
|------|--------|----------|
| **progress.txt** | سجل التقدم اليومي | قراءة قبل البدء |
| **CHANGELOG.md** | سجل التغييرات | توثيق الإصدارات |
| **README.md** | ملف تعريفي عام | نقطة البداية |
| **copilot-instructions.md** | إرشادات التطوير | مرجعية الكود |
| **project.rules.md** | القواعس الإلزامية | الالتزام بها |

---

## ✅ الخلاصة

بنية المشروع منظمة بعناية لتحقيق:
- ✅ **الوضوح**: كل مجلد له دور محدد
- ✅ **القابلية للتوسع**: إضافة ميزات جديدة بسهولة
- ✅ **سهولة الصيانة**: العثور على الكود بسرعة
- ✅ **المرونة**: دعم ملتعدد التطبيقات
- ✅ **الأمان**: عزل الشواغل وحماية البيانات

