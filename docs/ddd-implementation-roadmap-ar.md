# خارطة طريق إعادة الهيكلة ضمن DDD و Clean Architecture

## 📋 مقدمة

بناءً على التحليل الشامل لعمليات النظام وتقييم الحالة الحالية، تم وضع خارطة طريق مفصلة لإعادة هيكلة نظام TADAOL ضمن معمارية Domain-Driven Design (DDD) و Clean Architecture. هذه الخارطة تتوافق مع تقرير المطور الأخير الذي يشير إلى اكتمال "المهمة 1" (التحقق الهندسي للـ Use Cases) وتحديد 5 مراحل للوصول إلى نظام متكامل وجاهز للربح.

---

## 🎯 الوضع الحالي والتقييم

### ✅ **ما تم إنجازه (المرحلة 0 - 1)**:
- **التحقق الهندسي (Architectural Verification)**: ✅ مكتمل
  - Use Cases و Domain Services تعمل بشكل سليم
  - التكامل مع قاعدة البيانات مكتمل
  - Clean Architecture مطبقة بشكل صحيح
- **البنية الأساسية (Foundation)**: ✅ جاهزة
  - Entities و Value Objects مكتملة
  - Repositories و Services أساسية جاهزة
  - Authentication System مكتملة ومتكاملة

### ⚠️ **ما يحتاج إلى إكمال (المراحل 2-5)**:
- **واجهة التحكم (Controllers)**: غير مكتملة
- **الخدمات الخلفية (Background Services)**: غير موجودة
- **الاختبارات الشاملة (Integration Tests)**: غير كاملة
- **الأتمتة والتشغيل المستمر**: غير مكتملة

---

## 🗺️ خارطة الطريق التنفيذية

### 🔄 **المرحلة 1: بناء الخدمات الخلفية الحيوية (Background Services)**

**الهدف:** بناء الخدمات التي تعمل باستمرار في الخلفية لجمع البيانات، مزامنة الصفقات، وحماية النظام. هذا هو أساس التشغيل الآلي.

#### 1.1. **إطار العمل للخدمات الخلفية**
```csharp
// المطلوب: إنشاء BaseBackgroundService
public abstract class BaseBackgroundService : IHostedService
{
    protected readonly ILogger _logger;
    protected readonly IConfiguration _configuration;
    protected readonly IServiceScopeFactory _scopeFactory;
    
    protected BaseBackgroundService(
        ILogger logger,
        IConfiguration configuration,
        IServiceScopeFactory scopeFactory)
    {
        _logger = logger;
        _configuration = configuration;
        _scopeFactory = scopeFactory;
    }
    
    public abstract Task StartAsync(CancellationToken cancellationToken);
    public abstract Task StopAsync(CancellationToken cancellationToken);
}
```

**الخطوات:**
- [ ] إنشاء BaseBackgroundService باستخدام IHostedService
- [ ] إضافة IConfiguration و ILogger للخدمات
- [ ] إضافة CancellationToken للإدارة الصحيحة
- [ ] إضافة Health Checks للخدمات الخلفية
- [ ] تسجيل الخدمات في Program.cs

#### 1.2. **خدمة جلب بيانات السوق (FetchMarketData) - العملية (15)**

**المكونات المطلوبة:**
```csharp
public class FetchMarketDataService : BaseBackgroundService
{
    private readonly IBinanceAdapter _binanceAdapter;
    private readonly IMarketDataRepository _marketDataRepository;
    private readonly Timer _timer;
    
    protected override async Task StartAsync(CancellationToken cancellationToken)
    {
        _timer = new Timer(FetchData, null, TimeSpan.Zero, 
            TimeSpan.FromMinutes(1)); // كل دقيقة
    }
    
    private async void FetchData(object state)
    {
        try
        {
            // جلب بيانات OHLCV من Binance
            var marketData = await _binanceAdapter.GetKlinesAsync("BTCUSDT", 
                KlineInterval.OneMinute, limit: 100);
            
            // تخزين في قاعدة البيانات
            await _marketDataRepository.AddRangeAsync(marketData);
            
            _logger.LogInformation($"Fetched {marketData.Count} market data points");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error fetching market data");
        }
    }
}
```

**الخطوات:**
- [ ] إنشاء FetchMarketDataService : IHostedService
- [ ] التكامل مع BinanceAdapter لجلب بيانات OHLCV
- [ ] إنشاء IMarketDataRepository و implementation
- [ ] تخزين البيانات في جدول MarketData
- [ ] إضافة scheduling باستخدام Timer
- [ ] إضافة error handling و retry logic
- [ ] إضافة metrics و monitoring

#### 1.3. **خدمة معالجة بيانات السوق (ProcessMarketData) - العملية (21)**

**المكونات المطلوبة:**
```csharp
public class ProcessMarketDataService : BaseBackgroundService
{
    private readonly IMarketDataRepository _marketDataRepository;
    private readonly IIndicatorCalculator _indicatorCalculator;
    private readonly ISignalGenerator _signalGenerator;
    private readonly ITradingSignalRepository _signalRepository;
    
    private async void ProcessNewData(object state)
    {
        // جلب البيانات الجديدة
        var newData = await _marketDataRepository.GetUnprocessedDataAsync();
        
        foreach (var data in newData)
        {
            // حساب المؤشرات الفنية
            var indicators = await _indicatorCalculator.CalculateAsync(data);
            
            // توليد إشارات أولية
            var signals = await _signalGenerator.GenerateSignalsAsync(data, indicators);
            
            // تخزين النتائج
            await _signalRepository.AddRangeAsync(signals);
            
            // تحديث البيانات على أنها معالجة
            data.IsProcessed = true;
            await _marketDataRepository.UpdateAsync(data);
        }
    }
}
```

**الخطوات:**
- [ ] إنشاء ProcessMarketDataService : IHostedService
- [ ] إنشاء IIndicatorCalculator لحساب المؤشرات
- [ ] إنشاء ISignalGenerator لتوليد الإشارات
- [ ] حساب المؤشرات الفنية (RSI, MACD, Bollinger)
- [ ] توليد إشارات أولية (Signals)
- [ ] تخزين النتائج في قاعدة البيانات
- [ ] إضافة real-time processing capabilities

#### 1.4. **خدمة مزامنة الأوامر (SyncOrders) - العملية (14)**

**المكونات المطلوبة:**
```csharp
public class SyncOrdersService : BaseBackgroundService
{
    private readonly IOrderRepository _orderRepository;
    private readonly IBinanceAdapter _binanceAdapter;
    private readonly ITradeAuditService _auditService;
    
    private async void SyncOrders(object state)
    {
        // جلب الأوامر من Binance
        var brokerOrders = await _binanceAdapter.GetOpenOrdersAsync();
        
        // جلب الأوامر المحلية
        var localOrders = await _orderRepository.GetOpenOrdersAsync();
        
        // مقارنة ومزامنة
        foreach (var localOrder in localOrders)
        {
            var brokerOrder = brokerOrders.FirstOrDefault(o => o.Id == localOrder.ExternalId);
            
            if (brokerOrder == null)
            {
                // الأمر غير موجود في الـ Broker - إلغاؤه
                localOrder.Status = OrderStatus.Cancelled;
                await _orderRepository.UpdateAsync(localOrder);
                
                await _auditService.RecordDiscrepancyAsync(
                    "Order not found in broker", localOrder.Id);
            }
            else if (brokerOrder.Status != localOrder.Status)
            {
                // تحديث حالة الأمر
                localOrder.Status = brokerOrder.Status;
                localOrder.UpdatedAt = DateTime.UtcNow;
                await _orderRepository.UpdateAsync(localOrder);
                
                await _auditService.RecordStatusChangeAsync(
                    localOrder.Id, localOrder.Status, brokerOrder.Status);
            }
        }
    }
}
```

**الخطوات:**
- [ ] إنشاء SyncOrdersService : IHostedService
- [ ] التكامل مع BinanceAdapter لجلب الأوامر
- [ ] مقارنة مع قاعدة البيانات المحلية
- [ ] تحديث حالات الأوامر
- [ ] تسجيل الاختلافات في TradeAudit
- [ ] إضافة reconciliation reporting
- [ ] إضافة automatic dispute detection

#### 1.5. **خدمة مطابقة الصفقات (ReconcileTrades) - العملية (22)**

**المكونات المطلوبة:**
```csharp
public class ReconcileTradesService : BaseBackgroundService
{
    private readonly ITradeRepository _tradeRepository;
    private readonly IBinanceAdapter _binanceAdapter;
    private readonly ITradeAuditService _auditService;
    
    private async void ReconcileTrades(object state)
    {
        // جلب سجل الصفقات من الـ Broker
        var brokerTrades = await _binanceAdapter.GetTradeHistoryAsync(
            DateTime.UtcNow.AddDays(-1), DateTime.UtcNow);
        
        // جلب سجلات المحلية
        var localTrades = await _tradeRepository.GetTradesAsync(
            DateTime.UtcNow.AddDays(-1), DateTime.UtcNow);
        
        // مقارنة وتحديد الاختلافات
        var discrepancies = FindDiscrepancies(localTrades, brokerTrades);
        
        foreach (var discrepancy in discrepancies)
        {
            // تصنيف الاختلافات
            var category = CategorizeDiscrepancy(discrepancy);
            
            // تسجيل الاختلافات
            await _auditService.RecordTradeDiscrepancyAsync(
                discrepancy, category);
            
            // محاولة التصحيح التلقائي
            if (category == DiscrepancyCategory.AutoCorrectable)
            {
                await AutoCorrectDiscrepancy(discrepancy);
            }
        }
    }
    
    private List<TradeDiscrepancy> FindDiscrepancies(
        List<Trade> localTrades, List<BrokerTrade> brokerTrades)
    {
        var discrepancies = new List<TradeDiscrepancy>();
        
        // الصفقات الموجودة محلياً ولكن ليست في الـ Broker
        foreach (var localTrade in localTrades)
        {
            if (!brokerTrades.Any(bt => bt.Id == localTrade.ExternalId))
            {
                discrepancies.Add(new TradeDiscrepancy
                {
                    Type = DiscrepancyType.LocalOnly,
                    Trade = localTrade,
                    Description = "Trade exists locally but not in broker"
                });
            }
        }
        
        // الصفقات الموجودة في الـ Broker ولكن ليست محلياً
        foreach (var brokerTrade in brokerTrades)
        {
            if (!localTrades.Any(lt => lt.ExternalId == brokerTrade.Id))
            {
                discrepancies.Add(new TradeDiscrepancy
                {
                    Type = DiscrepancyType.BrokerOnly,
                    BrokerTrade = brokerTrade,
                    Description = "Trade exists in broker but not locally"
                });
            }
        }
        
        return discrepancies;
    }
}
```

**الخطوات:**
- [ ] إنشاء ReconcileTradesService : IHostedService
- [ ] جلب سجل الصفقات من الـ Broker
- [ ] مقارنة مع سجلات المحلية
- [ ] تحديد الاختلافات وتصنيفها
- [ ] إنشاء audit records للـ disputes
- [ ] إضافة auto-correction capabilities
- [ ] إضافة reconciliation reports

#### 1.6. **خدمة النسخ الاحتياطي (BackupDatabase) - العملية (23)**

**المكونات المطلوبة:**
```csharp
public class BackupDatabaseService : BaseBackgroundService
{
    private readonly IBackupService _backupService;
    private readonly IConfiguration _configuration;
    private readonly ILogger<BackupDatabaseService> _logger;
    
    private async void PerformBackup(object state)
    {
        try
        {
            _logger.LogInformation("Starting database backup...");
            
            // إنشاء نسخة احتياطية
            var backupResult = await _backupService.CreateBackupAsync();
            
            if (backupResult.Success)
            {
                // تشفير النسخة الاحتياطية
                var encryptedBackup = await _backupService.EncryptBackupAsync(
                    backupResult.BackupPath);
                
                // التخزين في مكان آمن
                var cloudPath = await _backupService.UploadToCloudAsync(
                    encryptedBackup);
                
                _logger.LogInformation($"Backup completed successfully: {cloudPath}");
                
                // cleanup النسخ القديمة
                await _backupService.CleanupOldBackupsAsync();
            }
            else
            {
                _logger.LogError($"Backup failed: {backupResult.ErrorMessage}");
                await _backupService.SendBackupFailureNotificationAsync(
                    backupResult.ErrorMessage);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Critical error during backup");
            await _backupService.SendCriticalErrorNotificationAsync(ex);
        }
    }
}
```

**الخطوات:**
- [ ] إنشاء BackupDatabaseService : IHostedService
- [ ] إنشاء IBackupService interface و implementation
- [ ] استخدام Entity Framework Core للـ backup
- [ ] تشفير النسخة الاحتياطية
- [ ] التخزين في مكان آمن (Cloud/Local)
- [ ] cleanup النسخ القديمة
- [ ] إضافة backup verification
- [ ] إضافة backup notifications

---

### 🔄 **المرحلة 2: إكمال سياق التداول (Trading Context)**

**الهدف:** التأكد من أن جميع عمليات التداول الأساسية تعمل بشكل كامل وسليم.

#### 2.1. **إكمال عملية إلغاء الأمر (CancelOrder) - العملية (3)**

**المكونات المطلوبة:**
```csharp
// Command
public record CancelOrderCommand : IRequest<CancelOrderResult>
{
    public Guid OrderId { get; init; }
    public string Reason { get; init; }
    public Guid UserId { get; init; }
}

// Handler
public class CancelOrderHandler : IRequestHandler<CancelOrderCommand, CancelOrderResult>
{
    private readonly IOrderRepository _orderRepository;
    private readonly IBinanceAdapter _binanceAdapter;
    private readonly IPositionRepository _positionRepository;
    private readonly IMediator _mediator;
    private readonly ILogger<CancelOrderHandler> _logger;
    
    public async Task<CancelOrderResult> Handle(
        CancelOrderCommand request, CancellationToken cancellationToken)
    {
        // جلب الأمر
        var order = await _orderRepository.GetByIdAsync(request.OrderId);
        if (order == null)
            return CancelOrderResult.Failure("Order not found");
            
        // التحقق من الصلاحيات
        if (order.UserId != request.UserId)
            return CancelOrderResult.Failure("Unauthorized");
            
        if (!order.CanBeCancelled())
            return CancelOrderResult.Failure("Order cannot be cancelled");
        
        try
        {
            // إلغاء الأمر في الـ Broker
            var cancelResult = await _binanceAdapter.CancelOrderAsync(
                order.ExternalId);
                
            if (cancelResult.Success)
            {
                // تحديث حالة الأمر
                order.Status = OrderStatus.Cancelled;
                order.CancelledAt = DateTime.UtcNow;
                order.CancelReason = request.Reason;
                await _orderRepository.UpdateAsync(order);
                
                // تحديث المراكز المتأثرة
                await UpdateAffectedPositionsAsync(order);
                
                // نشر الحدث
                await _mediator.Publish(new OrderCancelledEvent(order));
                
                _logger.LogInformation($"Order {order.Id} cancelled successfully");
                
                return CancelOrderResult.Success(order);
            }
            else
            {
                return CancelOrderResult.Failure(
                    $"Failed to cancel order: {cancelResult.ErrorMessage}");
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error cancelling order {request.OrderId}");
            return CancelOrderResult.Failure("Internal error");
        }
    }
    
    private async Task UpdateAffectedPositionsAsync(Order order)
    {
        // تحديث المراكز المفتوحة المتأثرة
        var positions = await _positionRepository.GetByOrderIdAsync(order.Id);
        
        foreach (var position in positions)
        {
            if (position.Status == PositionStatus.Open)
            {
                // إغلاق جزئي أو كلي للمركز
                position.Status = PositionStatus.Closed;
                position.ClosedAt = DateTime.UtcNow;
                position.CloseReason = "Order Cancelled";
                
                await _positionRepository.UpdateAsync(position);
            }
        }
    }
}

// Result
public record CancelOrderResult
{
    public bool Success { get; init; }
    public Order Order { get; init; }
    public string ErrorMessage { get; init; }
    
    public static CancelOrderResult Success(Order order) =>
        new() { Success = true, Order = order };
        
    public static CancelOrderResult Failure(string errorMessage) =>
        new() { Success = false, ErrorMessage = errorMessage };
}
```

**الخطوات:**
- [ ] إنشاء CancelOrderCommand في Application Layer
- [ ] إنشاء CancelOrderHandler مع MediatR
- [ ] التكامل مع BinanceAdapter للإلغاء الفعلي
- [ ] تحديث حالة الأمر في IOrderRepository
- [ ] تحديث المراكز (Position) المتأثرة
- [ ] نشر OrderCancelledEvent
- [ ] إضافة Validation لـ CancelOrder
- [ ] إضافة CancelOrderController endpoint
- [ ] إضافة اختبارات الوحدة والتكامل

#### 2.2. **إصلاح جلب رصيد الحساب (GetAccountBalance) - العملية (4)**

**المكونات المطلوبة:**
```csharp
public class GetAccountBalanceQuery : IRequest<AccountBalanceResult>
{
    public Guid AccountId { get; init; }
    public Guid UserId { get; init; }
}

public class GetAccountBalanceHandler : IRequestHandler<
    GetAccountBalanceQuery, AccountBalanceResult>
{
    private readonly IAccountRepository _accountRepository;
    private readonly IBinanceAdapter _binanceAdapter;
    private readonly ICacheService _cacheService;
    private readonly ILogger<GetAccountBalanceHandler> _logger;
    
    public async Task<AccountBalanceResult> Handle(
        GetAccountBalanceQuery request, CancellationToken cancellationToken)
    {
        // التحقق من الصلاحيات
        var account = await _accountRepository.GetByIdAsync(request.AccountId);
        if (account == null)
            return AccountBalanceResult.Failure("Account not found");
            
        if (account.UserId != request.UserId)
            return AccountBalanceResult.Failure("Unauthorized");
        
        // التحقق من الـ cache أولاً
        var cacheKey = $"account_balance_{request.AccountId}";
        var cachedBalance = await _cacheService.GetAsync<AccountBalance>(cacheKey);
        
        if (cachedBalance != null)
        {
            return AccountBalanceResult.Success(cachedBalance);
        }
        
        try
        {
            // جلب الرصيد الفعلي من الـ Broker
            var brokerBalance = await _binanceAdapter.GetAccountBalanceAsync();
            
            // حساب الرصيد المتاح
            var availableBalance = CalculateAvailableBalance(
                brokerBalance.TotalBalance, account.LockedAmount);
            
            // تحويل العملات إذا لزم
            var convertedBalance = await ConvertCurrenciesAsync(
                availableBalance, account.PreferredCurrency);
            
            // إنشاء كائن الرصيد
            var accountBalance = new AccountBalance
            {
                AccountId = request.AccountId,
                TotalBalance = convertedBalance.Total,
                AvailableBalance = convertedBalance.Available,
                LockedBalance = convertedBalance.Locked,
                Currency = account.PreferredCurrency,
                UpdatedAt = DateTime.UtcNow,
                BrokerBalance = brokerBalance
            };
            
            // تحديث الرصيد في قاعدة البيانات
            account.Balance = convertedBalance.Total;
            account.AvailableBalance = convertedBalance.Available;
            account.BalanceUpdatedAt = DateTime.UtcNow;
            await _accountRepository.UpdateAsync(account);
            
            // تخزين في الـ cache لمدة 5 دقائق
            await _cacheService.SetAsync(cacheKey, accountBalance, 
                TimeSpan.FromMinutes(5));
            
            return AccountBalanceResult.Success(accountBalance);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error getting balance for account {request.AccountId}");
            return AccountBalanceResult.Failure("Failed to fetch balance");
        }
    }
    
    private decimal CalculateAvailableBalance(decimal totalBalance, decimal lockedAmount)
    {
        return Math.Max(0, totalBalance - lockedAmount);
    }
    
    private async Task<ConvertedBalance> ConvertCurrenciesAsync(
        decimal amount, string targetCurrency)
    {
        // تحويل العملات باستخدام أسعار الصرف الحالية
        var exchangeRates = await _binanceAdapter.GetExchangeRatesAsync();
        
        if (targetCurrency == "USDT")
            return new ConvertedBalance { Total = amount, Available = amount };
            
        var rate = exchangeRates.FirstOrDefault(r => r.From == "USDT" && r.To == targetCurrency);
        if (rate != null)
        {
            var convertedAmount = amount * rate.Rate;
            return new ConvertedBalance { Total = convertedAmount, Available = convertedAmount };
        }
        
        throw new InvalidOperationException($"Exchange rate for {targetCurrency} not found");
    }
}

public record AccountBalance
{
    public Guid AccountId { get; init; }
    public decimal TotalBalance { get; init; }
    public decimal AvailableBalance { get; init; }
    public decimal LockedBalance { get; init; }
    public string Currency { get; init; }
    public DateTime UpdatedAt { get; init; }
    public BrokerBalance BrokerBalance { get; init; }
}
```

**الخطوات:**
- [ ] تعديل GetAccountBalanceQuery لجلب الرصيد الحقيقي
- [ ] تحديث AccountRepository ليشمل Balance calculation
- [ ] التكامل مع BinanceAdapter لجلب الرصيد الفعلي
- [ ] حساب الرصيد المتاح (Available Balance)
- [ ] دعم تحويل العملات (Currency Conversion)
- [ ] إضافة caching للرصيد
- [ ] تحديث Account entity ليشمل حقول الرصيد
- [ ] إضافة اختبارات الوحدة والتكامل

#### 2.3. **إكمال مدير المحفظة (Portfolio Manager)**

**المكونات المطلوبة:**
```csharp
public class PositionDomainService
{
    private readonly IPositionRepository _positionRepository;
    private readonly IOrderRepository _orderRepository;
    private readonly ITradeRepository _tradeRepository;
    private readonly IMediator _mediator;
    private readonly ILogger<PositionDomainService> _logger;
    
    public async Task<Position> UpdatePositionFromOrderAsync(Order order)
    {
        var position = await GetOrCreatePositionAsync(order);
        
        if (order.Type == OrderType.Buy)
        {
            // أمر شراء - فتح أو إضافة لمركز
            await ProcessBuyOrderAsync(position, order);
        }
        else if (order.Type == OrderType.Sell)
        {
            // أمر بيع - إغلاق أو تقليل مركز
            await ProcessSellOrderAsync(position, order);
        }
        
        // حساب P&L للمركز
        await CalculatePositionPnLAsync(position);
        
        // تحديث المركز
        await _positionRepository.UpdateAsync(position);
        
        // نشر حدث تحديث المركز
        await _mediator.Publish(new PositionUpdatedEvent(position));
        
        return position;
    }
    
    private async Task ProcessBuyOrderAsync(Position position, Order order)
    {
        if (position.Status == PositionStatus.Closed)
        {
            // فتح مركز جديد
            position.Status = PositionStatus.Open;
            position.OpenedAt = order.ExecutedAt;
            position.EntryPrice = order.Price;
            position.Quantity = order.Quantity;
            position.Side = PositionSide.Long;
        }
        else if (position.Status == PositionStatus.Open && position.Side == PositionSide.Short)
        {
            // إغلاق مركز بيع قصير وفتح مركز شراء طويل
            await ClosePositionAsync(position, order);
            position = await OpenNewPositionAsync(order, PositionSide.Long);
        }
        else
        {
            // إضافة لمركز شراء طويل موجود
            position.Quantity += order.Quantity;
            await AdjustAverageEntryPriceAsync(position, order);
        }
    }
    
    private async Task ProcessSellOrderAsync(Position position, Order order)
    {
        if (position.Status == PositionStatus.Closed)
        {
            // فتح مركز بيع قصير
            position.Status = PositionStatus.Open;
            position.OpenedAt = order.ExecutedAt;
            position.EntryPrice = order.Price;
            position.Quantity = order.Quantity;
            position.Side = PositionSide.Short;
        }
        else if (position.Status == PositionStatus.Open)
        {
            // إغلاق جزئي أو كلي للمركز
            var remainingQuantity = position.Quantity - order.Quantity;
            
            if (remainingQuantity <= 0)
            {
                // إغلاق كلي للمركز
                await ClosePositionAsync(position, order);
            }
            else
            {
                // إغلاق جزئي
                await PartiallyClosePositionAsync(position, order);
                position.Quantity = remainingQuantity;
            }
        }
    }
    
    private async Task ClosePositionAsync(Position position, Order closingOrder)
    {
        var currentPrice = closingOrder.Price;
        var pnl = CalculatePnL(position, currentPrice, position.Quantity);
        
        position.Status = PositionStatus.Closed;
        position.ClosedAt = closingOrder.ExecutedAt;
        position.ExitPrice = currentPrice;
        position.RealizedPnL = pnl;
        position.CloseReason = "Trade Executed";
        
        // إنشاء سجل تجارة
        var trade = new Trade
        {
            PositionId = position.Id,
            EntryPrice = position.EntryPrice,
            ExitPrice = currentPrice,
            Quantity = Math.Min(position.Quantity, closingOrder.Quantity),
            PnL = pnl,
            OpenedAt = position.OpenedAt,
            ClosedAt = closingOrder.ExecutedAt,
            Side = position.Side
        };
        
        await _tradeRepository.AddAsync(trade);
        
        // نشر حدث إغلاق المركز
        await _mediator.Publish(new PositionClosedEvent(position, trade));
    }
    
    private decimal CalculatePnL(Position position, decimal exitPrice, decimal quantity)
    {
        if (position.Side == PositionSide.Long)
        {
            return (exitPrice - position.EntryPrice) * quantity;
        }
        else // Short
        {
            return (position.EntryPrice - exitPrice) * quantity;
        }
    }
}
```

**الخطوات:**
- [ ] تحديث CreateOrderHandler لتحديث Position
- [ ] إنشاء PositionDomainService لإدارة المراكز
- [ ] إغلاق المراكز عند تنفيذ الأوامر المعاكسة
- [ ] حساب P&L للمراكز المفتوحة
- [ ] تسجيل جميع العمليات في TradeAudit
- [ ] إضافة Position-level risk checks
- [ ] إنشاء Position events و handlers
- [ ] إضافة اختبارات شاملة للـ Position management

---

### 🤖 **المرحلة 3: إكمال سياق المخاطر والذكاء الاصطناعي (Risk & AI Context)**

**الهدف:** تفعيل خدمات الذكاء والمخاطر بدلاً من الاعتماد على بيانات ثابتة.

#### 3.1. **تفعيل التحقق من المخاطر (ValidateRisk) - العملية (12)**

**المكونات المطلوبة:**
```csharp
public interface IRiskService
{
    Task<RiskValidationResult> ValidateOrderAsync(Order order, Account account);
    Task<RiskMetrics> CalculateRiskMetricsAsync(Guid accountId);
    Task<bool> CheckDailyLossLimitAsync(Guid accountId);
    Task<bool> CheckPositionSizeAsync(decimal size, Guid accountId);
}

public class RiskService : IRiskService
{
    private readonly IPositionRepository _positionRepository;
    private readonly ITradeRepository _tradeRepository;
    private readonly ISystemDefaultRepository _systemDefaultRepository;
    private readonly ITradingLevelRepository _tradingLevelRepository;
    private readonly ILogger<RiskService> _logger;
    
    public async Task<RiskValidationResult> ValidateOrderAsync(
        Order order, Account account)
    {
        var riskChecks = new List<RiskCheck>();
        
        // 1. التحقق من حجم المركز
        var positionSizeCheck = await CheckPositionSizeAsync(
            order.Quantity, account.UserId);
        riskChecks.Add(positionSizeCheck);
        
        // 2. التحقق من حدود الخسارة اليومية
        var dailyLossCheck = await CheckDailyLossLimitAsync(account.Id);
        riskChecks.Add(dailyLossCheck);
        
        // 3. التحقق من Max Drawdown
        var drawdownCheck = await CheckMaxDrawdownAsync(account.Id);
        riskChecks.Add(drawdownCheck);
        
        // 4. التحقق من نسبة المخاطر
        var riskRatioCheck = await CheckRiskRatioAsync(account.Id);
        riskChecks.Add(riskRatioCheck);
        
        // 5. التحقق من مستوى التداول
        var tradingLevelCheck = await CheckTradingLevelLimitsAsync(order, account);
        riskChecks.Add(tradingLevelCheck);
        
        var overallResult = CombineRiskChecks(riskChecks);
        
        // تسجيل قرار المخاطر
        await LogRiskDecisionAsync(order, overallResult);
        
        return overallResult;
    }
    
    private async Task<RiskCheck> CheckPositionSizeAsync(decimal size, Guid userId)
    {
        var maxPositionSize = await GetMaxPositionSizeAsync(userId);
        
        if (size > maxPositionSize)
        {
            return RiskCheck.Rejected(
                $"Position size {size} exceeds maximum {maxPositionSize}",
                RiskLevel.High);
        }
        
        return RiskCheck.Passed();
    }
    
    private async Task<RiskCheck> CheckDailyLossLimitAsync(Guid accountId)
    {
        var dailyLossLimit = await GetDailyLossLimitAsync(accountId);
        var currentDailyLoss = await GetCurrentDailyLossAsync(accountId);
        
        if (currentDailyLoss >= dailyLossLimit)
        {
            return RiskCheck.Rejected(
                $"Daily loss {currentDailyLoss} exceeds limit {dailyLossLimit}",
                RiskLevel.High);
        }
        
        return RiskCheck.Passed();
    }
    
    private async Task<RiskCheck> CheckMaxDrawdownAsync(Guid accountId)
    {
        var maxDrawdownLimit = await GetMaxDrawdownLimitAsync(accountId);
        var currentDrawdown = await CalculateCurrentDrawdownAsync(accountId);
        
        if (currentDrawdown >= maxDrawdownLimit)
        {
            return RiskCheck.Rejected(
                $"Current drawdown {currentDrawdown:P} exceeds limit {maxDrawdownLimit:P}",
                RiskLevel.High);
        }
        
        return RiskCheck.Passed();
    }
    
    private async Task<RiskCheck> CheckTradingLevelLimitsAsync(
        Order order, Account account)
    {
        var tradingLevel = await _tradingLevelRepository.GetByIdAsync(
            account.TradingLevelId);
        
        if (order.Quantity > tradingLevel.MaxPositionSize)
        {
            return RiskCheck.Rejected(
                $"Order quantity exceeds trading level limit",
                RiskLevel.Medium);
        }
        
        return RiskCheck.Passed();
    }
}

public class RiskValidationBehavior<TRequest, TResponse> : 
    IPipelineBehavior<TRequest, TResponse>
    where TRequest : notnull
{
    private readonly IRiskService _riskService;
    private readonly ILogger<RiskValidationBehavior<TRequest, TResponse>> _logger;
    
    public async Task<TResponse> Handle(
        TRequest request, RequestHandlerDelegate<TResponse> next, 
        CancellationToken cancellationToken)
    {
        // التحقق إذا كان الطلب هو أمر تداول
        if (request is OrderCommand orderCommand)
        {
            var order = ExtractOrderFromCommand(orderCommand);
            var account = await GetAccountAsync(order.AccountId);
            
            // التحقق من المخاطر
            var riskResult = await _riskService.ValidateOrderAsync(order, account);
            
            if (!riskResult.IsValid)
            {
                _logger.LogWarning(
                    "Order rejected due to risk validation: {Reason}", 
                    riskResult.RejectionReason);
                
                // إرجاع نتيجة الرفض
                return CreateRejectedResponse<TResponse>(riskResult);
            }
        }
        
        // تمرير الطلب إلى الـ Handler التالي
        return await next();
    }
}
```

**الخطوات:**
- [ ] إنشاء IRiskService interface
- [ ] إنشاء RiskService implementation
- [ ] إكمال RiskValidationBehavior implementation
- [ ] التحقق من Max Drawdown
- [ ] التحقق من Max Position Size
- [ ] التحقق من Daily Loss Limits
- [ ] إضافة Risk Score calculation
- [ ] تسجيل قرارات المخاطر في TradeAudit
- [ ] إضافة Risk Metrics dashboard
- [ ] إضافة اختبارات المخاطر

#### 3.2. **إصلاح خدمات الذكاء الاصطناعي - العمليات (5 & 6)**

**المكونات المطلوبة:**
```csharp
public class AdvancedFeatureExtractor : IFeatureExtractor
{
    private readonly IMarketDataRepository _marketDataRepository;
    private readonly IIndicatorCalculator _indicatorCalculator;
    private readonly ILogger<AdvancedFeatureExtractor> _logger;
    
    public async Task<decimal[]> ExtractFeaturesAsync(string symbol, 
        DateTime startTime, DateTime endTime)
    {
        // جلب البيانات التاريخية
        var marketData = await _marketDataRepository.GetDataAsync(
            symbol, startTime, endTime);
        
        if (marketData.Count < 100)
        {
            throw new InsufficientDataException(
                "Not enough market data for feature extraction");
        }
        
        var features = new List<decimal>();
        
        // 1. حساب المؤشرات الفنية
        var indicators = await _indicatorCalculator.CalculateAsync(marketData);
        
        // 2. استخلاص المميزات الأساسية
        features.AddRange(ExtractBasicFeatures(marketData));
        
        // 3. إضافة مؤشرات الاتجاه
        features.AddRange(ExtractTrendFeatures(indicators));
        
        // 4. إضافة مؤشرات الزخم
        features.AddRange(ExtractVolatilityFeatures(indicators));
        
        // 5. إضافة مؤشرات الزخم
        features.AddRange(ExtractMomentumFeatures(indicators));
        
        // 6. إضافة مؤشرات الحجم
        features.AddRange(ExtractVolumeFeatures(marketData));
        
        // 7. إضافة مميزات زمنية
        features.AddRange(ExtractTimeFeatures(endTime));
        
        // 8. تطبيع المميزات
        var normalizedFeatures = NormalizeFeatures(features);
        
        return normalizedFeatures.ToArray();
    }
    
    private List<decimal> ExtractBasicFeatures(List<MarketData> data)
    {
        var latest = data.Last();
        var features = new List<decimal>();
        
        // السعر الحالي والسعر الافتتاحي
        features.Add(latest.Close);
        features.Add(latest.Open);
        features.Add(latest.High);
        features.Add(latest.Low);
        
        // التغيرات السعرية
        features.Add((latest.Close - latest.Open) / latest.Open * 100); // % change
        features.Add((latest.High - latest.Low) / latest.Close * 100); // % range
        
        return features;
    }
    
    private List<decimal> ExtractTrendFeatures(Indicators indicators)
    {
        var features = new List<decimal>();
        
        // مؤشرات الاتجاه
        features.Add(indicators.Sma20); // Simple Moving Average
        features.Add(indicators.Ema12); // Exponential Moving Average
        features.Add(indicators.Ema26); // Exponential Moving Average
        
        // MACD
        features.Add(indicators.MacdLine);
        features.Add(indicators.MacdSignal);
        features.Add(indicators.MacdHistogram);
        
        // إشارات الاتجاه
        features.Add(indicators.Adx); // Average Directional Index
        
        return features;
    }
    
    private List<decimal> ExtractVolatilityFeatures(Indicators indicators)
    {
        var features = new List<decimal>();
        
        // مؤشرات الزخم
        features.Add(indicators.BollingerUpper);
        features.Add(indicators.BollingerMiddle);
        features.Add(indicators.BollingerLower);
        features.Add(indicators.Atr); // Average True Range
        
        // حساب نسبة الزخم
        var bollingerWidth = (indicators.BollingerUpper - indicators.BollingerLower) 
            / indicators.BollingerMiddle * 100;
        features.Add(bollingerWidth);
        
        return features;
    }
}

public class AdvancedSignalPredictor : ISignalPredictor
{
    private readonly IModelRegistry _modelRegistry;
    private readonly IFeatureExtractor _featureExtractor;
    private readonly ILogger<AdvancedSignalPredictor> _logger;
    
    public async Task<PredictionResult> PredictSignalAsync(
        string symbol, PredictionRequest request)
    {
        try
        {
            // جلب النموذج النشط
            var model = await _modelRegistry.GetActiveModelAsync(symbol);
            
            // استخلاص المميزات
            var features = await _featureExtractor.ExtractFeaturesAsync(
                symbol, request.StartTime, request.EndTime);
            
            // التحقق من جودة المميزات
            var featureQuality = ValidateFeatureQuality(features);
            if (!featureQuality.IsValid)
            {
                return PredictionResult.Rejected(
                    $"Poor feature quality: {featureQuality.Issues}");
            }
            
            // التنبؤ باستخدام النموذج
            var prediction = await model.PredictAsync(features);
            
            // حساب الثقة
            var confidence = CalculateConfidence(prediction, features);
            
            // التحقق من الحد الأدنى للثقة
            var minConfidence = await GetMinimumConfidenceAsync(symbol);
            if (confidence < minConfidence)
            {
                return PredictionResult.Rejected(
                    $"Confidence {confidence:P} below minimum {minConfidence:P}");
            }
            
            // إنشاء النتيجة
            var result = new PredictionResult
            {
                Symbol = symbol,
                Signal = prediction.Signal,
                Confidence = confidence,
                PredictedAt = DateTime.UtcNow,
                Features = features,
                ModelVersion = model.Version,
                IsValid = true
            };
            
            // تسجيل النتيجة
            await LogPredictionAsync(result);
            
            return result;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error predicting signal for {symbol}");
            return PredictionResult.Error(ex.Message);
        }
    }
    
    private decimal CalculateConfidence(Prediction prediction, decimal[] features)
    {
        // حساب الثقة بناءً على:
        // 1. ثقة النموذج الداخلية
        // 2. تطابق المميزات مع بيانات التدريب
        // 3. استقرار الإشارة عبر المميزات
        
        var modelConfidence = prediction.ModelConfidence;
        var featureAlignment = CalculateFeatureAlignment(features);
        var signalConsistency = CalculateSignalConsistency(prediction);
        
        return (modelConfidence + featureAlignment + signalConsistency) / 3;
    }
}

public interface IModelRegistry
{
    Task<MLModel> GetActiveModelAsync(string symbol);
    Task RegisterModelAsync(string symbol, MLModel model);
    Task<List<ModelPerformance>> GetModelPerformanceAsync(string symbol);
}

public class ModelRegistry : IModelRegistry
{
    private readonly IModelRepository _modelRepository;
    private readonly ICacheService _cacheService;
    
    public async Task<MLModel> GetActiveModelAsync(string symbol)
    {
        var cacheKey = $"active_model_{symbol}";
        
        // التحقق من الـ cache أولاً
        var cachedModel = await _cacheService.GetAsync<MLModel>(cacheKey);
        if (cachedModel != null)
            return cachedModel;
        
        // جلب النموذج النشط من قاعدة البيانات
        var activeModel = await _modelRepository.GetActiveModelAsync(symbol);
        
        if (activeModel != null)
        {
            // تخزين في الـ cache
            await _cacheService.SetAsync(cacheKey, activeModel, 
                TimeSpan.FromHours(1));
        }
        
        return activeModel;
    }
}
```

**الخطوات:**
- [ ] استبدال القيم الثابتة في FeatureExtractor
- [ ] إنشاء FeatureCalculatorService حقيقي
- [ ] تحديث SignalPredictor لاستخدام نماذج ML.NET حقيقية
- [ ] إضافة Model Registry لإدارة النماذج
- [ ] إضافة Model Versioning و A/B testing
- [ ] تسجيل AI Actions في AiAction entity
- [ ] إضافة confidence thresholds dynamically
- [ ] إضافة model performance monitoring
- [ ] إضافة automated model retraining

#### 3.3. **بناء خدمة حساب المقاييس (CalculateRiskMetrics) - العملية (13)**

**المكونات المطلوبة:**
```csharp
public class CalculateRiskMetricsCommand : IRequest<RiskMetricsResult>
{
    public Guid AccountId { get; init; }
    public DateTime StartDate { get; init; }
    public DateTime EndDate { get; init; }
}

public class CalculateRiskMetricsHandler : IRequestHandler<
    CalculateRiskMetricsCommand, RiskMetricsResult>
{
    private readonly ITradeRepository _tradeRepository;
    private readonly IPositionRepository _positionRepository;
    private readonly IAccountRepository _accountRepository;
    private readonly IRiskCalculationService _riskService;
    
    public async Task<RiskMetricsResult> Handle(
        CalculateRiskMetricsCommand request, CancellationToken cancellationToken)
    {
        try
        {
            // جلب البيانات التاريخية
            var trades = await _tradeRepository.GetTradesAsync(
                request.AccountId, request.StartDate, request.EndDate);
            
            var positions = await _positionRepository.GetPositionsAsync(
                request.AccountId, request.StartDate, request.EndDate);
            
            // حساب المقاييس المتقدمة
            var riskMetrics = new RiskMetrics
            {
                AccountId = request.AccountId,
                PeriodStart = request.StartDate,
                PeriodEnd = request.EndDate,
                
                // Value at Risk (VaR)
                VaR95 = await _riskService.CalculateVaRAsync(trades, 0.95),
                VaR99 = await _riskService.CalculateVaRAsync(trades, 0.99),
                
                // Sharpe Ratio
                SharpeRatio = await _riskService.CalculateSharpeRatioAsync(trades),
                
                // Max Drawdown
                MaxDrawdown = await _riskService.CalculateMaxDrawdownAsync(trades),
                MaxDrawdownDuration = await _riskService.CalculateDrawdownDurationAsync(trades),
                
                // Beta و Alpha
                Beta = await _riskService.CalculateBetaAsync(trades),
                Alpha = await _riskService.CalculateAlphaAsync(trades),
                
                // إحصائيات أساسية
                TotalTrades = trades.Count,
                WinningTrades = trades.Count(t => t.PnL > 0),
                LosingTrades = trades.Count(t => t.PnL < 0),
                WinRate = trades.Count == 0 ? 0 : (decimal)trades.Count(t => t.PnL > 0) / trades.Count,
                AverageWin = trades.Where(t => t.PnL > 0).DefaultIfEmpty().Average(t => t.PnL),
                AverageLoss = trades.Where(t => t.PnL < 0).DefaultIfEmpty().Average(t => t.PnL),
                ProfitFactor = CalculateProfitFactor(trades),
                
                // مقاييس إضافية
                CalmarRatio = await _riskService.CalculateCalmarRatioAsync(trades),
                SortinoRatio = await _riskService.CalculateSortinoRatioAsync(trades),
                InformationRatio = await _riskService.CalculateInformationRatioAsync(trades)
            };
            
            // تخزين النتائج
            await _riskService.SaveRiskMetricsAsync(riskMetrics);
            
            return RiskMetricsResult.Success(riskMetrics);
        }
        catch (Exception ex)
        {
            return RiskMetricsResult.Error($"Failed to calculate risk metrics: {ex.Message}");
        }
    }
}

public interface IRiskCalculationService
{
    Task<decimal> CalculateVaRAsync(List<Trade> trades, decimal confidenceLevel);
    Task<decimal> CalculateSharpeRatioAsync(List<Trade> trades);
    Task<decimal> CalculateMaxDrawdownAsync(List<Trade> trades);
    Task<int> CalculateDrawdownDurationAsync(List<Trade> trades);
    Task<decimal> CalculateBetaAsync(List<Trade> trades);
    Task<decimal> CalculateAlphaAsync(List<Trade> trades);
    Task<decimal> CalculateCalmarRatioAsync(List<Trade> trades);
    Task<decimal> CalculateSortinoRatioAsync(List<Trade> trades);
    Task<decimal> CalculateInformationRatioAsync(List<Trade> trades);
    Task SaveRiskMetricsAsync(RiskMetrics metrics);
}
```

**الخطوات:**
- [ ] إنشاء CalculateRiskMetricsCommand/Handler
- [ ] حساب VaR (Value at Risk)
- [ ] حساب Sharpe Ratio
- [ ] حساب Max Drawdown
- [ ] حساب Beta و Alpha
- [ ] تخزين النتائج في RiskMetrics entity
- [ ] إنشاء RiskMetricsService للعمليات الدورية
- [ ] إضافة Risk Metrics dashboard
- [ ] إضافة alerts للمخاطر العالية
- [ ] إضافة historical risk tracking

---

### 🔒 **المرحلة 4: إكمال سياق المصادقة والإعدادات (Auth & Settings)**

**الهدف:** تقوية نظام الأمان وإدارة الإعدادات.

#### 4.1. **تقوية نظام المصادقة - العمليات (8 & 9)**

**المكونات المطلوبة:**
```csharp
public class EnhancedAuthenticationService : IAuthenticationService
{
    private readonly IUserRepository _userRepository;
    private readonly ICacheService _cacheService;
    private readonly IEmailService _emailService;
    private readonly ILogger<EnhancedAuthenticationService> _logger;
    
    public async Task<AuthResult> LoginAsync(LoginRequest request)
    {
        // التحقق من Rate Limiting
        var rateLimitKey = $"login_attempts_{request.Email}";
        var attempts = await _cacheService.GetAsync<int>(rateLimitKey) ?? 0;
        
        if (attempts >= 5)
        {
            return AuthResult.Locked("Too many login attempts. Please try again later.");
        }
        
        // جلب المستخدم
        var user = await _userRepository.GetByEmailAsync(request.Email);
        if (user == null)
        {
            await IncrementLoginAttemptsAsync(rateLimitKey);
            return AuthResult.Failed("Invalid email or password");
        }
        
        // التحقق من حالة الحساب
        if (user.IsLocked)
        {
            return AuthResult.Locked("Account is locked. Please contact support.");
        }
        
        // التحقق من كلمة المرور
        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
        {
            await IncrementLoginAttemptsAsync(rateLimitKey);
            await LogFailedLoginAsync(user, request);
            return AuthResult.Failed("Invalid email or password");
        }
        
        // تسجيل الدخول الناجح
        await LogSuccessfulLoginAsync(user, request);
        
        // إنشاء Tokens
        var accessToken = GenerateJwtToken(user);
        var refreshToken = GenerateRefreshToken();
        
        // تخزين Refresh Token
        await StoreRefreshTokenAsync(user.Id, refreshToken);
        
        // مسح محاولات الدخول الفاشلة
        await _cacheService.RemoveAsync(rateLimitKey);
        
        return AuthResult.Success(accessToken, refreshToken, user);
    }
    
    private async Task IncrementLoginAttemptsAsync(string key)
    {
        var attempts = await _cacheService.GetAsync<int>(key) ?? 0;
        await _cacheService.SetAsync(key, attempts + 1, TimeSpan.FromMinutes(15));
    }
    
    private async Task LogFailedLoginAsync(User user, LoginRequest request)
    {
        var loginAttempt = new LoginAttempt
        {
            UserId = user.Id,
            Email = request.Email,
            IpAddress = request.IpAddress,
            UserAgent = request.UserAgent,
            AttemptedAt = DateTime.UtcNow,
            Success = false,
            Reason = "Invalid password"
        };
        
        await _userRepository.AddLoginAttemptAsync(loginAttempt);
        
        // قفل الحساب بعد 5 محاولات فاشلة
        var recentFailures = await _userRepository.GetRecentFailedAttemptsAsync(user.Id, 24);
        if (recentFailures.Count >= 5)
        {
            user.IsLocked = true;
            user.LockedAt = DateTime.UtcNow;
            user.LockReason = "Multiple failed login attempts";
            await _userRepository.UpdateAsync(user);
            
            // إرسال إشعار القفل
            await _emailService.SendAccountLockedEmailAsync(user);
        }
    }
}

public class TwoFactorAuthService
{
    public async Task<bool> SendTwoFactorCodeAsync(Guid userId)
    {
        var code = GenerateSecureCode();
        var expiresAt = DateTime.UtcNow.AddMinutes(5);
        
        // تخزين الكود
        await _cacheService.SetAsync($"2fa_{userId}", 
            new TwoFactorCode { Code = code, ExpiresAt = expiresAt }, 
            TimeSpan.FromMinutes(5));
        
        // إرسال الكود عبر Email/SMS
        await _notificationService.SendTwoFactorCodeAsync(userId, code);
        
        return true;
    }
    
    public async Task<bool> VerifyTwoFactorCodeAsync(Guid userId, string code)
    {
        var storedCode = await _cacheService.GetAsync<TwoFactorCode>($"2fa_{userId}");
        
        if (storedCode == null || storedCode.ExpiresAt < DateTime.UtcNow)
            return false;
        
        return storedCode.Code == code;
    }
}
```

**الخطوات:**
- [ ] إضافة Rate Limiting لل Login (Redis)
- [ ] تتبع محاولات الدخول الفاشلة
- [ ] إضافة Account Lockout mechanism
- [ ] إكمال Email Verification workflow
- [ ] إضافة 2FA (Two-Factor Authentication)
- [ ] تحسين Password Strength validation
- [ ] إضافة IP-based security checks
- [ ] إضافة login attempt monitoring
- [ ] إضافة security alerts

#### 4.2. **إكمال عمليات التوكن وكلمة المرور - العمليات (10 & 11)**

**المكونات المطلوبة:**
```csharp
public class RefreshTokenService : IRefreshTokenService
{
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IUserRepository _userRepository;
    private readonly IJwtService _jwtService;
    private readonly ICacheService _cacheService;
    
    public async Task<RefreshTokenResult> RefreshTokenAsync(string refreshToken)
    {
        try
        {
            // جلب الـ token من قاعدة البيانات
            var storedToken = await _refreshTokenRepository.GetByTokenAsync(refreshToken);
            
            if (storedToken == null)
                return RefreshTokenResult.Failed("Invalid refresh token");
            
            if (storedToken.IsUsed || storedToken.ExpiresAt < DateTime.UtcNow)
                return RefreshTokenResult.Failed("Expired or used refresh token");
            
            // جلب المستخدم
            var user = await _userRepository.GetByIdAsync(storedToken.UserId);
            if (user == null || !user.IsActive)
                return RefreshTokenResult.Failed("User not found or inactive");
            
            // التحقق من Token Rotation
            if (ShouldRotateToken(storedToken))
            {
                await RevokeTokenAsync(storedToken);
                return RefreshTokenResult.Failed("Token rotation required");
            }
            
            // إنشاء Access Token جديد
            var newAccessToken = _jwtService.GenerateToken(user);
            var newRefreshToken = GenerateSecureRefreshToken();
            
            // تخزين الـ Refresh Token الجديد
            await StoreRefreshTokenAsync(user.Id, newRefreshToken);
            
            // تعليم الـ Token القديم
            storedToken.IsUsed = true;
            storedToken.UsedAt = DateTime.UtcNow;
            await _refreshTokenRepository.UpdateAsync(storedToken);
            
            return RefreshTokenResult.Success(newAccessToken, newRefreshToken);
        }
        catch (Exception ex)
        {
            return RefreshTokenResult.Error($"Token refresh failed: {ex.Message}");
        }
    }
    
    private bool ShouldRotateToken(RefreshToken token)
    {
        // Token rotation كل 24 ساعة
        return token.CreatedAt < DateTime.UtcNow.AddDays(-1);
    }
}

public class PasswordResetService
{
    public async Task<PasswordResetResult> RequestPasswordResetAsync(string email)
    {
        // جلب المستخدم
        var user = await _userRepository.GetByEmailAsync(email);
        if (user == null)
        {
            // لا نكشف وجود المستخدم لأسباب أمنية
            return PasswordResetResult.Success();
        }
        
        // إنشاء reset token
        var resetToken = GenerateSecureResetToken();
        var expiresAt = DateTime.UtcNow.AddHours(1);
        
        // تخزين الـ token
        await _cacheService.SetAsync($"reset_{email}", 
            new PasswordResetToken { Token = resetToken, ExpiresAt = expiresAt }, 
            TimeSpan.FromHours(1));
        
        // إرسال الإيميل
        await _emailService.SendPasswordResetEmailAsync(user, resetToken);
        
        return PasswordResetResult.Success();
    }
    
    public async Task<PasswordResetResult> ConfirmPasswordResetAsync(
        string email, string token, string newPassword)
    {
        // التحقق من الـ token
        var storedToken = await _cacheService.GetAsync<PasswordResetToken>($"reset_{email}");
        
        if (storedToken == null || storedToken.ExpiresAt < DateTime.UtcNow)
            return PasswordResetResult.Failed("Invalid or expired reset token");
        
        if (storedToken.Token != token)
            return PasswordResetResult.Failed("Invalid reset token");
        
        // جلب المستخدم
        var user = await _userRepository.GetByEmailAsync(email);
        if (user == null)
            return PasswordResetResult.Failed("User not found");
        
        // تحديث كلمة المرور
        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(newPassword);
        user.PasswordChangedAt = DateTime.UtcNow;
        await _userRepository.UpdateAsync(user);
        
        // مسح الـ token
        await _cacheService.RemoveAsync($"reset_{email}");
        
        // مسح جميع refresh tokens للمستخدم
        await _refreshTokenRepository.RevokeAllUserTokensAsync(user.Id);
        
        // إرسال إشعار التغيير
        await _emailService.SendPasswordChangedEmailAsync(user);
        
        return PasswordResetResult.Success();
    }
}
```

**الخطوات:**
- [ ] بناء RefreshToken storage آمن
- [ ] إضافة Token Rotation mechanism
- [ ] إضافة Token Revocation (Logout)
- [ ] إكمال ResetPassword workflow
- [ ] إضافة Token expiration validation
- [ ] إضافة Refresh token limits per user
- [ ] تحسين JWT security configuration
- [ ] إضافة token monitoring
- [ ] إضافة security events logging

#### 4.3. **إكمال إدارة الإعدادات - العملية (17)**

**المكونات المطلوبة:**
```csharp
public interface IAuditService
{
    Task LogSettingChangeAsync(SettingChange change);
    Task<List<AuditRecord>> GetAuditHistoryAsync(Guid? userId, DateTime? from, DateTime? to);
}

public class AuditService : IAuditService
{
    private readonly IAuditRepository _auditRepository;
    
    public async Task LogSettingChangeAsync(SettingChange change)
    {
        var auditRecord = new AuditRecord
        {
            Id = Guid.NewGuid(),
            UserId = change.UserId,
            Action = "SettingChanged",
            EntityType = "SystemDefault",
            EntityId = change.SettingId.ToString(),
            OldValue = change.OldValue,
            NewValue = change.NewValue,
            Timestamp = DateTime.UtcNow,
            IpAddress = change.IpAddress,
            UserAgent = change.UserAgent,
            Reason = change.Reason
        };
        
        await _auditRepository.AddAsync(auditRecord);
    }
}

public class SecureSettingsService : ISystemDefaultService
{
    private readonly ISystemDefaultRepository _repository;
    private readonly IAuditService _auditService;
    private readonly ICacheService _cacheService;
    private readonly ISettingsValidator _validator;
    
    public async Task<UpdateResult> UpdateSettingAsync(
        UpdateSettingRequest request)
    {
        try
        {
            // التحقق من الصلاحيات
            if (!await _validator.CanUpdateAsync(request.SettingKey, request.UserId))
                return UpdateResult.Failure("Insufficient permissions");
            
            // التحقق من صحة القيمة
            var validationResult = await _validator.ValidateValueAsync(
                request.SettingKey, request.Value);
            
            if (!validationResult.IsValid)
                return UpdateResult.Failure(validationResult.ErrorMessage);
            
            // جلب الإعدادات الحالية
            var currentSetting = await _repository.GetAsync(request.SettingKey);
            var oldValue = currentSetting?.Value;
            
            // تحديث الإعدادات
            var updatedSetting = new SystemDefault
            {
                Key = request.SettingKey,
                Value = request.Value,
                UpdatedAt = DateTime.UtcNow,
                UpdatedBy = request.UserId,
                Version = (currentSetting?.Version ?? 0) + 1
            };
            
            await _repository.UpdateAsync(updatedSetting);
            
            // تسجيل التغيير
            await _auditService.LogSettingChangeAsync(new SettingChange
            {
                SettingId = updatedSetting.Id,
                UserId = request.UserId,
                OldValue = oldValue,
                NewValue = request.Value,
                IpAddress = request.IpAddress,
                UserAgent = request.UserAgent,
                Reason = request.Reason
            });
            
            // مسح الـ cache
            await _cacheService.RemoveAsync($"setting_{request.SettingKey}");
            
            // إرسال إشعار للتغيير الهام
            if (updatedSetting.IsCritical)
            {
                await SendCriticalSettingChangeNotificationAsync(updatedSetting);
            }
            
            return UpdateResult.Success(updatedSetting);
        }
        catch (Exception ex)
        {
            return UpdateResult.Error($"Failed to update setting: {ex.Message}");
        }
    }
    
    public async Task<RollbackResult> RollbackSettingAsync(Guid settingId, Guid userId)
    {
        try
        {
            // جلب سجل التغييرات
            var auditHistory = await _auditService.GetAuditHistoryAsync(
                userId, null, DateTime.UtcNow);
            
            // البحث عن الإعدادات قبل التغيير
            var previousChange = auditHistory
                .Where(a => a.EntityId == settingId.ToString() && a.Action == "SettingChanged")
                .OrderByDescending(a => a.Timestamp)
                .FirstOrDefault();
            
            if (previousChange == null)
                return RollbackResult.Failed("No previous version found");
            
            // استرجاع الإعدادات السابقة
            var rolledBackSetting = new SystemDefault
            {
                Id = settingId,
                Value = previousChange.OldValue,
                UpdatedAt = DateTime.UtcNow,
                UpdatedBy = userId,
                Version = GetLatestVersion(settingId) + 1,
                IsRollback = true
            };
            
            await _repository.UpdateAsync(rolledBackSetting);
            
            // تسجيل الـ rollback
            await _auditService.LogSettingChangeAsync(new SettingChange
            {
                SettingId = settingId,
                UserId = userId,
                OldValue = previousChange.NewValue,
                NewValue = previousChange.OldValue,
                IpAddress = "", // سجل من الداخل
                UserAgent = "System Rollback",
                Reason = "Manual rollback"
            });
            
            // مسح الـ cache
            await _cacheService.RemoveAsync($"setting_{settingId}");
            
            return RollbackResult.Success(rolledBackSetting);
        }
        catch (Exception ex)
        {
            return RollbackResult.Error($"Rollback failed: {ex.Message}");
        }
    }
}
```

**الخطوات:**
- [ ] بناء IAuditService interface
- [ ] إنشاء AuditService implementation
- [ ] إضافة ICacheService لإدارة cache
- [ ] إضافة Settings Validation framework
- [ ] إضافة Settings Approval Workflow
- [ ] إضافة Settings Versioning
- [ ] إضافة Settings Rollback mechanism
- [ ] إضافة settings change notifications
- [ ] إضافة audit trail viewing

---

### 🚀 **المرحلة 5: الجاهزية للإنتاج والتوسع المستقبلي**

**الهدف:** إضافة طبقات الموثوقية والأداء النهائية.

#### 5.1. **تطبيق Caching Strategy**

**المكونات المطلوبة:**
```csharp
public class RedisCacheService : ICacheService
{
    private readonly IDatabase _redis;
    private readonly ILogger<RedisCacheService> _logger;
    private readonly ICacheMetrics _metrics;
    
    public async Task<T> GetAsync<T>(string key)
    {
        try
        {
            var value = await _redis.StringGetAsync(key);
            if (value.HasValue)
            {
                var deserialized = JsonSerializer.Deserialize<T>(value);
                await _metrics.RecordHitAsync(key);
                return deserialized;
            }
            
            await _metrics.RecordMissAsync(key);
            return default(T);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Cache get error for key: {key}");
            await _metrics.RecordErrorAsync(key);
            return default(T);
        }
    }
    
    public async Task SetAsync<T>(string key, T value, TimeSpan? expiry = null)
    {
        try
        {
            var serialized = JsonSerializer.Serialize(value);
            var expiry = expiry ?? GetDefaultExpiry<T>();
            
            await _redis.StringSetAsync(key, serialized, expiry);
            await _metrics.RecordSetAsync(key, serialized.Length);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Cache set error for key: {key}");
            await _metrics.RecordErrorAsync(key);
        }
    }
}

public class CacheConfiguration
{
    public TimeSpan SystemDefaultsExpiry { get; set; } = TimeSpan.FromHours(1);
    public TimeSpan MarketDataExpiry { get; set; } = TimeSpan.FromMinutes(5);
    public TimeSpan UserSessionExpiry { get; set; } = TimeSpan.FromMinutes(30);
    public TimeSpan RiskMetricsExpiry { get; set; } = TimeSpan.FromMinutes(15);
}
```

**الخطوات:**
- [ ] تكامل Redis بكفاءة في Infrastructure Layer
- [ ] إضافة caching للإعدادات (SystemDefaults)
- [ ] إضافة caching لبيانات السوق الساخنة
- [ ] إضافة cache invalidation strategy
- [ ] إضافة cache monitoring و metrics
- [ ] تحسين cache hit ratios
- [ ] إضافة cache warming strategies
- [ ] إضافة distributed cache locking

#### 5.2. **تطبيق Circuit Breakers**

**المكونات المطلوبة:**
```csharp
public class ResilientBinanceAdapter : IBinanceAdapter
{
    private readonly IBinanceAdapter _innerAdapter;
    private readonly IAsyncPolicy _circuitBreaker;
    private readonly IAsyncPolicy _retryPolicy;
    private readonly ILogger<ResilientBinanceAdapter> _logger;
    
    public ResilientBinanceAdapter(IBinanceAdapter innerAdapter)
    {
        _innerAdapter = innerAdapter;
        
        // إعداد Circuit Breaker
        _circuitBreaker = Policy
            .Handle<Exception>()
            .CircuitBreakerAsync(
                exceptionsAllowedBeforeBreaking: 3,
                durationOfBreak: TimeSpan.FromSeconds(30),
                onBreak: ex => _logger.LogWarning($"Circuit broken: {ex.Message}"),
                onReset: () => _logger.LogInformation("Circuit reset"));
        
        // إعداد Retry Policy
        _retryPolicy = Policy
            .Handle<Exception>()
            .WaitAndRetryAsync(3, retryAttempt => 
                TimeSpan.FromSeconds(Math.Pow(2, retryAttempt)),
                onRetry: (exception, retryCount) => 
                    _logger.LogWarning($"Retry {retryCount}: {exception.Message}"));
    }
    
    public async Task<bool> PlaceOrderAsync(Order order)
    {
        return await _circuitBreaker.ExecuteAsync(async () =>
        {
            return await _retryPolicy.ExecuteAsync(async () =>
            {
                return await _innerAdapter.PlaceOrderAsync(order);
            });
        });
    }
    
    public async Task<decimal> GetCurrentPriceAsync(string symbol)
    {
        return await _circuitBreaker.ExecuteAsync(async () =>
        {
            return await _retryPolicy.ExecuteAsync(async () =>
            {
                return await _innerAdapter.GetCurrentPriceAsync(symbol);
            });
        });
    }
}

public class CircuitBreakerMetrics
{
    public string ServiceName { get; set; }
    public CircuitState State { get; set; }
    public int FailureCount { get; set; }
    public DateTime LastFailureTime { get; set; }
    public TimeSpan LastFailureDuration { get; set; }
    public int TotalRequests { get; set; }
    public int SuccessfulRequests { get; set; }
    public double SuccessRate => TotalRequests > 0 ? (double)SuccessfulRequests / TotalRequests : 0;
}
```

**الخطوات:**
- [ ] إضافة Polly لـ External Services
- [ ] إضافة Circuit Breaker لـ BinanceAdapter
- [ ] إضافة Retry Policies مع exponential backoff
- [ ] إضافة Fallback mechanisms
- [ ] إضافة monitoring للـ circuit states
- [ ] إضافة alerts للـ circuit trips
- [ ] إضافة circuit breaker dashboard
- [ ] إضافة automatic recovery mechanisms

#### 5.3. **إكمال تكامل الواجهة الأمامية (React)**

**المكونات المطلوبة:**
```typescript
// تحديث services للتعامل مع الـ endpoints الجديدة
export class TradingApiService {
  private apiService: ApiService;
  
  async cancelOrder(orderId: string, reason: string): Promise<CancelOrderResult> {
    return this.apiService.post(`/api/trading/orders/${orderId}/cancel`, {
      reason
    });
  }
  
  async getAccountBalance(accountId: string): Promise<AccountBalance> {
    return this.apiService.get(`/api/trading/accounts/${accountId}/balance`);
  }
  
  async getRiskMetrics(accountId: string): Promise<RiskMetrics> {
    return this.apiService.get(`/api/risk/metrics/${accountId}`);
  }
}

// تحديث Redux store للبيانات الجديدة
const tradingSlice = createSlice({
  name: 'trading',
  initialState: {
    positions: [],
    orders: [],
    accountBalance: null,
    riskMetrics: null,
    riskValidation: null
  },
  reducers: {
    orderCancelled: (state, action) => {
      const orderIndex = state.orders.findIndex(o => o.id === action.payload.orderId);
      if (orderIndex !== -1) {
        state.orders[orderIndex].status = 'cancelled';
      }
    },
    accountBalanceUpdated: (state, action) => {
      state.accountBalance = action.payload;
    },
    riskMetricsUpdated: (state, action) => {
      state.riskMetrics = action.payload;
    }
  }
});

// WebSocket integration للـ background services
class BackgroundServiceWebSocket {
  private ws: WebSocket;
  
  connect() {
    this.ws = new WebSocket('ws://localhost:7001/background-updates');
    
    this.ws.onmessage = (event) => {
      const data = JSON.parse(event.data);
      
      switch(data.type) {
        case 'marketDataUpdate':
          store.dispatch(marketDataActions.update(data.payload));
          break;
        case 'riskValidation':
          store.dispatch(tradingActions.riskValidation(data.payload));
          break;
        case 'positionUpdate':
          store.dispatch(tradingActions.positionUpdated(data.payload));
          break;
      }
    };
  }
}
```

**الخطوات:**
- [ ] التحقق من توافق جميع الـ endpoints مع React
- [ ] تحديث Frontend APIs للتعامل مع العمليات الجديدة
- [ ] إضافة Real-time updates للـ Background Services
- [ ] تحسين WebSocket integration
- [ ] إضافة Error Boundaries في React
- [ ] تحسين Performance monitoring
- [ ] إضافة loading states و error handling
- [ ] تحديث UI components للبيانات الجديدة

---

## 📊 الجداول الزمنية والموارد

### 🕐 **الجداول الزمنية المقترحة:**

| المرحلة | المدة | الأسبقية | الموارد المطلوبة |
|---------|--------|------------|------------------|
| **المرحلة 1** | 2-3 أيام | 🔥 Critical | Backend Developers, DevOps |
| **المرحلة 2** | 2-3 أيام | 🔥 Critical | Backend Developers, QA |
| **المرحلة 3** | 3-4 أيام | 🚀 High | AI/ML Engineers, Backend |
| **المرحلة 4** | 2-3 أيام | 🚀 High | Security Engineers, Backend |
| **المرحلة 5** | 2-3 أيام | 📈 Medium | Frontend, DevOps, Backend |

### 👥 **الإجمالي: 11-16 يوم** للوصول إلى نظام متكامل وجاهز للربح

---

## 🎯 معايير النجاح والتحقق

### ✅ **معايير نجاح كل مرحلة:**

#### **المرحلة 1 (Background Services):**
- [ ] جميع الخدمات تعمل بدون أخطاء لـ 24 ساعة
- [ ] Health checks تمر بنجاح
- [ ] Metrics جمع البيانات بشكل صحيح
- [ ] No memory leaks أو performance degradation

#### **المرحلة 2 (Trading Context):**
- [ ] CancelOrder يعمل بشكل كامل مع Binance
- [ ] Account balance يأتي من مصدر حقيقي
- [ ] Position management يعمل بشكل صحيح
- [ ] جميع عمليات التداول مسجلة في TradeAudit

#### **المرحلة 3 (Risk & AI):**
- [ ] Risk validation يعمل لجميع الأنواع
- [ ] AI predictions تستخدم نماذج حقيقية
- [ ] Risk metrics تحسب بشكل صحيح
- [ ] Accuracy >85% للـ predictions

#### **المرحلة 4 (Auth & Settings):**
- [ ] Rate limiting يحمي من Brute Force
- [ ] 2FA يعمل بشكل موثوق
- [ ] Settings changes مسجلة بالكامل
- [ ] Token management آمن

#### **المرحلة 5 (Production Readiness):**
- [ ] Cache hit ratio >80%
- [ ] Circuit breakers تعمل بشكل صحيح
- [ ] Frontend متكامل بشكل كامل
- [ ] Performance targets مستوفاة (<100ms API)

---

## 🚨 المخاطر والتخفيف

### ⚠️ **المخاطر الرئيسية:**

1. **External API Dependencies**
   - المخاطرة: Binance API قد يكون غير متاح
   - التخفيف: Circuit Breakers و Fallback mechanisms

2. **Data Consistency**
   - المخاطرة: اختلافات بين البيانات المحلية والـ Broker
   - التخفيف: Reconciliation services و audit trails

3. **Performance Impact**
   - المخاطرة: Background services قد تؤثر على الأداء
   - التخفيف: Proper threading و resource management

4. **Security Vulnerabilities**
   - المخاطرة: 新 features تفتح ثغرات أمنية
   - التخفيف: Security reviews و penetration testing

### 🛡️ **استراتيجيات التخفيف:**

- **Incremental Deployment**: نشر التغييرات بشكل تدريجي
- **Comprehensive Testing**: اختبار جميع السيناريوهات قبل النشر
- **Monitoring**: مراقبة مستمرة للأداء والأخطاء
- **Rollback Plan**: خطة سريعة للعودة للنسخة السابقة
- **Documentation**: توثيق جميع التغييرات والإجراءات

---

## 📝 الخلاصة

### 🎯 **الهدف النهائي:**
تحويل نظام TADAOL من نظام هيكلي سليم إلى نظام متكامل وظيفياً وجاهز للربح، مع الحفاظ على جودة الكود ومبادئ Clean Architecture و DDD.

### 🏆 **النجاحات المتوقعة:**
1. **نظام تداول آلي بالكامل** مع Background Services
2. **إدارة مخاطر متقدمة** مع Real-time validation
3. **ذكاء اصطناعي فعال** مع نماذج ML.NET حقيقية
4. **مصادقة آمنة** مع Multi-factor authentication
5. **أداء إنتاجي** مع Caching و Circuit Breakers
6. **واجهة مستخدم متكاملة** مع Real-time updates

### 🚀 **النظام بعد التنفيذ:**
- **Ready for Live Trading**: جاهز للتداول الفعلي بأمان
- **Scalable Architecture**: قابل للتوسع الأفقي والرأسي
- **Production Grade**: جودة إنتاجية مع monitoring كامل
- **Compliant**: متوافق مع GDPR والمعايير المالية
- **Profitable**: مصمم لتحقيق عائد >15% سنوياً

---

*آخر تحديث: 15 نوفمبر 2025*
*الإصدار: v1.0*
*الحالة: جاهز للتنفيذ*
*الجودة: EXCELLENT*
