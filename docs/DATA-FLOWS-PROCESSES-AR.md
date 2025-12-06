# 🔄 تدفقات البيانات والعمليات - TADAOL v5.0

---

## 📊 مخطط تدفقات البيانات الشاملة

```
┌──────────────────────────────────────────────────────────────────────┐
│                         المستخدم النهائي                            │
│                    (Desktop/Mobile Browser)                          │
└────────────────────────────────┬─────────────────────────────────────┘
                                 │
                    HTTP/WebSocket/REST API
                                 │
                  ┌──────────────▼──────────────┐
                  │   🌐 React Frontend         │
                  │   (TadaolFrontend)          │
                  │ - Dashboard                 │
                  │ - Trading Interface         │
                  │ - Portfolio Management      │
                  │ - Analytics                 │
                  └──────────────┬──────────────┘
                                 │
                    Axios / HTTP Request
                                 │
        ┌────────────────────────▼──────────────────────────┐
        │          🔐 API Gateway & Middleware             │
        │  ┌─────────────────────────────────────────────┐ │
        │  │ CORS, Authentication, Rate Limiting, etc.   │ │
        │  └────────────────┬────────────────────────────┘ │
        └─────────────────────┼──────────────────────────────┘
                              │
                 ┌────────────▼────────────┐
                 │  🌐 ASP.NET Core API   │
                 │  (Tadaol.API)          │
                 │                        │
        ┌────────┼────────────────────┬───┴──────┐
        │        │                    │          │
   ┌────▼──┐┌────▼──┐         ┌──────▼──┐┌─────▼─┐
   │Order  ││Trade  │  ┌─────►│Analytics││Admin  │
   │Ctrl   ││Ctrl   │  │      │Ctrl     ││Ctrl   │
   └────┬──┘└────┬──┘  │      └────┬────┘└───────┘
        │        │    │           │
        │MediatR (CQRS Pipeline)  │
        │        │    │           │
   ┌────▼────────▼────┴───────────▼──────────┐
   │  📦 Tadaol.Application Layer           │
   │                                        │
   │  ┌──────────────────────────────────┐ │
   │  │ Commands (State Changes)         │ │
   │  │ - CreateOrderCommand             │ │
   │  │ - ExecuteTradeCommand            │ │
   │  │ - UpdateAccountCommand           │ │
   │  └──────────────┬───────────────────┘ │
   │                 │                     │
   │  ┌──────────────▼───────────────────┐ │
   │  │ Handlers (Business Logic)        │ │
   │  │ - Validators run first           │ │
   │  │ - Domain logic executed          │ │
   │  │ - Events raised                  │ │
   │  └──────────────┬───────────────────┘ │
   │                 │                     │
   │  ┌──────────────▼───────────────────┐ │
   │  │ Queries (Read-Only)              │ │
   │  │ - GetAccountBalanceQuery         │ │
   │  │ - GetOrdersQuery                 │ │
   │  │ - GetAnalyticsQuery              │ │
   │  └──────────────┬───────────────────┘ │
   │                 │                     │
   │  ┌──────────────▼───────────────────┐ │
   │  │ DTOs (Data Transfer Objects)     │ │
   │  │ - OrderDto                       │ │
   │  │ - TradeDto                       │ │
   │  │ - AccountDto                     │ │
   │  └──────────────────────────────────┘ │
   └────┬──────────────────────────────────┘
        │
        │   Repository Pattern
        │
   ┌────▼──────────────────────────────────┐
   │  💾 Tadaol.Infrastructure Layer       │
   │                                       │
   │  ┌────────────────────────────────┐  │
   │  │ Repositories                   │  │
   │  │ - OrderRepository              │  │
   │  │ - AccountRepository            │  │
   │  │ - TradeRepository              │  │
   │  │ - Caching Layer (Redis)        │  │
   │  └────────────────┬───────────────┘  │
   │                   │                  │
   │  ┌────────────────▼───────────────┐  │
   │  │ DbContext (Entity Framework)   │  │
   │  │ - TadaolDbContext              │  │
   │  │ - LINQ Queries                 │  │
   │  │ - Lazy Loading                 │  │
   │  └────────────────┬───────────────┘  │
   │                   │                  │
   │  ┌────────────────▼───────────────┐  │
   │  │ External Services              │  │
   │  │ - BinanceApiService ──────┐    │  │
   │  │ - TelegramService ────────┤    │  │
   │  │ - EmailService ──────────┬┤    │  │
   │  │ - SignalProcessing       ││    │  │
   │  └──────────────────────────┼┼────┘  │
   │                             │└──┐    │
   └─────────────────────────────┼───┼────┘
                                 │   │
        ┌────────────────────────┘   │
        │                            │
   ┌────▼──────────────┐    ┌───────▼─────────┐
   │  🗄️ SQL Server/   │    │ 🌐 External     │
   │  PostgreSQL       │    │ Services        │
   │                  │    │                 │
   │ ┌────────────┐  │    │ - Binance API   │
   │ │ Users      │  │    │ - Telegram Bot  │
   │ │ Accounts   │  │    │ - Email         │
   │ │ Orders     │  │    │ - News Feed     │
   │ │ Trades     │  │    │ - Price Data    │
   │ │ Positions  │  │    │                 │
   │ │ AiActions  │  │    │ (WebHooks)      │
   │ │ Audits     │  │    │                 │
   │ │ MarketData │  │    └─────────────────┘
   │ │ ...        │  │
   │ └────────────┘  │
   └─────────────────┘
```

---

## 🔀 تدفق تنفيذ الصفقة التلقائية (Automated Trading Flow)

```
┌─────────────────────────────────────────────────────────────────┐
│ 1️⃣ MARKET ANALYSIS (تحليل السوق)                             │
└──────────────────┬──────────────────────────────────────────────┘
                   │
        ┌──────────▼────────────┐
        │ SignalGenerationService│
        │ (Tadaol.AI)           │
        └──────────┬────────────┘
                   │
     ┌─────────────┼──────────────┐
     │             │              │
┌────▼──┐  ┌──────▼──┐  ┌────────▼──┐
│ RSI   │  │ MACD    │  │Bollinger  │
│       │  │         │  │Bands      │
└────┬──┘  └──────┬──┘  └────────┬──┘
     │            │              │
     └──────┬─────┴──────┬───────┘
            │            │
        ┌───▼────────────▼───┐
        │Pattern Recognition │
        │Trend Analysis      │
        │News Impact         │
        └───────┬────────────┘
                │
    ┌───────────▼──────────────┐
    │ Signal Generated: BUY    │
    │ Confidence: 0.85 (85%)   │
    │ Timestamp: 2025-12-04... │
    └────────┬─────────────────┘
             │
┌────────────▼─────────────────────────────────────────┐
│ 2️⃣ CONSENT CHECK (فحص الموافقة)                     │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼────────────┐
    │ User.AiConsent == true? │
    └────────────┬────────────┘
                 │
        ┌────────▼────────┐
        │ YES ──► PROCEED │  NO ──► SKIP
        └────────┬────────┘
                 │
┌────────────────▼──────────────────────────────────────┐
│ 3️⃣ RISK ASSESSMENT (تقييم المخاطر)                  │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼──────────────┐
    │ OrderDomainService        │
    │ .ValidateRisks()          │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────────┐
    │ Check: 1. Max Risk Limit      │
    │       2. Margin Available     │
    │       3. Daily Spend Limit    │
    │       4. Position Size Limit  │
    └────────────┬──────────────────┘
                 │
        ┌────────▼────────┐
        │ ALL PASS? ──YES │──► CONTINUE
        └────────┬────────┘  
                 NO
                 │
          ┌──────▼────────┐
          │ SKIP ORDER    │
          │ LOG REASON    │
          │ ALERT USER    │
          └───────────────┘
                 │
┌────────────────▼──────────────────────────────────────┐
│ 4️⃣ ORDER CREATION (إنشاء الأمر)                      │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼──────────────┐
    │ EvaluateSignalAndPlace    │
    │ OrderCommand              │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Create Order Entity       │
    │ - OrderId: GUID           │
    │ - AccountId: GUID         │
    │ - Type: Buy               │
    │ - Amount: 100 USD         │
    │ - Price: 50 USD           │
    │ - Status: Pending         │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Save to Database          │
    │ using OrderRepository     │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Raise OrderCreatedEvent   │
    └────────────┬──────────────┘
                 │
┌────────────────▼──────────────────────────────────────┐
│ 5️⃣ TRADE EXECUTION (تنفيذ الصفقة)                    │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼──────────────┐
    │ BinanceApiService         │
    │ .ExecuteTradeAsync()      │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Binance API Call          │
    │ POST /api/v3/order        │
    │ symbol=BTCUSD             │
    │ side=BUY                  │
    │ type=LIMIT                │
    │ price=50                  │
    │ quantity=2                │
    └────────────┬──────────────┘
                 │
        ┌────────▼─────────┐
        │ ✅ EXECUTED      │  ❌ FAILED
        └────────┬─────────┘
                 │
    ┌────────────▼──────────────┐
    │ Create Trade Entity       │
    │ - TradeId: GUID           │
    │ - OrderId: GUID           │
    │ - ExecutedPrice: 50       │
    │ - ExecutedQty: 2          │
    │ - Fee: 0.001 BTC          │
    │ - Timestamp: NOW          │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Update Order Status       │
    │ Order.Status = Filled     │
    └────────────┬──────────────┘
                 │
    ┌────────────▼──────────────┐
    │ Create Position           │
    │ - PositionId: GUID        │
    │ - EntryPrice: 50          │
    │ - Quantity: 2             │
    │ - Status: Open            │
    └────────────┬──────────────┘
                 │
┌────────────────▼──────────────────────────────────────┐
│ 6️⃣ NOTIFICATIONS & AUDIT (الإشعارات والتدقيق)       │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼──────────────────┐
    │ TelegramNotificationService   │
    │ Send: ✅ Order Executed       │
    │ Order ID: 12ab-34cd           │
    │ Entry: 50 USD                 │
    │ Qty: 2                        │
    │ Fee: 0.001 BTC                │
    └────────────┬──────────────────┘
                 │
    ┌────────────▼──────────────────┐
    │ TradeAuditService             │
    │ Log Trade:                    │
    │ - Action: BUY                 │
    │ - Status: EXECUTED            │
    │ - Reason: AI Signal           │
    │ - Confidence: 0.85            │
    │ - Timestamp: NOW              │
    └────────────┬──────────────────┘
                 │
    ┌────────────▼──────────────────┐
    │ Update UI in Real-Time        │
    │ WebSocket Update              │
    │ SignalR Hub TradingHub        │
    │ Notify Connected Clients      │
    └────────────┬──────────────────┘
                 │
┌────────────────▼──────────────────────────────────────┐
│ 7️⃣ MONITORING & TRACKING (المراقبة والتتبع)        │
└────────────────┬──────────────────────────────────────┘
                 │
    ┌────────────▼──────────────────┐
    │ Position Monitoring          │
    │ - Current Price Watch        │
    │ - Stop Loss Check            │
    │ - Take Profit Check          │
    │ - P&L Calculation            │
    └────────────┬──────────────────┘
                 │
        ┌────────▼──────────────┐
        │ Price Hit Target?     │
        │ - Take Profit YES ───►│
        │ - Stop Loss    YES ───┤──► Close Position
        │ - Still Open   NO  ───┘
        └───────────────────────┘
```

---

## 📊 تدفق طلب API (Request-Response Flow)

```
┌────────────────────────────────────────────────────────┐
│ USER ACTION (Click "Buy Bitcoin")                      │
└────────────────┬─────────────────────────────────────┬─┘
                 │                                     │
        ┌────────▼────────┐               ┌──────────▼──┐
        │ TradeExecutor   │               │ OrderForm   │
        │ Component.tsx   │               │ Component   │
        └────────┬────────┘               └──────┬──────┘
                 │                              │
        ┌────────▼──────────────────────────────▼──┐
        │ Collect Form Data                        │
        │ symbol: "BTCUSD"                         │
        │ side: "BUY"                              │
        │ amount: 100                              │
        │ price: 50000                             │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ tradingService.createOrder(data)          │
        │ (service/tradingService.ts)               │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ axios.post('/api/v1.0/orders', payload)  │
        │ Headers:                                  │
        │ - Authorization: Bearer {JWT_TOKEN}      │
        │ - Content-Type: application/json         │
        │ - X-Correlation-Id: {UUID}               │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ HTTP POST Request                        │
        │ URL: https://api.tadaol.com:7001/api/... │
        │ Body: JSON payload                       │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ ✅ API Gateway Middleware                 │
        │ ├─ CORS Check ────────► PASS             │
        │ ├─ JWT Validation ────► PASS             │
        │ ├─ Rate Limiting ─────► PASS             │
        │ ├─ Request Logging ──► LOGGED            │
        │ └─ Request Tracing ──► TRACED            │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ OrderController.CreateOrder()             │
        │ [HttpPost("/api/v1.0/orders")]            │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Extract Claims from JWT                   │
        │ - UserId: "user-123"                      │
        │ - TenantId: "tenant-456"                  │
        │ - Roles: ["Trader"]                       │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Create Command Object                     │
        │ var command = new CreateOrderCommand {    │
        │   AccountId = userId,                     │
        │   Type = OrderType.Buy,                   │
        │   Amount = 100,                           │
        │   Price = 50000                           │
        │ };                                        │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ mediator.Send(command)                    │
        │ (MediatR CQRS Pipeline)                   │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ 🔍 PIPELINE BEHAVIORS (تسلسلي)           │
        │                                           │
        │ 1. LoggingBehavior.Handle()              │
        │    └─ Log: "Processing CreateOrder..."   │
        │                                           │
        │ 2. ValidationBehavior.Handle()           │
        │    ├─ Run FluentValidators               │
        │    ├─ Check: Amount > 0 ───► PASS       │
        │    ├─ Check: Price > 0 ────► PASS       │
        │    └─ Check: Account exists ► PASS       │
        │                                           │
        │ 3. TransactionBehavior.Handle()          │
        │    └─ Open DbContext transaction         │
        │                                           │
        │ 4. Handler.Handle()                      │
        │    └─ CreateOrderCommandHandler.Handle() │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Handler Logic                            │
        │                                           │
        │ var account = await                       │
        │   _accountRepository                     │
        │   .GetByIdAsync(command.AccountId);      │
        │                                           │
        │ var order = new Order(                    │
        │   account.Id,                            │
        │   command.Type,                          │
        │   new Money(command.Amount),             │
        │   new Price(command.Price)               │
        │ );                                       │
        │                                           │
        │ await _orderRepository.AddAsync(order);  │
        │ await _unitOfWork.SaveChangesAsync();    │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Domain Events Raised                      │
        │ - OrderCreatedEvent(order.Id)             │
        │ - Subscribers notified                    │
        │   ├─ TradeAuditService.LogOrder()        │
        │   └─ ProcessMarketDataService.OnOrder()  │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Return from Handler                       │
        │ Result: Order.Id = "12ab-34cd"           │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Commit Transaction                        │
        │ await _context.SaveChangesAsync()         │
        │ Changes persisted to database             │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Response Created                          │
        │ Status: 201 Created                       │
        │ Headers:                                  │
        │ - Location: /api/v1.0/orders/12ab-34cd   │
        │ - X-Correlation-Id: {UUID}               │
        │ Body: {                                   │
        │   id: "12ab-34cd",                        │
        │   status: "Pending",                      │
        │   createdAt: "2025-12-04T10:30:00Z"      │
        │ }                                         │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ HTTP 201 Response                        │
        │ ├─ Status Code: 201                      │
        │ ├─ Headers: {...}                        │
        │ └─ Body: JSON response                   │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Client Receives Response                  │
        │ Response.status === 201                   │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Redux Store Updated                       │
        │ dispatch(addOrder(response.data))         │
        │ State: {                                  │
        │   orders: [..., {id: "12ab-34cd", ...}]  │
        │ }                                         │
        └────────┬──────────────────────────────────┘
                 │
        ┌────────▼──────────────────────────────────┐
        │ Component Re-renders                      │
        │ - Order added to list                     │
        │ - UI updated                              │
        │ - User sees success message               │
        └────────────────────────────────────────────┘
```

---

## 🔄 تدفق معالجة الإشارات الخلفية (Background Signal Processing)

```
┌────────────────────────────────────────────────────────────┐
│ Background Job Scheduled Every 5 Minutes                  │
└────────────┬───────────────────────────────────────────┬──┘
             │                                           │
    ┌────────▼────────────┐               ┌──────────────▼──┐
    │ POST /api/admin/    │               │ Scheduled Task  │
    │ trigger-process-... │               │ Cron Job        │
    └────────┬────────────┘               └──────────┬──────┘
             │                                       │
    ┌────────▼───────────────────────────────────────▼──┐
    │ AdminController.TriggerProcessSignals()            │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ ProcessMarketDataService.ProcessSignalsAsync()    │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 1. Get All Users with AI Consent Enabled         │
    │    await GetAccountsWithAiConsentAsync()          │
    │    Returns: List<Account>                         │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 2. For Each Account:                             │
    │    a. Get Recent Market Data                      │
    │    b. Get Current Positions                       │
    │    c. Get Strategy Settings                       │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 3. Generate Signals                              │
    │    SignalGenerationService.GenerateSignal()      │
    │    Returns: Signal (or null)                     │
    │    Signal: {                                     │
    │      Type: BUY/SELL,                             │
    │      Confidence: 0.85,                           │
    │      Symbol: "BTCUSD",                           │
    │      Reason: "RSI < 30"                          │
    │    }                                             │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 4. Validate Signal                               │
    │    ├─ Confidence > threshold?                    │
    │    ├─ Account has margin?                        │
    │    ├─ No existing conflicting position?          │
    │    └─ Risk within limits?                        │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 5. Create AiAction (Record the Decision)         │
    │    AiAction: {                                   │
    │      Id: GUID,                                   │
    │      UserId: "user-123",                         │
    │      Signal: { BUY, Confidence: 0.85 },          │
    │      Status: Approved,                           │
    │      Timestamp: NOW,                             │
    │      Reason: "Signal generated"                  │
    │    }                                             │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 6. Place Order                                   │
    │    mediator.Send(EvaluateSignalAndPlace...)     │
    │    └─ Creates order automatically                │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 7. Execute on Exchange                           │
    │    BinanceApiService.ExecuteTradeAsync()         │
    │    └─ Sends to Binance API                       │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 8. Update Audit Log                              │
    │    TradeAuditService.LogSignalProcessing()       │
    │    Entry: {                                      │
    │      Action: SIGNAL_PROCESSED,                   │
    │      Symbol: "BTCUSD",                           │
    │      Signal: BUY,                                │
    │      OrderId: created_order_id,                  │
    │      Timestamp: NOW                              │
    │    }                                             │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 9. Send Notifications                            │
    │    TelegramNotificationService:                  │
    │    Message:                                      │
    │    "✅ Signal Executed!                          │
    │     Symbol: BTCUSD                               │
    │     Action: BUY                                  │
    │     Amount: 100 USD                              │
    │     Entry: 50000"                                │
    └────────┬──────────────────────────────────────────┘
             │
    ┌────────▼──────────────────────────────────────────┐
    │ 10. Return Summary                               │
    │     {                                            │
    │       processed: 15,                             │
    │       signals_generated: 12,                     │
    │       orders_placed: 8,                          │
    │       skipped: 7,                                │
    │       errors: 0,                                 │
    │       timestamp: NOW                             │
    │     }                                            │
    └────────────────────────────────────────────────────┘
```

---

## 📈 تدفق طلب البيانات التحليلية (Analytics Query Flow)

```
┌──────────────────────────────────────────┐
│ User: Click "Analytics" Tab              │
└──────────────┬───────────────────────────┘
               │
    ┌──────────▼────────────┐
    │ AnalyticsPage.tsx     │
    │ (Component mounts)    │
    └──────────┬────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ useEffect(() => {                         │
    │   const data = await                      │
    │     analyticsService.getMetrics();        │
    │ })                                        │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ axios.get('/api/v1.0/Risk/analytics',     │
    │   {headers: {Authorization: token}})      │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ RiskController.GetAnalyticsAsync()         │
    │ [HttpGet("/analytics")]                    │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Extract UserId from Claims                │
    │ UserId = "user-123"                       │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ mediator.Send(GetAnalyticsQuery)           │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ GetAnalyticsQueryHandler.Handle()          │
    │                                            │
    │ 1. Get Account from Database               │
    │    account = await                         │
    │      _accountRepo.GetByUserIdAsync(userId) │
    │                                            │
    │ 2. Get All Trades for Account              │
    │    trades = await                          │
    │      _tradeRepo.GetByAccountIdAsync(...)   │
    │                                            │
    │ 3. Get All Positions                       │
    │    positions = await                       │
    │      _positionRepo.GetOpenAsync(accountId) │
    │                                            │
    │ 4. Get Market Data (cached)                │
    │    marketData = await                      │
    │      _cache.GetOrSetAsync(...)             │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Calculate Metrics                          │
    │                                            │
    │ _analyticsService.Calculate(trades):       │
    │ ├─ TotalPnL = SUM(profits - losses)        │
    │ ├─ Accuracy = Winning / Total Trades       │
    │ ├─ WinRate = Winning % / Total             │
    │ ├─ SharpeRatio = (Returns - RiskFree) /    │
    │ │                StandardDeviation         │
    │ ├─ MaxDrawdown = Max Decline %             │
    │ ├─ AvgDailyReturn = Daily % Average        │
    │ ├─ TotalTrades = Count of trades           │
    │ └─ MonthlyReturn = Month % Gain            │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Return DTO                                 │
    │ {                                          │
    │   totalPnL: 1250.50,                       │
    │   accuracy: 0.82,                          │
    │   winRate: 65,                             │
    │   sharpeRatio: 1.85,                       │
    │   maxDrawdown: -12.5,                      │
    │   avgDailyReturn: 0.25,                    │
    │   totalTrades: 45,                         │
    │   monthlyReturn: 8.5,                      │
    │   period: "Last 30 Days"                   │
    │ }                                          │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ HTTP 200 Response                          │
    │ Content-Type: application/json             │
    │ Payload: {...metrics...}                   │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Client Receives Data                       │
    │ axios response.data                        │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Update Redux Store                         │
    │ dispatch(setAnalytics(response.data))      │
    └──────────┬────────────────────────────────┘
               │
    ┌──────────▼────────────────────────────────┐
    │ Re-render Components                       │
    │ ├─ PerformanceMetrics.tsx                  │
    │ ├─ RiskAnalysis.tsx                        │
    │ ├─ Charts.tsx                              │
    │ └─ Statistics.tsx                          │
    │                                            │
    │ Display Charts:                            │
    │ ├─ P&L Over Time (Line Chart)              │
    │ ├─ Win Rate (Pie Chart)                    │
    │ ├─ Sharpe Ratio (Gauge Chart)              │
    │ ├─ Max Drawdown (Bar Chart)                │
    │ └─ Daily Returns (Candlestick)             │
    └────────────────────────────────────────────┘
```

---

## 🔐 تدفق المصادقة (Authentication Flow)

```
┌─────────────────────────────────────┐
│ User: Login Page                    │
│ Input: Email + Password             │
└────────────┬───────────────────────┘
             │
    ┌────────▼──────────┐
    │ AuthService.      │
    │ login(email, pwd) │
    └────────┬──────────┘
             │
    ┌────────▼─────────────────────────┐
    │ axios.post('/api/auth/login',     │
    │ {email, password})                │
    └────────┬─────────────────────────┘
             │
    ┌────────▼──────────────────────────┐
    │ AuthController.Login()             │
    │ [HttpPost("login")]                │
    └────────┬──────────────────────────┘
             │
    ┌────────▼──────────────────────────┐
    │ AuthenticationService.            │
    │ LoginAsync(email, password)       │
    └────────┬──────────────────────────┘
             │
    ┌────────▼──────────────────────────┐
    │ 1. Find User by Email             │
    │    user = await              │
    │      userManager.FindByEmailAsync  │
    └────────┬──────────────────────────┘
             │
        ┌────▼─────┐
        │ Found?   │
        └─┬──────┬─┘
          │ NO   │ YES
          │      │
      ❌  │      │  ✅
         │      │
    ┌────▼──┐  │
    │Return │  │
    │Error: │  │
    │"Invalid" │
    └──┬────┘  │
       │       │
       │   ┌───▼──────────────────┐
       │   │2. Check Password     │
       │   │ valid = await        │
       │   │   userManager.       │
       │   │   CheckPasswordAsync │
       │   └───┬──────────────────┘
       │       │
       │   ┌───▼──────┐
       │   │ Valid?   │
       │   └─┬──────┬─┘
       │     │ NO   │ YES
       │     │      │
       │ ❌  │      │ ✅
       │    │      │
       │┌───▼──┐   │
       ││Return│   │
       ││Error │   │
       │└──┬───┘   │
       │   │       │
       └───┼───────┼──────────────────┐
           │       │                  │
           │   ┌───▼──────────────────┐
           │   │3. Generate JWT Token │
           │   │                      │
           │   │ token = new JwtToken │
           │   │ {                    │
           │   │   UserId: user.Id,   │
           │   │   TenantId: user...  │
           │   │   Roles: user.Roles, │
           │   │   Exp: Now + 15min   │
           │   │ }                    │
           │   └───┬──────────────────┘
           │       │
           │   ┌───▼──────────────────┐
           │   │4. Generate Refresh   │
           │   │   Token              │
           │   │                      │
           │   │ refreshToken = Guid. │
           │   │ NewGuid().ToString() │
           │   │                      │
           │   │ _context.UserTokens. │
           │   │ Add(new UserToken {  │
           │   │   UserId: user.Id,   │
           │   │   Token: refreshToken│
           │   │   ExpiresAt: Now..   │
           │   │ })                   │
           │   │                      │
           │   │ await SaveAsync()    │
           │   └───┬──────────────────┘
           │       │
           │   ┌───▼──────────────────┐
           │   │5. Return Response    │
           │   │ {                    │
           │   │   accessToken: "...", │
           │   │   refreshToken: "...",│
           │   │   expiresIn: 900,     │
           │   │   tokenType: "Bearer" │
           │   │ }                     │
           │   └───┬──────────────────┘
           │       │
           └───────┼──────────────────┐
                   │                  │
           ┌───────▼─────────┐    ┌────▼──────────┐
           │ Save to Local   │    │ Update Redux  │
           │ Storage:        │    │ Store:        │
           │ accessToken     │    │ authSlice.    │
           │ refreshToken    │    │ setToken()    │
           │ user details    │    │ setUser()     │
           └───────┬─────────┘    └────┬──────────┘
                   │                   │
                   └───────┬───────────┘
                           │
                   ┌───────▼──────────┐
                   │ Redirect to      │
                   │ Dashboard Page   │
                   │                  │
                   │ Router.navigate( │
                   │  '/dashboard')   │
                   └───────┬──────────┘
                           │
                   ┌───────▼──────────────┐
                   │ Dashboard Component  │
                   │ mounts               │
                   │                      │
                   │ Uses token in        │
                   │ Authorization:       │
                   │ Bearer {token}       │
                   │                      │
                   │ for all API calls    │
                   └───────┬──────────────┘
                           │
                   ┌───────▼──────────────┐
                   │ API Middleware:      │
                   │ Validates JWT in     │
                   │ request header       │
                   │                      │
                   │ If expired:          │
                   │ Request new token    │
                   │ using refresh token  │
                   │                      │
                   │ If invalid:          │
                   │ Redirect to login    │
                   └──────────────────────┘
```

---

## 📝 الملخص

تم توثيق تدفقات البيانات الرئيسية:
✅ تدفق التداول الآلي الكامل
✅ معالجة طلبات API
✅ معالجة الإشارات الخلفية
✅ استعلامات التحليلات
✅ تدفق المصادقة

كل تدفق يوضح:
- 🎯 الخطوات التفصيلية
- 💾 تفاعل قاعدة البيانات
- 🔄 انتقال البيانات بين الطبقات
- ⚠️ نقاط التحقق والتحقق من الأمان
- 📊 المخرجات والاستجابات

