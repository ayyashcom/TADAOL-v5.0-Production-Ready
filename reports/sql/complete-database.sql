-- 🗄️ استكمال قاعدة بيانات TADAOL مع جميع الجداول والبيانات الأساسية
-- مصمم للعمل مع PostgreSQL 16

-- 📊 إنشاء جميع الجداول المطلوبة للنظام

-- جدول الحسابات (Accounts)
CREATE TABLE IF NOT EXISTS Accounts (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    UserId UUID NOT NULL REFERENCES Users(Id) ON DELETE CASCADE,
    TenantId UUID NOT NULL REFERENCES Tenants(Id) ON DELETE CASCADE,
    AccountNumber VARCHAR(100) UNIQUE,
    AccountType VARCHAR(50) DEFAULT 'Live',
    Balance DECIMAL(18,8) DEFAULT 0,
    Currency VARCHAR(10) DEFAULT 'USD',
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- جدول الأوامر (Orders)
CREATE TABLE IF NOT EXISTS Orders (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    OrderType VARCHAR(20) NOT NULL, -- Market, Limit, Stop
    Side VARCHAR(10) NOT NULL, -- Buy, Sell
    Quantity DECIMAL(18,8) NOT NULL,
    Price DECIMAL(18,8),
    StopPrice DECIMAL(18,8),
    OrderStatus VARCHAR(20) DEFAULT 'Pending', -- Pending, Executed, Cancelled, Rejected
    FilledQuantity DECIMAL(18,8) DEFAULT 0,
    AveragePrice DECIMAL(18,8),
    Commission DECIMAL(18,8) DEFAULT 0,
    ExternalOrderId VARCHAR(100),
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ExecutedAt TIMESTAMP WITH TIME ZONE
);

-- جدول المراكز (Positions)
CREATE TABLE IF NOT EXISTS Positions (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    Side VARCHAR(10) NOT NULL, -- Long, Short
    Quantity DECIMAL(18,8) NOT NULL,
    EntryPrice DECIMAL(18,8) NOT NULL,
    CurrentPrice DECIMAL(18,8),
    UnrealizedPnL DECIMAL(18,8) DEFAULT 0,
    RealizedPnL DECIMAL(18,8) DEFAULT 0,
    Commission DECIMAL(18,8) DEFAULT 0,
    Swap DECIMAL(18,8) DEFAULT 0,
    OpenTime TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CloseTime TIMESTAMP WITH TIME ZONE,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- جدول الصفقات (Trades)
CREATE TABLE IF NOT EXISTS Trades (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    OrderId UUID NOT NULL REFERENCES Orders(Id) ON DELETE CASCADE,
    PositionId UUID REFERENCES Positions(Id) ON DELETE SET NULL,
    AccountId UUID NOT NULL REFERENCES Accounts(Id) ON DELETE CASCADE,
    Symbol VARCHAR(20) NOT NULL,
    Side VARCHAR(10) NOT NULL, -- Buy, Sell
    Quantity DECIMAL(18,8) NOT NULL,
    Price DECIMAL(18,8) NOT NULL,
    Commission DECIMAL(18,8) DEFAULT 0,
    CommissionAsset VARCHAR(10),
    TradeTime TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ExternalTradeId VARCHAR(100),
    IsMaker BOOLEAN DEFAULT FALSE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- جدول بيانات السوق (MarketData)
CREATE TABLE IF NOT EXISTS MarketData (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    Symbol VARCHAR(20) NOT NULL,
    Interval VARCHAR(10) NOT NULL, -- 1m, 5m, 15m, 1h, 4h, 1d
    OpenTime TIMESTAMP WITH TIME ZONE NOT NULL,
    OpenPrice DECIMAL(18,8) NOT NULL,
    HighPrice DECIMAL(18,8) NOT NULL,
    LowPrice DECIMAL(18,8) NOT NULL,
    ClosePrice DECIMAL(18,8) NOT NULL,
    Volume DECIMAL(18,8) NOT NULL,
    QuoteVolume DECIMAL(18,8) DEFAULT 0,
    TradesCount INTEGER DEFAULT 0,
    TakerBuyVolume DECIMAL(18,8) DEFAULT 0,
    TakerBuyQuoteVolume DECIMAL(18,8) DEFAULT 0,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- جدول مستويات التداول (TradingLevels)
CREATE TABLE IF NOT EXISTS TradingLevels (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    UserId UUID NOT NULL REFERENCES Users(Id) ON DELETE CASCADE,
    TenantId UUID NOT NULL REFERENCES Tenants(Id) ON DELETE CASCADE,
    LevelName VARCHAR(50) NOT NULL,
    MinBalance DECIMAL(18,8) NOT NULL,
    MaxPositionSize DECIMAL(18,8) NOT NULL,
    MaxDailyTrades INTEGER NOT NULL,
    MaxLeverage INTEGER NOT NULL,
    CommissionRate DECIMAL(5,4) NOT NULL,
    IsActive BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- جدول الإعدادات الافتراضية للنظام (SystemDefaults)
CREATE TABLE IF NOT EXISTS SystemDefaults (
    Id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    Key VARCHAR(100) NOT NULL UNIQUE,
    Value TEXT NOT NULL,
    Description TEXT,
    DataType VARCHAR(20) DEFAULT 'String', -- String, Number, Boolean, JSON
    Category VARCHAR(50),
    IsEditable BOOLEAN DEFAULT TRUE,
    CreatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 📊 إنشاء Indexes لتحسين الأداء
CREATE INDEX IF NOT EXISTS idx_orders_account_id ON Orders(AccountId);
CREATE INDEX IF NOT EXISTS idx_orders_symbol ON Orders(Symbol);
CREATE INDEX IF NOT EXISTS idx_orders_status ON Orders(OrderStatus);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON Orders(CreatedAt);

CREATE INDEX IF NOT EXISTS idx_positions_account_id ON Positions(AccountId);
CREATE INDEX IF NOT EXISTS idx_positions_symbol ON Positions(Symbol);
CREATE INDEX IF NOT EXISTS idx_positions_active ON Positions(IsActive);
CREATE INDEX IF NOT EXISTS idx_positions_symbol_active ON Positions(Symbol, IsActive);

CREATE INDEX IF NOT EXISTS idx_trades_order_id ON Trades(OrderId);
CREATE INDEX IF NOT EXISTS idx_trades_account_id ON Trades(AccountId);
CREATE INDEX IF NOT EXISTS idx_trades_symbol ON Trades(Symbol);
CREATE INDEX IF NOT EXISTS idx_trades_time ON Trades(TradeTime);

CREATE INDEX IF NOT EXISTS idx_market_data_symbol ON MarketData(Symbol);
CREATE INDEX IF NOT EXISTS idx_market_data_interval ON MarketData(Interval);
CREATE INDEX IF NOT EXISTS idx_market_data_time ON MarketData(OpenTime);
CREATE INDEX IF NOT EXISTS idx_market_data_symbol_interval_time ON MarketData(Symbol, Interval, OpenTime);

-- 📊 إدخال البيانات الأساسية

-- إدخال مستوي تداول أساسية
INSERT INTO TradingLevels (Id, UserId, TenantId, LevelName, MinBalance, MaxPositionSize, MaxDailyTrades, MaxLeverage, CommissionRate, IsActive, CreatedAt)
VALUES 
    ('550e8400-e29b-41d4-a716-446655440010'::uuid, '550e8400-e29b-41d4-a716-446655440001'::uuid, '550e8400-e29b-41d4-a716-446655440000'::uuid, 'Beginner', 0, 1000, 10, 10, 0.0010, true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440011'::uuid, '550e8400-e29b-41d4-a716-446655440001'::uuid, '550e8400-e29b-41d4-a716-446655440000'::uuid, 'Advanced', 10000, 10000, 100, 50, 0.0008, true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440012'::uuid, '550e8400-e29b-41d4-a716-446655440002'::uuid, '550e8400-e29b-41d4-a716-446655440000'::uuid, 'Professional', 50000, 50000, 500, 125, 0.0005, true, CURRENT_TIMESTAMP)
ON CONFLICT (Id) DO NOTHING;

-- إدخال حسابات أساسية للمستخدمين
INSERT INTO Accounts (Id, UserId, TenantId, AccountNumber, AccountType, Balance, Currency, IsActive, CreatedAt)
VALUES 
    ('550e8400-e29b-41d4-a716-446655440020'::uuid, '550e8400-e29b-41d4-a716-446655440001'::uuid, '550e8400-e29b-41d4-a716-446655440000'::uuid, 'ACC-ADMIN-001', 'Live', 10000.0, 'USD', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440021'::uuid, '550e8400-e29b-41d4-a716-446655440002'::uuid, '550e8400-e29b-41d4-a716-446655440000'::uuid, 'ACC-TRADER-001', 'Demo', 5000.0, 'USD', true, CURRENT_TIMESTAMP)
ON CONFLICT (Id) DO NOTHING;

-- إدخال الإعدادات الافتراضية للنظام
INSERT INTO SystemDefaults (Id, Key, Value, Description, DataType, Category, IsEditable, CreatedAt)
VALUES 
    ('550e8400-e29b-41d4-a716-446655440030'::uuid, 'MAX_DAILY_TRADES', '100', 'Maximum number of trades per day per user', 'Number', 'Trading', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440031'::uuid, 'MAX_CONCURRENT_TRADES', '5', 'Maximum concurrent trades per user', 'Number', 'Trading', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440032'::uuid, 'DEFAULT_RISK_PERCENTAGE', '2.0', 'Default risk percentage per trade', 'Number', 'Risk', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440033'::uuid, 'DEFAULT_STOP_LOSS', '5.0', 'Default stop loss percentage', 'Number', 'Risk', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440034'::uuid, 'DEFAULT_TAKE_PROFIT', '10.0', 'Default take profit percentage', 'Number', 'Risk', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440035'::uuid, 'TRADING_ENABLED', 'true', 'Enable trading functionality', 'Boolean', 'System', false, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440036'::uuid, 'AI_ENABLED', 'false', 'Enable AI predictions', 'Boolean', 'AI', true, CURRENT_TIMESTAMP),
    ('550e8400-e29b-41d4-a716-446655440037'::uuid, 'BINANCE_TESTNET', 'true', 'Use Binance testnet', 'Boolean', 'External', true, CURRENT_TIMESTAMP)
ON CONFLICT (Key) DO NOTHING;

-- 📊 إنشاء وظائف للتحديث التلقائي
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- إنشاء triggers لتحديث updated_at تلقائياً
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON Users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tenants_updated_at BEFORE UPDATE ON Tenants
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_accounts_updated_at BEFORE UPDATE ON Accounts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON Orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_positions_updated_at BEFORE UPDATE ON Positions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_trading_levels_updated_at BEFORE UPDATE ON TradingLevels
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_system_defaults_updated_at BEFORE UPDATE ON SystemDefaults
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 📊 إنشاء Views للإحصائيات
CREATE OR REPLACE VIEW vw_account_summary AS
SELECT 
    a.Id,
    a.AccountNumber,
    a.AccountType,
    a.Balance,
    a.Currency,
    u.Email as UserEmail,
    u.FirstName,
    u.LastName,
    t.Name as TenantName,
    COALESCE(SUM(CASE WHEN o.OrderStatus = 'Executed' THEN o.Quantity ELSE 0 END), 0) as TotalTradedVolume,
    COALESCE(SUM(o.Commission), 0) as TotalCommission,
    COUNT(CASE WHEN o.OrderStatus = 'Executed' THEN 1 END) as ExecutedTradesCount,
    a.CreatedAt,
    a.UpdatedAt
FROM Accounts a
JOIN Users u ON a.UserId = u.Id
JOIN Tenants t ON a.TenantId = t.Id
LEFT JOIN Orders o ON a.Id = o.AccountId
GROUP BY a.Id, a.AccountNumber, a.AccountType, a.Balance, a.Currency, u.Email, u.FirstName, u.LastName, t.Name, a.CreatedAt, a.UpdatedAt;

CREATE OR REPLACE VIEW vw_position_summary AS
SELECT 
    p.Id,
    p.Symbol,
    p.Side,
    p.Quantity,
    p.EntryPrice,
    p.CurrentPrice,
    p.UnrealizedPnL,
    p.RealizedPnL,
    p.Commission,
    p.Swap,
    p.OpenTime,
    p.CloseTime,
    p.IsActive,
    a.AccountNumber,
    u.Email as UserEmail,
    CASE WHEN p.Side = 'Long' THEN 
        (p.CurrentPrice - p.EntryPrice) * p.Quantity
    ELSE 
        (p.EntryPrice - p.CurrentPrice) * p.Quantity
    END as CalculatedPnL
FROM Positions p
JOIN Accounts a ON p.AccountId = a.Id
JOIN Users u ON a.UserId = u.Id;

-- 📊 Grant permissions
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO postgres;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO postgres;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO postgres;

-- 📊 تحديث الإحصائيات
ANALYZE;

-- 📊 رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE '✅ TADAOL Database Completion Complete';
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE 'Database: tadaol_db';
    RAISE NOTICE 'User: postgres';
    RAISE NOTICE 'Port: 5432';
    RAISE NOTICE 'All Tables: Users, Tenants, Accounts, Orders, Positions, Trades, MarketData, TradingLevels, SystemDefaults';
    RAISE NOTICE 'Views: vw_account_summary, vw_position_summary';
    RAISE NOTICE 'Indexes: Created for performance optimization';
    RAISE NOTICE 'Triggers: Updated_at columns automated';
    RAISE NOTICE 'Sample Data: Users, Accounts, TradingLevels, SystemDefaults inserted';
    RAISE NOTICE '════════════════════════════════════════';
    RAISE NOTICE 'Database ready for production use';
    RAISE NOTICE '════════════════════════════════════════';
END $$;
