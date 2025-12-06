# 📊 الرسوم البيانية والمخططات (Diagrams & Architecture)

## 1️⃣ Entity Relationship Diagram (ERD)

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    TADAOL Trading Platform - ERD                        │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐                          ┌──────────────────┐
│  TENANT          │                          │  USER            │
├──────────────────┤                          ├──────────────────┤
│ PK: Id           │ 1 ────────────────────N  │ PK: Id           │
│ Identifier       │                          │ TenantId (FK)    │
│ Name             │                          │ Email            │
│ SubscriptionPlan │                          │ PasswordHash     │
│ IsActive         │                          │ FirstName        │
│ CreatedAt        │                          │ LastName         │
│ UpdatedAt        │                          │ TradingLevelId   │
└──────────────────┘                          └──────────────────┘
                                                     │
                                                     │ 1
                                                     │
                                   ┌─────────────────────────────┐
                                   │  ACCOUNT                    │
                                   ├─────────────────────────────┤
                                   │ PK: Id                      │
                                   │ UserId (FK) ────────────────┤
                                   │ TenantId (FK)               │
                                   │ Name                        │
                                   │ AccountType (Live/Demo)     │
                                   │ Balance (decimal)           │
                                   │ Currency                    │
                                   │ AiConsent (bool)            │
                                   │ IsActive                    │
                                   │ DailyLossLimit              │
                                   │ MaxPositionSize             │
                                   │ MaxOpenPositions            │
                                   │ RiskLevel                   │
                                   │ TradingLevelId (FK)         │
                                   │ CreatedAt                   │
                                   │ UpdatedAt                   │
                                   └─────────────────────────────┘
                                            │
                        ┌───────────────────┼───────────────────┐
                        │                   │                   │
                        │ 1:N               │ 1:N               │ 1:N
                        │                   │                   │
        ┌───────────────┴────────┐ ┌───────┴──────────┐ ┌──────┴────────────┐
        │  ORDER                 │ │  POSITION        │ │  AI_ACTION        │
        ├────────────────────────┤ ├──────────────────┤ ├───────────────────┤
        │ PK: Id                 │ │ PK: Id           │ │ PK: Id            │
        │ AccountId (FK)         │ │ AccountId (FK)   │ │ AccountId (FK)    │
        │ UserId (FK)            │ │ Symbol           │ │ UserId (FK)       │
        │ Symbol                 │ │ Quantity         │ │ ActionType        │
        │ OrderType (Limit/Mkt)  │ │ EntryPrice       │ │ Signal (Buy/Sell) │
        │ Side (Buy/Sell)        │ │ CurrentPrice     │ │ Confidence        │
        │ Status (Pending/Filled)│ │ UnrealizedPnL    │ │ Status            │
        │ Price                  │ │ RealizedPnL      │ │ Explanation       │
        │ Quantity               │ │ OpenedAt         │ │ ExecutedAt        │
        │ ExchangeOrderId        │ │ ClosedAt         │ │ CreatedAt         │
        │ CreatedAt              │ │ CreatedAt        │ │ UpdatedAt         │
        │ UpdatedAt              │ │ UpdatedAt        │ └───────────────────┘
        │ ExecutedAt             │ └──────────────────┘
        │ CancelledAt            │
        └───────┬────────────────┘
                │
                │ 1:N
                │
        ┌───────┴──────────────┐
        │  TRADE               │
        ├──────────────────────┤
        │ PK: Id               │
        │ OrderId (FK)         │
        │ Type (Fill/Partial)  │
        │ Quantity             │
        │ Price                │
        │ Fee                  │
        │ ExecutedAt           │
        │ CreatedAt            │
        └──────────────────────┘

┌──────────────────────────────┐  ┌────────────────────────────────┐
│  MARKET_DATA                 │  │  AI_MODEL_PERFORMANCE_LOG      │
├──────────────────────────────┤  ├────────────────────────────────┤
│ PK: Id                       │  │ PK: Id                         │
│ Symbol                       │  │ ModelName                      │
│ Open (decimal)               │  │ AiActionId (FK)                │
│ High (decimal)               │  │ SignalOutcome (BuySignal/Sell) │
│ Low (decimal)                │  │ ActualPnL (decimal)            │
│ Close (decimal)              │  │ PredictedPnL (decimal)         │
│ Volume (decimal)             │  │ Accuracy (percentage)          │
│ Timestamp                    │  │ LoggedAt                       │
│ CreatedAt                    │  └────────────────────────────────┘
└──────────────────────────────┘

┌──────────────────────────────┐  ┌────────────────────────────────┐
│  STRATEGY                    │  │  PORTFOLIO_STRATEGY            │
├──────────────────────────────┤  ├────────────────────────────────┤
│ PK: Id                       │  │ PK: Id                         │
│ UserId (FK)                  │  │ AccountId (FK)                 │
│ Name                         │  │ StrategyId (FK)                │
│ Description                  │  │ Weight (decimal)               │
│ ClassName                    │  │ IsActive (bool)                │
│ IsActive (bool)              │  │ CreatedAt                      │
│ CreatedAt                    │  │ UpdatedAt                      │
│ UpdatedAt                    │  └────────────────────────────────┘
└──────────────────────────────┘
```

---

## 2️⃣ System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                              │
│  ┌──────────────────────────────────┐  ┌──────────────────────────┐   │
│  │  Frontend (React 18 + Redux)     │  │  Web API (ASP.NET Core)  │   │
│  ├──────────────────────────────────┤  ├──────────────────────────┤   │
│  │ • Pages & Components             │  │ • REST Endpoints         │   │
│  │ • Redux Store (State Mgmt)       │  │ • SignalR Hubs           │   │
│  │ • Real-time WebSocket (Socket.IO)│  │ • Authentication         │   │
│  │ • Chart & Visualizations         │  │ • Request Validation     │   │
│  │ • User Interface                 │  │ • Response Formatting    │   │
│  └──────────────────────────────────┘  └──────────────────────────┘   │
│         ↓                                         ↓                    │
│  ┌─────────────────────────────────────────────────────────────────┐  │
│  │ HTTP/HTTPS + WebSocket (Real-time Updates)                    │  │
│  └─────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────┘
                                   ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                      APPLICATION LAYER                                 │
│  ┌──────────────────────────────────┐  ┌──────────────────────────┐   │
│  │  CQRS (Commands & Queries)       │  │  Business Logic         │   │
│  ├──────────────────────────────────┤  ├──────────────────────────┤   │
│  │ • CreateOrderCommand             │  │ • RiskValidationBehavior│   │
│  │ • CancelOrderCommand             │  │ • ValidationBehavior    │   │
│  │ • CreateTradeCommand             │  │ • PerformanceMonitor    │   │
│  │ • GetAccountBalanceQuery         │  │ • Pipeline Behaviors    │   │
│  │ • GetOrdersQuery                 │  │                         │   │
│  │ • GetPositionsQuery              │  │ DTOs & Mappers:         │   │
│  │ • GetAiSignalsQuery              │  │ • OrderDto              │   │
│  │                                  │  │ • TradeDto              │   │
│  │ MediatR Mediator                 │  │ • PositionDto           │   │
│  └──────────────────────────────────┘  └──────────────────────────┘   │
│                         ↓                                               │
│  FluentValidation Validators                                           │
└─────────────────────────────────────────────────────────────────────────┘
                                   ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                       DOMAIN LAYER                                      │
│  ┌──────────────────────────────────┐  ┌──────────────────────────┐   │
│  │  Domain Entities                 │  │  Domain Services        │   │
│  ├──────────────────────────────────┤  ├──────────────────────────┤   │
│  │ • Account                        │  │ • PortfolioManager       │   │
│  │ • Order                          │  │ • PositionDomainService │   │
│  │ • Trade                          │  │ • OrderDomainService    │   │
│  │ • Position                       │  │ • SignalPredictor (ML)   │   │
│  │ • User                           │  │ • FeatureExtractor      │   │
│  │ • AiAction                       │  │                         │   │
│  │                                  │  │ Domain Events:          │   │
│  │ Value Objects:                   │  │ • OrderPlacedEvent      │   │
│  │ • Money                          │  │ • AiSignalGeneratedEvent│   │
│  │ • Price                          │  │ • PositionOpenedEvent   │   │
│  │ • Percentage                     │  │ • RiskAlertEvent        │   │
│  │                                  │  │                         │   │
│  │ Repositories (Interfaces):       │  │ Business Rules:         │   │
│  │ • IAccountRepository             │  │ • Risk Validation       │   │
│  │ • IOrderRepository               │  │ • Position Sizing       │   │
│  │ • ITradeRepository               │  │ • Portfolio Rebalancing │   │
│  │ • IPositionRepository            │  │                         │   │
│  └──────────────────────────────────┘  └──────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                   ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                    INFRASTRUCTURE LAYER                                 │
│  ┌──────────────────────────────────┐  ┌──────────────────────────┐   │
│  │  Data Access                     │  │  External Services       │   │
│  ├──────────────────────────────────┤  ├──────────────────────────┤   │
│  │ • TadaolDbContext (EF Core)     │  │ • BinanceAdapter         │   │
│  │ • Repositories Implementation    │  │ • AuthenticationService  │   │
│  │ • Database Migrations            │  │ • EmailService           │   │
│  │ • Query Optimization             │  │ • NotificationService    │   │
│  │                                  │  │ • CacheService (Redis)   │   │
│  │ Data Provider:                   │  │                         │   │
│  │ • PostgreSQL (Primary)           │  │ Background Services:    │   │
│  │ • SQL Server (Alternative)       │  │ • FetchMarketDataSvc    │   │
│  │                                  │  │ • ProcessMarketDataSvc  │   │
│  │                                  │  │ • SyncOrdersSvc         │   │
│  │                                  │  │ • ReconcileTradesSvc    │   │
│  │                                  │  │ • UpdateModelPerfSvc    │   │
│  └──────────────────────────────────┘  └──────────────────────────┘   │
│                                   ↓                                     │
│  ┌──────────────────────────────────┐  ┌──────────────────────────┐   │
│  │  Logging & Monitoring            │  │  AI/ML Services          │   │
│  ├──────────────────────────────────┤  ├──────────────────────────┤   │
│  │ • Serilog (Structured Logging)   │  │ • ML.NET Models          │   │
│  │ • Sentry (Error Tracking)        │  │ • SignalPredictor        │   │
│  │ • Application Insights (Optional)│  │ • FeatureExtractor       │   │
│  │                                  │  │ • Model Training         │   │
│  │                                  │  │ • Performance Logging    │   │
│  └──────────────────────────────────┘  └──────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                   ↓
┌─────────────────────────────────────────────────────────────────────────┐
│                    EXTERNAL SYSTEMS                                     │
│  ┌──────────────────────────┐  ┌──────────┐  ┌──────────┐             │
│  │  Binance Exchange API    │  │ PostgreSQL  │ Redis Cache │             │
│  │  • Place Orders          │  │ Database │  │ Cache   │             │
│  │  • Get Market Prices     │  │ Storage  │  │ Layer   │             │
│  │  • Stream Candle Data    │  └──────────┘  └──────────┘             │
│  └──────────────────────────┘                                         │
│  ┌──────────────────────────┐  ┌──────────┐  ┌──────────┐             │
│  │  Email Services          │  │Telegram Bot│  │ Sentry   │             │
│  │  • Send Notifications    │  │ Alerts  │  │ Errors  │             │
│  │  • Send Reports          │  └──────────┘  └──────────┘             │
│  └──────────────────────────┘                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## 3️⃣ Data Flow Diagram (Main Operations)

### Trade Execution Flow
```
┌────────────────────┐
│  Trader (Frontend) │
└────────┬───────────┘
         │ Click: Create Order
         ↓
┌────────────────────────────────┐
│  React Order Form Component    │
│  - Validate input              │
│  - Prepare request             │
└────────┬───────────────────────┘
         │ HTTP POST: /api/orders
         ↓
┌────────────────────────────────┐
│  API Controller                │
│  OrdersController.Create()     │
└────────┬───────────────────────┘
         │ MediatR
         ↓
┌────────────────────────────────────────┐
│  CreateOrderCommand                    │
└────────┬───────────────────────────────┘
         │ MediatR Pipeline
         ├─→ ValidationBehavior
         │   (FluentValidation)
         │
         ├─→ RiskValidationBehavior
         │   • Get Account from DB
         │   • Calculate Portfolio Value
         │   • Check Risk Limits
         │   • Approve/Reject
         │
         └─→ PerformanceMonitorBehavior
             (Log metrics)
         ↓
┌────────────────────────────────┐
│  OrderDomainService            │
│  • Create Order Entity         │
│  • Validate Business Rules     │
│  • Publish Event               │
└────────┬───────────────────────┘
         │ Save to DB
         ↓
┌────────────────────────────────┐
│  TadaolDbContext               │
│  EF Core                       │
│  SaveChangesAsync()            │
└────────┬───────────────────────┘
         │ SQL: INSERT INTO orders
         ↓
┌────────────────────────────────┐
│  PostgreSQL Database           │
│  Store Order                   │
└────────┬───────────────────────┘
         │ MediatR Event: OrderPlaced
         ├─→ BinanceAdapter.SubmitOrder()
         │   │ Place on Exchange
         │   └─→ Get Exchange ID
         │
         ├─→ Update Order Status
         │   (Pending → Filled)
         │
         └─→ SignalR Broadcast
             (BroadcastOrderUpdate)
         ↓
┌────────────────────────────────┐
│  Frontend (All Connected)      │
│  • Receive OrderUpdated event  │
│  • Update Redux store          │
│  • Refresh UI                  │
└────────────────────────────────┘
```

### AI Signal Generation Flow
```
┌────────────────────────┐
│ Background Service     │
│ (Every 5 minutes)      │
│ ProcessMarketData      │
└────────┬───────────────┘
         │
         ↓
┌────────────────────────────┐
│ Get Latest Market Data     │
│ From MarketDataRepository  │
└────────┬───────────────────┘
         │
         ↓
┌────────────────────────────┐
│ FeatureExtractor           │
│ • Calculate RSI            │
│ • Calculate MACD           │
│ • Calculate Bollinger      │
│ • Calculate Momentum       │
│ • Calculate Volatility     │
└────────┬───────────────────┘
         │
         ↓
┌────────────────────────────┐
│ SignalPredictor (ML.NET)   │
│ • Load ML Model            │
│ • Make Prediction          │
│ • Generate Explanation     │
│ • Cache Result (5 min)     │
└────────┬───────────────────┘
         │
         ↓
┌────────────────────────────┐
│ AiSignalGeneratedEvent     │
└────────┬───────────────────┘
         │
         ├─→ Create AiAction Record
         │   (In Database)
         │
         ├─→ Check AI Consent
         │   ├─ If YES: Auto-trade
         │   └─ If NO: Just notify
         │
         ├─→ Send Notification
         │   (Email, Telegram)
         │
         └─→ SignalR Broadcast
             (All Clients)
         ↓
┌────────────────────────────┐
│ Frontend (All Connected)   │
│ • Show Signal Alert        │
│ • Update Dashboard         │
│ • Play Sound/Notification  │
└────────────────────────────┘
```

---

## 4️⃣ Database Schema - Key Tables

```sql
-- Users & Accounts
┌─────────────────────────────────────────┐
│ users                                   │
├─────────────────────────────────────────┤
│ id (UUID) PK                            │
│ tenant_id (UUID) FK → tenants           │
│ email VARCHAR(255) UNIQUE               │
│ password_hash VARCHAR(500)              │
│ first_name VARCHAR(100)                 │
│ last_name VARCHAR(100)                  │
│ phone_number VARCHAR(50)                │
│ email_verified BOOLEAN DEFAULT false    │
│ two_factor_enabled BOOLEAN DEFAULT false│
│ is_active BOOLEAN DEFAULT true          │
│ created_at TIMESTAMP DEFAULT NOW()      │
│ updated_at TIMESTAMP DEFAULT NOW()      │
│ Indexes:                                │
│   - email (UNIQUE)                      │
│   - tenant_id                           │
│   - is_active                           │
└─────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│ accounts                                 │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ user_id (UUID) FK → users                │
│ tenant_id (UUID) FK → tenants            │
│ name VARCHAR(255)                       │
│ account_type VARCHAR(50)                 │ [Live, Demo, Paper]
│ balance NUMERIC(18,8)                    │
│ currency VARCHAR(10) DEFAULT 'USD'       │
│ ai_consent BOOLEAN DEFAULT false         │
│ is_active BOOLEAN DEFAULT true           │
│ daily_loss_limit NUMERIC(18,8)           │
│ max_position_size NUMERIC(18,8)          │
│ max_open_positions INTEGER               │
│ risk_level VARCHAR(50)                   │ [Conservative, Moderate, Aggressive]
│ trading_level_id (UUID) FK → trading_levels│
│ created_at TIMESTAMP DEFAULT NOW()       │
│ updated_at TIMESTAMP DEFAULT NOW()       │
│ Indexes:                                 │
│   - (user_id, is_active)                 │
│   - (tenant_id, is_active)               │
│   - account_type                         │
└──────────────────────────────────────────┘

-- Orders & Trades
┌──────────────────────────────────────────┐
│ orders                                   │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ account_id (UUID) FK → accounts          │
│ user_id (UUID) FK → users                │
│ symbol VARCHAR(20)                       │
│ order_type VARCHAR(50)                   │ [Limit, Market, Stop]
│ side VARCHAR(20)                         │ [Buy, Sell]
│ status VARCHAR(50)                       │ [Pending, Filled, Cancelled, Rejected]
│ price NUMERIC(18,8)                      │
│ quantity NUMERIC(18,8)                   │
│ exchange_order_id VARCHAR(255)           │
│ created_at TIMESTAMP DEFAULT NOW()       │
│ updated_at TIMESTAMP DEFAULT NOW()       │
│ executed_at TIMESTAMP NULL               │
│ Indexes:                                 │
│   - (account_id, status, created_at)     │
│   - (account_id, created_at)             │
│   - exchange_order_id                    │
└──────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│ positions                                │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ account_id (UUID) FK → accounts          │
│ symbol VARCHAR(20)                       │
│ quantity NUMERIC(18,8)                   │
│ entry_price NUMERIC(18,8)                │
│ current_price NUMERIC(18,8)              │
│ unrealized_pnl NUMERIC(18,8)             │
│ realized_pnl NUMERIC(18,8)               │
│ opened_at TIMESTAMP                      │
│ closed_at TIMESTAMP NULL                 │
│ is_open BOOLEAN DEFAULT true             │
│ Indexes:                                 │
│   - (account_id, is_open)                │
│   - (account_id, symbol)                 │
└──────────────────────────────────────────┘

-- Market Data
┌──────────────────────────────────────────┐
│ market_data                              │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ symbol VARCHAR(20)                       │
│ timeframe VARCHAR(20)                    │ [1m, 5m, 15m, 1h, 1d]
│ open NUMERIC(18,8)                       │
│ high NUMERIC(18,8)                       │
│ low NUMERIC(18,8)                        │
│ close NUMERIC(18,8)                      │
│ volume NUMERIC(18,8)                     │
│ timestamp TIMESTAMP                      │
│ created_at TIMESTAMP DEFAULT NOW()       │
│ Indexes:                                 │
│   - (symbol, timeframe, timestamp) DESC  │
│   - symbol                               │
│   - created_at                           │
└──────────────────────────────────────────┘

-- AI & Model Performance
┌──────────────────────────────────────────┐
│ ai_actions                               │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ account_id (UUID) FK → accounts          │
│ user_id (UUID) FK → users                │
│ symbol VARCHAR(20)                       │
│ action_type VARCHAR(50)                  │ [TradeSignal, Alert, etc]
│ signal VARCHAR(50)                       │ [Buy, Sell, Hold]
│ confidence NUMERIC(3,2)                  │ [0.00-1.00]
│ status VARCHAR(50)                       │ [Pending, Executed, Rejected]
│ executed_at TIMESTAMP NULL               │
│ explanation TEXT                         │
│ Indexes:                                 │
│   - (account_id, status, created_at)     │
│   - symbol                               │
└──────────────────────────────────────────┘

┌──────────────────────────────────────────┐
│ ai_model_performance_logs                │
├──────────────────────────────────────────┤
│ id (UUID) PK                             │
│ model_name VARCHAR(100)                  │
│ ai_action_id (UUID) FK → ai_actions      │
│ signal_outcome VARCHAR(50)               │
│ actual_pnl NUMERIC(18,8)                 │
│ predicted_pnl NUMERIC(18,8)              │
│ accuracy NUMERIC(3,2)                    │
│ logged_at TIMESTAMP DEFAULT NOW()        │
│ Indexes:                                 │
│   - (model_name, logged_at)              │
│   - model_name                           │
└──────────────────────────────────────────┘
```

---

## 5️⃣ Deployment Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                     PRODUCTION ENVIRONMENT                       │
└──────────────────────────────────────────────────────────────────┘

Internet (Users)
    ↓
    ├─→ CloudFront CDN (Static Content)
    │   ├─→ S3 (Frontend HTML/CSS/JS)
    │   └─→ Image & Asset Cache
    │
    └─→ Application Load Balancer
        │
        ├─→ HTTPS Certificate (AWS Certificate Manager)
        ├─→ WAF (Web Application Firewall)
        └─→ DDoS Protection
        
        ↓
    
┌─────────────────────────────────────┐
│  Kubernetes Cluster (EKS / GKE)     │
├─────────────────────────────────────┤
│                                     │
│  ┌──────────────────────────────┐  │
│  │  API Pods (Replicas: 3+)     │  │
│  │  ├─ Container: Tadaol.API    │  │
│  │  ├─ CPU: 500m - 1000m        │  │
│  │  ├─ Memory: 512Mi - 1024Mi   │  │
│  │  ├─ Health Checks            │  │
│  │  └─ Auto-scaling (3-10)      │  │
│  └──────────────────────────────┘  │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Services & ConfigMaps       │  │
│  │  ├─ Secrets (JWT, API Keys)  │  │
│  │  ├─ ConfigMaps (Env Vars)    │  │
│  │  └─ PersistentVolumes        │  │
│  └──────────────────────────────┘  │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Ingress Controller (nginx)  │  │
│  │  ├─ Route: /api/*            │  │
│  │  ├─ Route: /ws/*             │  │
│  │  ├─ TLS Termination          │  │
│  │  └─ Rate Limiting            │  │
│  └──────────────────────────────┘  │
│                                     │
└─────────────────────────────────────┘
        ↓
    
┌───────────────────────────────────────────────────────────┐
│              Data & Cache Layer                          │
├───────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────────────┐  ┌──────────────────────┐      │
│  │  PostgreSQL RDS      │  │  Redis Cluster       │      │
│  │  (Multi-AZ)          │  │  (Multi-node)        │      │
│  │  ├─ Primary DB       │  │  ├─ Cache Layer      │      │
│  │  ├─ Read Replicas    │  │  ├─ Session Store    │      │
│  │  ├─ Backups (daily)  │  │  ├─ Event Bus        │      │
│  │  ├─ Monitoring       │  │  └─ Real-time Data   │      │
│  │  └─ 500GB+ storage   │  │  └─ 50GB+ RAM        │      │
│  └──────────────────────┘  └──────────────────────┘      │
│                                                           │
└───────────────────────────────────────────────────────────┘
        ↓
    
┌───────────────────────────────────────────────────────────┐
│         Monitoring & Observability                       │
├───────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │  Prometheus  │  │  Grafana     │  │  ELK Stack   │   │
│  │  ├─ Metrics  │  │  ├─ Dashbrd  │  │  ├─ Logs     │   │
│  │  ├─ Scraping │  │  ├─ Alerts   │  │  ├─ Analysis │   │
│  │  └─ 15s int  │  │  └─ Reports  │  │  └─ Trace    │   │
│  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                                           │
│  ┌──────────────┐  ┌──────────────────────────────┐     │
│  │  Sentry      │  │  CloudWatch / Stackdriver    │     │
│  │  ├─ Errors   │  │  ├─ API Metrics              │     │
│  │  ├─ Perf     │  │  ├─ DB Performance           │     │
│  │  └─ Releases │  │  └─ Cost Tracking            │     │
│  └──────────────┘  └──────────────────────────────┘     │
│                                                           │
└───────────────────────────────────────────────────────────┘

External Services:
    ├─ Binance API (Order Execution)
    ├─ SMTP Server (Email Notifications)
    ├─ Telegram Bot API (Bot Alerts)
    └─ DNS (Route53 / Google Cloud DNS)
```

---

## 6️⃣ CI/CD Pipeline

```
Git Repository (GitHub)
    │
    ├─ Commit to main branch
    │
    ↓
GitHub Actions (CI)
    ├─ Trigger: push to main, pull requests
    │
    ├─ Step 1: Checkout Code
    │   └─ Clone repository
    │
    ├─ Step 2: Setup .NET
    │   └─ Install .NET 9.0 SDK
    │
    ├─ Step 3: Restore Dependencies
    │   └─ dotnet restore
    │
    ├─ Step 4: Build
    │   └─ dotnet build --configuration Release
    │
    ├─ Step 5: Unit Tests
    │   └─ dotnet test --configuration Release
    │
    ├─ Step 6: Code Quality
    │   ├─ SonarCloud scan
    │   ├─ CodeQL security scan
    │   └─ Dependency check
    │
    ├─ Step 7: Build Docker Image
    │   ├─ Build image
    │   ├─ Tag with commit SHA
    │   └─ Push to registry
    │
    └─ Step 8: Deploy to Development
        ├─ Update ECS/K8s
        ├─ Run smoke tests
        └─ Notify team
    
    If Pull Request (stop here)
    If Merged to main (continue)
        ↓
        
    Auto-deploy to Development
        ↓ (if tests pass)
    
    Manual Approval for Staging
        ↓ (on approval)
    
    Deploy to Staging
        ├─ Run integration tests
        ├─ Run E2E tests
        ├─ Run performance tests
        └─ Notify team
        ↓ (if tests pass)
    
    Manual Approval for Production
        ↓ (on approval)
    
    Deploy to Production
        ├─ Canary Deployment (10% traffic)
        │   └─ Monitor metrics for 10 minutes
        ├─ Blue/Green Deployment
        │   ├─ Deploy to Green
        │   ├─ Health checks
        │   └─ Switch traffic from Blue to Green
        ├─ Full Rollout (100% traffic)
        ├─ Smoke tests
        └─ Notify stakeholders
        ↓
    
    Post-Deployment
        ├─ Health checks
        ├─ Performance monitoring
        ├─ Error rate tracking
        └─ Rollback plan ready
```

---

**Document Version**: 1.0  
**Last Updated**: November 21, 2025  
**Status**: Ready for Reference  
