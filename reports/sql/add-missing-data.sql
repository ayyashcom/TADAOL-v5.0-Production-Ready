-- إضافة البيانات الأساسية الناقصة لتشغيل برنامج TADAOL v5.0

-- التحقق من البيانات الحالية
\echo '=== إضافة البيانات الأساسية الناقصة ==='

-- إضافة حسابات تداول أساسية للمستخدمين
INSERT INTO Accounts (Id, UserId, AccountType, BrokerName, AccountNumber, ApiKey, ApiSecret, IsActive, Balance, CreatedAt, UpdatedAt)
SELECT 
    gen_random_uuid(),
    u.Id,
    'Demo',
    'Binance',
    'DEMO_' || substring(u.Username from 1 for 8) || '_001',
    'demo_api_key_' || substring(u.Username from 1 for 8),
    'demo_api_secret_' || substring(u.Username from 1 for 8),
    true,
    10000.0,
    NOW(),
    NOW()
FROM Users u
WHERE NOT EXISTS (
    SELECT 1 FROM Accounts a WHERE a.UserId = u.Id
);

-- إضافة مستويات التداول الأساسية
INSERT INTO "TradingLevels" (Id, Name, MinBalance, MaxLeverage, DailyLossLimit, MaxOpenPositions, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'Beginner', 100.0, 5.0, 50.0, 3, true, NOW(), NOW()),
    (gen_random_uuid(), 'Intermediate', 1000.0, 10.0, 100.0, 5, true, NOW(), NOW()),
    (gen_random_uuid(), 'Advanced', 5000.0, 20.0, 200.0, 10, true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إضافة إعدادات النظام الأساسية
INSERT INTO "SystemDefaults" (Id, KeyName, Value, Description, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'DefaultLeverage', '10', 'Default leverage for new accounts', true, NOW(), NOW()),
    (gen_random_uuid(), 'MaxDailyLoss', '5', 'Maximum daily loss percentage', true, NOW(), NOW()),
    (gen_random_uuid(), 'TradingEnabled', 'true', 'Enable trading system', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات الاستراتيجيات الأساسية
INSERT INTO "StrategySettings" (Id, Name, Description, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'DefaultStrategy', 'Default trading strategy for beginners', true, NOW(), NOW()),
    (gen_random_uuid(), 'ConservativeStrategy', 'Low-risk conservative strategy', true, NOW(), NOW()),
    (gen_random_uuid(), 'AggressiveStrategy', 'High-risk aggressive strategy', false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات المؤشرات الفنية
INSERT INTO "IndicatorSettings" (Id, Name, Description, Parameters, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'RSI', 'Relative Strength Index', '{"period": 14, "overbought": 70, "oversold": 30}', true, NOW(), NOW()),
    (gen_random_uuid(), 'MACD', 'Moving Average Convergence Divergence', '{"fast": 12, "slow": 26, "signal": 9}', true, NOW(), NOW()),
    (gen_random_uuid(), 'BollingerBands', 'Bollinger Bands', '{"period": 20, "stdDev": 2}', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات اختيار الأزواج
INSERT INTO "PairSelectionSettings" (Id, Name, Description, MinVolume, MaxSpread, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'MajorPairs', 'Major forex pairs', 1000000.0, 5.0, true, NOW(), NOW()),
    (gen_random_uuid(), 'CryptoPairs', 'Cryptocurrency pairs', 100000.0, 1.0, true, NOW(), NOW()),
    (gen_random_uuid(), 'CommodityPairs', 'Commodity pairs', 500000.0, 10.0, false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات مزود البيانات
INSERT INTO "DataProviderSettings" (Id, Name, Description, ApiEndpoint, ApiKey, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'AlphaVantage', 'Alpha Vantage API for market data', 'https://www.alphavantage.co/query', 'demo_key', true, NOW(), NOW()),
    (gen_random_uuid(), 'BinanceAPI', 'Binance API for crypto data', 'https://api.binance.com/api/v3', 'binance_key', true, NOW(), NOW()),
    (gen_random_uuid(), 'YahooFinance', 'Yahoo Finance API', 'https://query1.finance.yahoo.com/v7/finance', null, false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات كاشف الأخبار
INSERT INTO "NewsDetectorSettings" (Id, Name, Description, Keywords, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'EconomicNews', 'Economic news detector', 'GDP, inflation, unemployment, interest rate', true, NOW(), NOW()),
    (gen_random_uuid(), 'CryptoNews', 'Cryptocurrency news detector', 'bitcoin, ethereum, blockchain, crypto', true, NOW(), NOW()),
    (gen_random_uuid(), 'MarketNews', 'General market news detector', 'market, stocks, trading, investment', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- استراتيجيات التداول
INSERT INTO "Strategies" (Id, Name, Description, RiskLevel, ExpectedReturn, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'ScalpingStrategy', 'High-frequency scalping strategy', 'High', 25.0, true, NOW(), NOW()),
    (gen_random_uuid(), 'SwingTrading', 'Medium-term swing trading', 'Medium', 15.0, true, NOW(), NOW()),
    (gen_random_uuid(), 'PositionTrading', 'Long-term position trading', 'Low', 8.0, true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- استراتيجيات المحافظ
INSERT INTO "PortfolioStrategies" (Id, Name, Description, Allocation, IsActive, CreatedAt, UpdatedAt)
VALUES 
    (gen_random_uuid(), 'ConservativePortfolio', 'Low-risk portfolio strategy', '{"stocks": 40, "bonds": 40, "crypto": 10, "commodities": 10}', true, NOW(), NOW()),
    (gen_random_uuid(), 'BalancedPortfolio', 'Balanced risk portfolio strategy', '{"stocks": 60, "bonds": 25, "crypto": 10, "commodities": 5}', true, NOW(), NOW()),
    (gen_random_uuid(), 'AggressivePortfolio', 'High-risk portfolio strategy', '{"stocks": 70, "bonds": 10, "crypto": 15, "commodities": 5}', false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- عرض البيانات المضافة
\echo '=== التحقق من البيانات المضافة ==='
SELECT 'Users' as table_name, COUNT(*) as record_count FROM Users
UNION ALL
SELECT 'Tenants', COUNT(*) FROM Tenants
UNION ALL
SELECT 'Accounts', COUNT(*) FROM Accounts
UNION ALL
SELECT 'SystemDefaults', COUNT(*) FROM SystemDefaults
UNION ALL
SELECT 'TradingLevels', COUNT(*) FROM TradingLevels
UNION ALL
SELECT 'StrategySettings', COUNT(*) FROM StrategySettings
UNION ALL
SELECT 'IndicatorSettings', COUNT(*) FROM IndicatorSettings
UNION ALL
SELECT 'PairSelectionSettings', COUNT(*) FROM PairSelectionSettings
UNION ALL
SELECT 'DataProviderSettings', COUNT(*) FROM DataProviderSettings
UNION ALL
SELECT 'NewsDetectorSettings', COUNT(*) FROM NewsDetectorSettings
UNION ALL
SELECT 'Strategies', COUNT(*) FROM Strategies
UNION ALL
SELECT 'PortfolioStrategies', COUNT(*) FROM PortfolioStrategies;

\echo '=== تم إضافة جميع البيانات الأساسية بنجاح ==='
SELECT 'Database is now ready for TADAOL v5.0' as status;
