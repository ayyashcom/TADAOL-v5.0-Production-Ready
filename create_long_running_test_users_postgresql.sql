-- إنشاء 10 مستخدمين تجريبيين لمرحلة التشغيل التجريبي الطويل
-- 5 Demo + 3 Testnet + 2 Live
-- PostgreSQL version

-- التأكد من وجود الجداول
CREATE TABLE IF NOT EXISTS "Users" (
    "Id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "Username" VARCHAR(50) UNIQUE NOT NULL,
    "Email" VARCHAR(100) UNIQUE NOT NULL,
    "PasswordHash" VARCHAR(255) NOT NULL,
    "FirstName" VARCHAR(50),
    "LastName" VARCHAR(50),
    "IsActive" BOOLEAN DEFAULT true,
    "CreatedAt" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    "UpdatedAt" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS "AccountSettings" (
    "Id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "UserId" UUID REFERENCES "Users"("Id"),
    "TradingMode" VARCHAR(20) NOT NULL, -- Demo, Testnet, Live
    "RiskPercentage" DECIMAL(5,2) NOT NULL,
    "StrategyId" UUID NOT NULL,
    "TelegramChatId" BIGINT NOT NULL,
    "MaxDailyTrades" INTEGER DEFAULT 10,
    "MaxPositions" INTEGER DEFAULT 5,
    "StopLossPercentage" DECIMAL(5,2) DEFAULT 2.0,
    "TakeProfitPercentage" DECIMAL(5,2) DEFAULT 4.0,
    "IsTelegramEnabled" BOOLEAN DEFAULT true,
    "CreatedAt" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    "UpdatedAt" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS "TradingStrategies" (
    "Id" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    "Name" VARCHAR(100) NOT NULL,
    "Description" VARCHAR(500),
    "Timeframe" VARCHAR(10) NOT NULL,
    "IsActive" BOOLEAN DEFAULT true,
    "CreatedAt" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- إدخال الاستراتيجيات الأساسية
INSERT INTO "TradingStrategies" ("Id", "Name", "Description", "Timeframe") VALUES
('11111111-1111-1111-1111-111111111111', 'Scalping 1m', 'استراتيجية سكالبينغ سريعة على دقيقة واحدة', '1m'),
('22222222-2222-2222-2222-222222222222', 'Swing 4h', 'استراتيجية سوينغ تريدنج على 4 ساعات', '4h'),
('33333333-3333-3333-3333-333333333333', 'Scalping 5m', 'استراتيجية سكالبينغ متوسطة على 5 دقائق', '5m'),
('44444444-4444-4444-4444-444444444444', 'Day Trading', 'استراتيجية تداول يومي', '1h'),
('55555555-5555-5555-5555-555555555555', 'Position Trading', 'استراتيجية تداول طويلة الأجل', '1d')
ON CONFLICT ("Id") DO NOTHING;

-- حذف المستخدمين التجريبيين القدامى إن وجدوا
DELETE FROM "AccountSettings" WHERE "UserId" IN (
    SELECT "Id" FROM "Users" WHERE "Username" LIKE 'trader.%'
);
DELETE FROM "Users" WHERE "Username" LIKE 'trader.%';

-- إدخال المستخدمين الجدد
INSERT INTO "Users" ("Id", "Username", "Email", "PasswordHash", "FirstName", "LastName") VALUES
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa1', 'trader.demo1', 'demo1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'محمد', 'أحمد'),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb1', 'trader.demo2', 'demo2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'أحمد', 'محمد'),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', 'trader.demo3', 'demo3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'علي', 'حسن'),
('dddddddd-dddd-dddd-dddd-dddddddddd1', 'trader.demo4', 'demo4@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'حسن', 'علي'),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', 'trader.demo5', 'demo5@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'خالد', 'سعد'),
('ffffffff-ffff-ffff-ffff-fffffffffff1', 'trader.test1', 'test1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'سعد', 'خالد'),
('gggggggg-gggg-gggg-gggg-ggggggggggg1', 'trader.test2', 'test2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'يوسف', 'ابراهيم'),
('hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhh1', 'trader.test3', 'test3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'ابراهيم', 'يوسف'),
('iiiiiiii-iiii-iiii-iiii-iiiiiiiiii1', 'trader.live1', 'live1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'عمر', 'عبدالله'),
('jjjjjjjj-jjjj-jjjj-jjjj-jjjjjjjjjjj1', 'trader.live2', 'live2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'عبدالله', 'عمر');

-- إعدادات حسابات المستخدمين
INSERT INTO "AccountSettings" ("UserId", "TradingMode", "RiskPercentage", "StrategyId", "TelegramChatId", "MaxDailyTrades", "MaxPositions", "StopLossPercentage", "TakeProfitPercentage", "IsTelegramEnabled") VALUES
-- مستخدمي Demo (5)
('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa1', 'Demo', 1.0, '11111111-1111-1111-1111-111111111111', 123456789, 20, 10, 1.5, 3.0, true),
('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbb1', 'Demo', 3.0, '22222222-2222-2222-2222-222222222222', 987654321, 15, 8, 2.0, 4.0, true),
('cccccccc-cccc-cccc-cccc-ccccccccccc1', 'Demo', 2.0, '33333333-3333-3333-3333-333333333333', 111222333, 25, 12, 1.8, 3.5, true),
('dddddddd-dddd-dddd-dddd-dddddddddd1', 'Demo', 1.5, '44444444-4444-4444-4444-444444444444', 444555666, 18, 9, 2.2, 4.5, true),
('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeee1', 'Demo', 2.5, '55555555-5555-5555-5555-555555555555', 777888999, 30, 15, 2.5, 5.0, true),
-- مستخدمي Testnet (3)
('ffffffff-ffff-ffff-ffff-fffffffffff1', 'Testnet', 2.0, '11111111-1111-1111-1111-111111111111', 111222333, 12, 6, 1.5, 3.0, true),
('gggggggg-gggg-gggg-gggg-ggggggggggg1', 'Testnet', 2.5, '33333333-3333-3333-3333-333333333333', 555666777, 20, 10, 2.0, 4.0, true),
('hhhhhhhh-hhhh-hhhh-hhhh-hhhhhhhhhhh1', 'Testnet', 1.8, '22222222-2222-2222-2222-222222222222', 888999000, 15, 8, 1.8, 3.6, true),
-- مستخدمي Live (2)
('iiiiiiii-iiii-iiii-iiii-iiiiiiiiii1', 'Live', 0.8, '11111111-1111-1111-1111-111111111111', 555666777, 5, 3, 1.0, 2.0, true),
('jjjjjjjj-jjjj-jjjj-jjjj-jjjjjjjjjjj1', 'Live', 1.2, '33333333-3333-3333-3333-333333333333', 999888777, 8, 4, 1.2, 2.4, true);

-- عرض النتائج
SELECT 
    u."Username",
    u."Email",
    a."TradingMode",
    a."RiskPercentage",
    ts."Name" AS "StrategyName",
    a."TelegramChatId",
    a."MaxDailyTrades",
    a."MaxPositions",
    a."StopLossPercentage",
    a."TakeProfitPercentage",
    a."IsTelegramEnabled"
FROM "Users" u
JOIN "AccountSettings" a ON u."Id" = a."UserId"
JOIN "TradingStrategies" ts ON a."StrategyId" = ts."Id"
WHERE u."Username" LIKE 'trader.%'
ORDER BY a."TradingMode", u."Username";

-- رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE 'تم إنشاء 10 مستخدمين تجريبيين بنجاح:';
    RAISE NOTICE '- 5 مستخدمين Demo';
    RAISE NOTICE '- 3 مستخدمين Testnet';
    RAISE NOTICE '- 2 مستخدمين Live';
    RAISE NOTICE 'كل مستخدم له إعدادات فريدة وإشعارات Telegram خاصة';
END $$;
