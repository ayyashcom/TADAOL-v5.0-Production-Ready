-- إضافة البيانات الأساسية لتشغيل برنامج TADAOL v5.0
-- يعتمد على الهيكل الفعلي للجداول في قاعدة البيانات

-- إضافة حسابات تداول أساسية للمستخدمين الموجودين
INSERT INTO accounts (userid, tenantid, accountnumber, accounttype, balance, currency, isactive)
SELECT 
    u.id,
    t.id,
    'DEMO_' || substring(u.username from 1 for 8) || '_001',
    'Demo',
    10000.0,
    'USD',
    true
FROM users u
CROSS JOIN tenants t
WHERE t.name = 'DefaultTenant'
AND NOT EXISTS (
    SELECT 1 FROM accounts a WHERE a.userid = u.id
);

-- إضافة بيانات السوق الأساسية (Market Data)
INSERT INTO "MarketData" (symbol, price, volume, timestamp, source)
VALUES 
    ('BTC/USDT', 45000.50, 1234.56, NOW(), 'Binance'),
    ('ETH/USDT', 3200.75, 5678.90, NOW(), 'Binance'),
    ('EUR/USD', 1.1850, 100000.00, NOW(), 'Forex'),
    ('GBP/USD', 1.3825, 75000.00, NOW(), 'Forex'),
    ('XAU/USD', 1850.25, 500.00, NOW(), 'Forex')
ON CONFLICT DO NOTHING;

-- إعدادات النظام الأساسية (SystemDefaults)
INSERT INTO "SystemDefaults" (keyname, value, description, isactive, createdat, updatedat)
VALUES 
    ('DefaultLeverage', '10', 'Default leverage for new accounts', true, NOW(), NOW()),
    ('MaxDailyLoss', '5', 'Maximum daily loss percentage', true, NOW(), NOW()),
    ('TradingEnabled', 'true', 'Enable trading system', true, NOW(), NOW()),
    ('MinDeposit', '100', 'Minimum deposit amount', true, NOW(), NOW()),
    ('MaxPositions', '10', 'Maximum open positions per account', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- مستويات التداول الأساسية (TradingLevels)
INSERT INTO "TradingLevels" (name, minbalance, maxleverage, dailylosslimit, maxopenpositions, isactive, createdat, updatedat)
VALUES 
    ('Beginner', 100.0, 5.0, 50.0, 3, true, NOW(), NOW()),
    ('Intermediate', 1000.0, 10.0, 100.0, 5, true, NOW(), NOW()),
    ('Advanced', 5000.0, 20.0, 200.0, 10, true, NOW(), NOW()),
    ('Professional', 25000.0, 50.0, 500.0, 20, true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات الاستراتيجيات الأساسية (StrategySettings)
INSERT INTO "StrategySettings" (name, description, parameters, isactive, createdat, updatedat)
VALUES 
    ('DefaultStrategy', 'Default trading strategy for beginners', '{"risk": 0.02, "profit": 0.06, "stop": 0.01}', true, NOW(), NOW()),
    ('ConservativeStrategy', 'Low-risk conservative strategy', '{"risk": 0.01, "profit": 0.03, "stop": 0.005}', true, NOW(), NOW()),
    ('AggressiveStrategy', 'High-risk aggressive strategy', '{"risk": 0.05, "profit": 0.15, "stop": 0.02}', true, NOW(), NOW()),
    ('ScalpingStrategy', 'High-frequency scalping strategy', '{"risk": 0.005, "profit": 0.01, "stop": 0.002}', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات المؤشرات الفنية (IndicatorSettings)
INSERT INTO "IndicatorSettings" (name, description, parameters, isactive, createdat, updatedat)
VALUES 
    ('RSI', 'Relative Strength Index', '{"period": 14, "overbought": 70, "oversold": 30}', true, NOW(), NOW()),
    ('MACD', 'Moving Average Convergence Divergence', '{"fast": 12, "slow": 26, "signal": 9}', true, NOW(), NOW()),
    ('BollingerBands', 'Bollinger Bands', '{"period": 20, "stdDev": 2}', true, NOW(), NOW()),
    ('SMA', 'Simple Moving Average', '{"period": 50}', true, NOW(), NOW()),
    ('EMA', 'Exponential Moving Average', '{"period": 20}', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات اختيار الأزواج (PairSelectionSettings)
INSERT INTO "PairSelectionSettings" (name, description, minvolume, maxspread, isactive, createdat, updatedat)
VALUES 
    ('MajorPairs', 'Major forex pairs', 1000000.0, 5.0, true, NOW(), NOW()),
    ('CryptoPairs', 'Cryptocurrency pairs', 100000.0, 1.0, true, NOW(), NOW()),
    ('CommodityPairs', 'Commodity pairs', 500000.0, 10.0, true, NOW(), NOW()),
    ('IndexPairs', 'Index pairs', 2000000.0, 15.0, false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات مزود البيانات (DataProviderSettings)
INSERT INTO "DataProviderSettings" (name, description, apiendpoint, apikey, isactive, createdat, updatedat)
VALUES 
    ('AlphaVantage', 'Alpha Vantage API for market data', 'https://www.alphavantage.co/query', 'demo_key', true, NOW(), NOW()),
    ('BinanceAPI', 'Binance API for crypto data', 'https://api.binance.com/api/v3', 'binance_demo_key', true, NOW(), NOW()),
    ('YahooFinance', 'Yahoo Finance API', 'https://query1.finance.yahoo.com/v7/finance', null, false, NOW(), NOW()),
    ('ReutersAPI', 'Reuters API for real-time data', 'https://api.reuters.com/v1', null, false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- إعدادات كاشف الأخبار (NewsDetectorSettings)
INSERT INTO "NewsDetectorSettings" (name, description, keywords, isactive, createdat, updatedat)
VALUES 
    ('EconomicNews', 'Economic news detector', 'GDP, inflation, unemployment, interest rate, Fed, ECB', true, NOW(), NOW()),
    ('CryptoNews', 'Cryptocurrency news detector', 'bitcoin, ethereum, blockchain, crypto, BTC, ETH', true, NOW(), NOW()),
    ('MarketNews', 'General market news detector', 'market, stocks, trading, investment, NYSE, NASDAQ', true, NOW(), NOW()),
    ('PoliticalNews', 'Political events detector', 'election, government, policy, trump, biden', true, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- استراتيجيات التداول (Strategies)
INSERT INTO "Strategies" (name, description, risklevel, expectedreturn, isactive, createdat, updatedat)
VALUES 
    ('ScalpingStrategy', 'High-frequency scalping strategy', 'High', 25.0, true, NOW(), NOW()),
    ('SwingTrading', 'Medium-term swing trading', 'Medium', 15.0, true, NOW(), NOW()),
    ('PositionTrading', 'Long-term position trading', 'Low', 8.0, true, NOW(), NOW()),
    ('DayTrading', 'Intraday trading strategy', 'Medium', 12.0, true, NOW(), NOW()),
    ('AlgorithmicTrading', 'Algorithm-based trading', 'High', 20.0, false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- استراتيجيات المحافظ (PortfolioStrategies)
INSERT INTO "PortfolioStrategies" (name, description, allocation, isactive, createdat, updatedat)
VALUES 
    ('ConservativePortfolio', 'Low-risk portfolio strategy', '{"stocks": 40, "bonds": 40, "crypto": 10, "commodities": 10}', true, NOW(), NOW()),
    ('BalancedPortfolio', 'Balanced risk portfolio strategy', '{"stocks": 60, "bonds": 25, "crypto": 10, "commodities": 5}', true, NOW(), NOW()),
    ('AggressivePortfolio', 'High-risk portfolio strategy', '{"stocks": 70, "bonds": 10, "crypto": 15, "commodities": 5}', true, NOW(), NOW()),
    ('GrowthPortfolio', 'Growth-focused portfolio strategy', '{"stocks": 80, "bonds": 5, "crypto": 10, "commodities": 5}', false, NOW(), NOW())
ON CONFLICT DO NOTHING;

-- عرض ملخص البيانات المضافة
SELECT 'Data Summary' as info;
SELECT 'Users' as table_name, COUNT(*) as record_count FROM users
UNION ALL
SELECT 'Tenants', COUNT(*) FROM tenants
UNION ALL
SELECT 'Accounts', COUNT(*) FROM accounts
UNION ALL
SELECT 'MarketData', COUNT(*) FROM "MarketData"
UNION ALL
SELECT 'SystemDefaults', COUNT(*) FROM "SystemDefaults"
UNION ALL
SELECT 'TradingLevels', COUNT(*) FROM "TradingLevels"
UNION ALL
SELECT 'StrategySettings', COUNT(*) FROM "StrategySettings"
UNION ALL
SELECT 'IndicatorSettings', COUNT(*) FROM "IndicatorSettings"
UNION ALL
SELECT 'PairSelectionSettings', COUNT(*) FROM "PairSelectionSettings"
UNION ALL
SELECT 'DataProviderSettings', COUNT(*) FROM "DataProviderSettings"
UNION ALL
SELECT 'NewsDetectorSettings', COUNT(*) FROM "NewsDetectorSettings"
UNION ALL
SELECT 'Strategies', COUNT(*) FROM "Strategies"
UNION ALL
SELECT 'PortfolioStrategies', COUNT(*) FROM "PortfolioStrategies";

SELECT 'TADAOL v5.0 Database is now fully populated and ready for operation!' as status;
