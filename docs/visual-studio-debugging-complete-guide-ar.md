# 🐛 دليل التصحيح الشامل في Visual Studio لنظام TADAOL

## 📋 المتطلبات الأساسية

### 1. إعداد البيئة
- **Visual Studio 2022** مع حزمة تطوير ASP.NET
- **.NET 9.0 SDK** مثبت
- **Docker Desktop** للتطوير الحاوي
- **PostgreSQL** و **Redis** (محلي أو حاويات)

### 2. الملفات المطلوبة
- `TadaolTradingPlatform.sln` (ملف الحل)
- `src/Tadaol.API/Properties/launchSettings.json` (إعدادات التشغيل)
- `docker-compose.debug.yml` (للبيئة الحاوية)
- `.env` (متغيرات البيئة)

---

## 🚀 طرق التشغيل في Visual Studio

### الطريقة 1: التشغيل المحلي المباشر (Local Development)

**الخطوات:**
1. افتح `TadaolTradingPlatform.sln` في Visual Studio
2. اضبط `Tadaol.API` كـ Startup Project
3. اختر Debug Profile: **http** أو **https**
4. اضغط F5 للبدء

**الإعدادات:**
- Backend: `http://localhost:7001` أو `https://localhost:7002`
- Database: PostgreSQL محلي على `localhost:5432`
- Redis: محلي على `localhost:6379`

### الطريقة 2: التشغيل مع Docker Compose

**الخطوات:**
1. تأكد من تثبيت Docker Desktop
2. انقر بزر الماوس الأيمن على `docker-compose.debug.yml`
3. اختر **"Set as Startup Project"**
4. اضغط F5 للبدء

**المزايا:**
- بيئة معزولة بالكامل
- الخدمات تبدأ بالترتيب الصحيح
- Health checks مدمجة

### الطريقة 3: Full Stack Debug

**الخطوات:**
1. اختر Debug Profile: **Full Stack Debug**
2. سيتم فتح المتصفح تلقائياً على `http://localhost:3000`
3. Backend يعمل على `http://localhost:7001`

---

## 🎯 نقاط التوقف الموصى بها (Recommended Breakpoints)

### 1. في CreateOrderHandler.cs
```csharp
// قبل معالجة الأمر
public async Task<OrderDto> Handle(CreateOrderCommand request, CancellationToken cancellationToken)
{
    // BREAKPOINT HERE: تتبع طلبات التداول
    _logger.LogInformation("Creating order for symbol: {Symbol}", request.Symbol);
    
    // التحقق من صحة الطلب
    var validationResult = await _validator.ValidateAsync(request);
    // BREAKPOINT HERE: التحقق من الصحة
```

### 2. في RiskValidationBehavior.cs
```csharp
public async Task<TResponse> Handle(TRequest request, RequestHandlerDelegate<TResponse> next, 
    CancellationToken cancellationToken)
{
    // BREAKPOINT HERE: تتبع التحقق من المخاطر
    if (request is CreateOrderCommand orderCommand)
    {
        var riskResult = await _riskService.ValidateOrderRisk(orderCommand);
        // BREAKPOINT HERE: نتيجة تقييم المخاطر
```

### 3. في BinanceAdapter.cs
```csharp
public async Task<OrderResult> PlaceOrderAsync(Order order)
{
    // BREAKPOINT HERE: تتبع أوامر Binance
    _logger.LogInformation("Placing order on Binance: {Symbol} {Quantity}", order.Symbol, order.Quantity);
    
    var result = await _binanceClient.PlaceOrderAsync(order);
    // BREAKPOINT HERE: نتيجة تنفيذ الأمر
```

### 4. في Program.cs
```csharp
// قبل بناء التطبيق
var app = builder.Build();

// BREAKPOINT HERE: التحقق من الخدمات المسجلة
var serviceProvider = builder.Services.BuildServiceProvider();
var dbContext = serviceProvider.GetService<TadaolDbContext>();
// BREAKPOINT HERE: التحقق من اتصال قاعدة البيانات
```

---

## 🔧 تكوين التصحيح المتقدم

### 1. تصحيح الـ Behaviors
```json
{
  "Logging": {
    "LogLevel": {
      "Tadaol.Application.Behaviors": "Debug",
      "Tadaol.Infrastructure.Repositories": "Debug",
      "Tadaol.AI.Services": "Debug"
    }
  }
}
```

### 2. تفعيل Exception Details
```csharp
// في Program.cs
if (app.Environment.IsDevelopment())
{
    app.UseDeveloperExceptionPage();
    app.UseDetailedErrors();
}
```

### 3. تصحيح Database Operations
```csharp
// في TadaolDbContext
protected override void OnModelCreating(ModelBuilder modelBuilder)
{
    // BREAKPOINT HERE: تتبع تكوين EF Core
    base.OnModelCreating(modelBuilder);
    
    // Enable sensitive data logging for debugging
    Database.SetCommandTimeout(TimeSpan.FromMinutes(5));
}
```

---

## 🐠 تصحيح المشاكل الشائعة

### 1. مشاكل الاتصال بقاعدة البيانات
**الأعراض:**
- `Connection timeout` أو `Connection refused`
- `Invalid connection string`

**الحلول:**
```csharp
// التحقق من الاتصال
var connectionString = _configuration.GetConnectionString("DefaultConnection");
// BREAKPOINT HERE: فحص connection string

// Health check endpoint
app.MapGet("/health/db", async (TadaolDbContext db) => 
{
    try 
    {
        await db.Database.CanConnectAsync();
        return Results.Ok(new { Status = "Connected", Timestamp = DateTime.UtcNow });
    }
    catch (Exception ex)
    {
        return Results.Problem(detail: ex.Message, statusCode: 500);
    }
});
```

### 2. مشاكل JWT Authentication
**الأعراض:**
- `401 Unauthorized`
- `Invalid token`

**نقاط التوقف الموصى بها:**
```csharp
// في JWT middleware
var token = context.Request.Headers["Authorization"].FirstOrDefault()?.Split(" ").Last();
// BREAKPOINT HERE: تتبع token extraction

// في JWT validation
var tokenValidationParameters = new TokenValidationParameters
{
    // BREAKPOINT HERE: التحقق من إعدادات JWT
};
```

### 3. مشاكل External Services (Binance/Telegram)
**الأعراض:**
- `Timeout` أو `Rate limit`
- `Invalid API key`

**نقاط التوقف:**
```csharp
// في BinanceAdapter
public async Task<bool> ValidateCredentialsAsync()
{
    // BREAKPOINT HERE: التحقق من صلاحيات API
    try
    {
        var accountInfo = await _binanceClient.GetAccountInfoAsync();
        return accountInfo != null;
    }
    catch (Exception ex)
    {
        _logger.LogError(ex, "Binance API validation failed");
        return false;
    }
}
```

---

## 📊 تصحيح الأداء والـ KPIs

### 1. تتبع الأداء
```csharp
// في PerformanceMonitorBehavior
public async Task<TResponse> Handle(TRequest request, RequestHandlerDelegate<TResponse> next, 
    CancellationToken cancellationToken)
{
    var stopwatch = Stopwatch.StartNew();
    
    // BREAKPOINT HERE: بدء قياس الأداء
    
    var response = await next();
    
    stopwatch.Stop();
    
    // BREAKPOINT HERE: نتيجة قياس الأداء
    if (stopwatch.ElapsedMilliseconds > 100) // KPI threshold
    {
        _logger.LogWarning("Performance threshold exceeded: {ElapsedMs}ms for {RequestType}", 
            stopwatch.ElapsedMilliseconds, typeof(TRequest).Name);
    }
    
    return response;
}
```

### 2. تصحيح Memory Usage
```csharp
// إضافة Memory Diagnostics
app.MapGet("/debug/memory", () => 
{
    var memory = GC.GetTotalMemory(false);
    var process = Process.GetCurrentProcess();
    
    return new
    {
        ManagedMemory = memory,
        WorkingSet = process.WorkingSet64,
        PrivateMemory = process.PrivateMemorySize64,
        VirtualMemory = process.VirtualMemorySize64,
        Timestamp = DateTime.UtcNow
    };
});
```

---

## 🔍 تصحيح الـ AI/ML Services

### 1. تصحيح Feature Extraction
```csharp
// في FeatureExtractor.cs
public async Task<List<double>> ExtractFeaturesAsync(MarketData marketData)
{
    // BREAKPOINT HERE: تتبع استخراج الميزات
    var features = new List<double>();
    
    // Technical indicators
    var sma = CalculateSMA(marketData.Prices, 20);
    var rsi = CalculateRSI(marketData.Prices, 14);
    
    // BREAKPOINT HERE: التحقق من الميزات المحسوبة
    features.Add(sma);
    features.Add(rsi);
    
    return features;
}
```

### 2. تصحيح Signal Prediction
```csharp
// في SignalPredictor.cs
public async Task<PredictionResult> PredictSignalAsync(List<double> features)
{
    // BREAKPOINT HERE: تتبع التنبؤ
    var predictionEngine = _mlContext.Model.CreatePredictionEngine<InputData, OutputData>();
    
    var inputData = new InputData { Features = features.ToArray() };
    var prediction = predictionEngine.Predict(inputData);
    
    // BREAKPOINT HERE: نتيجة التنبؤ
    var result = new PredictionResult
    {
        Signal = prediction.Prediction ? "BUY" : "SELL",
        Confidence = prediction.Probability,
        Timestamp = DateTime.UtcNow
    };
    
    return result;
}
```

---

## 🌐 تصحيح Frontend Integration

### 1. تصحيح API Calls
```csharp
// إضافة Debug Endpoints
app.MapGet("/debug/requests", async (HttpContext context, TadaolDbContext db) => 
{
    var requests = new List<object>();
    
    //BREAKPOINT HERE: تتبع الطلبات القادمة من Frontend
    context.Request.Headers.ToList().ForEach(h => 
    {
        requests.Add(new { Key = h.Key, Value = h.Value });
    });
    
    return new { Headers = requests, Timestamp = DateTime.UtcNow };
});
```

### 2. تصحيح WebSocket
```csharp
// في WebSocket handler
app.UseWebSockets();
app.Map("/ws", async (HttpContext context) => 
{
    if (context.WebSockets.IsWebSocketRequest)
    {
        var webSocket = await context.WebSockets.AcceptWebSocketAsync();
        
        // BREAKPOINT HERE: تتبع اتصالات WebSocket
        
        while (webSocket.State == WebSocketState.Open)
        {
            var buffer = new byte[1024 * 4];
            var result = await webSocket.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);
            
            // BREAKPOINT HERE: تتبع الرسائل المستلمة
        }
    }
});
```

---

## 🛠️ أدوات التصحيح المفيدة

### 1. Database Debugging
```sql
-- الاستعلامات المفيدة لتصحيح قاعدة البيانات
SELECT * FROM "Orders" WHERE "Status" = 'Pending' ORDER BY "CreatedAt" DESC;
SELECT * FROM "Trades" WHERE "ExecutedAt" > NOW() - INTERVAL '1 hour';
SELECT * FROM "TradeAudit" WHERE "Timestamp" > NOW() - INTERVAL '24 hours';
```

### 2. Redis Debugging
```bash
# أوامر Redis مفيدة
redis-cli keys "*"
redis-cli get "user:12345:orders"
redis-cli monitor
```

### 3. Docker Debugging
```bash
# تتبع حاويات Docker
docker-compose -f docker-compose.debug.yml logs -f api
docker-compose -f docker-compose.debug.yml exec api bash
docker stats
```

---

## 📝 قائمة التحقق السريع (Quick Debug Checklist)

### قبل بدء التصحيح:
- [ ] PostgreSQL يعمل على `localhost:5432`
- [ ] Redis يعمل على `localhost:6379`
- [ ] `.env` file موجود ومكتمل
- [ ] NuGet packages محدّثة
- [ ] لا يوجد build errors

### أثناء التصحيح:
- [ ] نقاط التوقف مضافة في الأماكن الصحيحة
- [ ] Logging مفعّل في مستوى Debug
- [ ] Exception handling مفصّل
- [ ] Performance monitoring فعال

### بعد اكتشاف المشكلة:
- [ ] تحليل الـ Stack trace بالكامل
- [ ] تسجيل الأسباب الجذرية في conversion_log.txt
- [ ] كتابة unit test لتغطية الحالة
- [ ] تحديث التوثيق إذا لزم الأمر

---

## 🚨 الأخطاء الشائعة وحلولها

### 1. "Cannot find database"
```csharp
// الحل: التحقق من connection string و database creation
services.AddDbContext<TadaolDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));
```

### 2. "JWT token is invalid"
```csharp
// الحل: التحقق من secret key و token generation
var token = jwtTokenHandler.CreateToken(tokenDescriptor);
// BREAKPOINT HERE: التحقق من token content
```

### 3. "External API timeout"
```csharp
// الحل: إضافة timeout و retry logic
using var cts = new CancellationTokenSource(TimeSpan.FromSeconds(30));
var result = await _httpClient.GetAsync(url, cts.Token);
```

---

## 📞 المساعدة الإضافية

### 1. ملفات مساعدة
- `src/Tadaol.API/logs/` - سجلات التطبيق
- `conversion_log.txt` - سجل التحويل
- `docs/architecture.md` - وثائق البنية

### 2. أدوات مساعدة
- **Visual Studio Diagnostic Tools** - Memory & Performance
- **SQL Server Object Explorer** - Database debugging
- **Docker Desktop** - Container management
- **Postman** - API testing

### 3. اختصارات مفيدة
- **F5** - Start Debugging
- **Ctrl+F5** - Start Without Debugging
- **F9** - Toggle Breakpoint
- **F10** - Step Over
- **F11** - Step Into
- **Shift+F11** - Step Out
- **Ctrl+Alt+E** - Exceptions Settings

---

*آخر تحديث: 14 نوفمبر 2025*  
*الإصدار: 1.0*  
*الحالة: جاهز للاستخدام*
