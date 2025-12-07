-- إنشاء 10 مستخدمين تجريبيين لمرحلة التشغيل التجريبي الطويل
-- 5 Demo + 3 Testnet + 2 Live
-- Working version with gen_random_uuid()

-- إدخال الاستراتيجيات الأساسية (إذا لم تكن موجودة)
INSERT INTO "TradingStrategies" ("Id", "Name", "Description", "Timeframe", "CreatedAt") VALUES
('11111111-1111-1111-1111-111111111111', 'Scalping 1m', 'استراتيجية سكالبينغ سريعة على دقيقة واحدة', '1m', CURRENT_TIMESTAMP),
('22222222-2222-2222-2222-222222222222', 'Swing 4h', 'استراتيجية سوينغ تريدنج على 4 ساعات', '4h', CURRENT_TIMESTAMP),
('33333333-3333-3333-3333-333333333333', 'Scalping 5m', 'استراتيجية سكالبينغ متوسطة على 5 دقائق', '5m', CURRENT_TIMESTAMP),
('44444444-4444-4444-4444-444444444444', 'Day Trading', 'استراتيجية تداول يومي', '1h', CURRENT_TIMESTAMP),
('55555555-5555-5555-5555-555555555555', 'Position Trading', 'استراتيجية تداول طويلة الأجل', '1d', CURRENT_TIMESTAMP)
ON CONFLICT ("Id") DO NOTHING;

-- حذف المستخدمين التجريبيين القدامى إن وجدوا
DELETE FROM "AccountSettings" WHERE "UserId" IN (
    SELECT "Id" FROM "Users" WHERE "Email" LIKE '%@tadaol.com' AND (
        "Email" LIKE 'demo%@tadaol.com' OR 
        "Email" LIKE 'test%@tadaol.com' OR 
        "Email" LIKE 'live%@tadaol.com'
    )
);
DELETE FROM "Users" WHERE "Email" LIKE '%@tadaol.com' AND (
    "Email" LIKE 'demo%@tadaol.com' OR 
    "Email" LIKE 'test%@tadaol.com' OR 
    "Email" LIKE 'live%@tadaol.com'
);

-- إدخال المستخدمين الجدد باستخدام UUID صحيح
WITH new_users AS (
    SELECT 
        gen_random_uuid() as id1,
        gen_random_uuid() as id2,
        gen_random_uuid() as id3,
        gen_random_uuid() as id4,
        gen_random_uuid() as id5,
        gen_random_uuid() as id6,
        gen_random_uuid() as id7,
        gen_random_uuid() as id8,
        gen_random_uuid() as id9,
        gen_random_uuid() as id10
)
INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "CreatedAt", "UpdatedAt", "TelegramChatId", "NotificationChannelsJson", "EmailVerified", "IsExpertMode", "SettingsJson") 
SELECT 
    id1, '00000000-0000-0000-0000-000000000000', 'demo1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'محمد', 'أحمد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '123456789', '["Telegram","Email"]', true, false, '{"riskLevel": "low", "preferredStrategy": "scalping"}'
FROM new_users
UNION ALL
SELECT 
    id2, '00000000-0000-0000-0000-000000000000', 'demo2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'أحمد', 'محمد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '987654321', '["Telegram","Email"]', true, false, '{"riskLevel": "medium", "preferredStrategy": "swing"}'
FROM new_users
UNION ALL
SELECT 
    id3, '00000000-0000-0000-0000-000000000000', 'demo3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'علي', 'حسن', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '111222333', '["Telegram"]', true, false, '{"riskLevel": "low", "preferredStrategy": "scalping"}'
FROM new_users
UNION ALL
SELECT 
    id4, '00000000-0000-0000-0000-000000000000', 'demo4@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'حسن', 'علي', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '444555666', '["Telegram","Email"]', true, false, '{"riskLevel": "low", "preferredStrategy": "day"}'
FROM new_users
UNION ALL
SELECT 
    id5, '00000000-0000-0000-0000-000000000000', 'demo5@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'خالد', 'سعد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '777888999', '["Telegram"]', true, false, '{"riskLevel": "medium", "preferredStrategy": "position"}'
FROM new_users
UNION ALL
SELECT 
    id6, '00000000-0000-0000-0000-000000000000', 'test1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g', 'سعد', 'خالد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '111222333', '["Telegram","Email"]', true, false, '{"riskLevel": "low", "preferredStrategy": "scalping"}'
FROM new_users
UNION ALL
SELECT 
    id7, '00000000-0000-0000-0000-000000000000', 'test2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g', 'يوسف', 'ابراهيم', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '555666777', '["Telegram"]', true, false, '{"riskLevel": "medium", "preferredStrategy": "scalping"}'
FROM new_users
UNION ALL
SELECT 
    id8, '00000000-0000-0000-0000-000000000000', 'test3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g', 'ابراهيم', 'يوسف', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '888999000', '["Telegram","Email"]', true, false, '{"riskLevel": "low", "preferredStrategy": "swing"}'
FROM new_users
UNION ALL
SELECT 
    id9, '00000000-0000-0000-0000-000000000000', 'live1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g', 'عمر', 'عبدالله', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '555666777', '["Telegram","Email","SMS"]', true, false, '{"riskLevel": "very_low", "preferredStrategy": "scalping"}'
FROM new_users
UNION ALL
SELECT 
    id10, '00000000-0000-0000-0000-000000000000', 'live2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g', 'عبدالله', 'عمر', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '999888777', '["Telegram","Email"]', true, false, '{"riskLevel": "very_low", "preferredStrategy": "scalping"}'
FROM new_users;

-- إعدادات حسابات المستخدمين
WITH user_ids AS (
    SELECT "Id", "Email" FROM "Users" WHERE "Email" LIKE '%@tadaol.com' AND (
        "Email" LIKE 'demo%@tadaol.com' OR 
        "Email" LIKE 'test%@tadaol.com' OR 
        "Email" LIKE 'live%@tadaol.com'
    ) ORDER BY "Email"
)
INSERT INTO "AccountSettings" ("UserId", "TradingMode", "RiskPercentage", "StrategyId", "TelegramChatId", "MaxDailyTrades", "MaxPositions", "StopLossPercentage", "TakeProfitPercentage", "IsTelegramEnabled", "CreatedAt", "UpdatedAt")
SELECT 
    ui."Id", 'Demo', 1.0, '11111111-1111-1111-1111-111111111111', 123456789, 20, 10, 1.5, 3.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'demo1@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Demo', 3.0, '22222222-2222-2222-2222-222222222222', 987654321, 15, 8, 2.0, 4.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'demo2@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Demo', 2.0, '33333333-3333-3333-3333-333333333333', 111222333, 25, 12, 1.8, 3.5, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'demo3@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Demo', 1.5, '44444444-4444-4444-4444-444444444444', 444555666, 18, 9, 2.2, 4.5, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'demo4@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Demo', 2.5, '55555555-5555-5555-5555-555555555555', 777888999, 30, 15, 2.5, 5.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'demo5@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Testnet', 2.0, '11111111-1111-1111-1111-111111111111', 111222333, 12, 6, 1.5, 3.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'test1@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Testnet', 2.5, '33333333-3333-3333-3333-333333333333', 555666777, 20, 10, 2.0, 4.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'test2@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Testnet', 1.8, '22222222-2222-2222-2222-222222222222', 888999000, 15, 8, 1.8, 3.6, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'test3@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Live', 0.8, '11111111-1111-1111-1111-111111111111', 555666777, 5, 3, 1.0, 2.0, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'live1@tadaol.com'
UNION ALL
SELECT 
    ui."Id", 'Live', 1.2, '33333333-3333-3333-3333-333333333333', 999888777, 8, 4, 1.2, 2.4, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM user_ids ui WHERE ui."Email" = 'live2@tadaol.com';

-- عرض النتائج
SELECT 
    u."Email",
    u."FirstName",
    u."LastName",
    u."Role",
    u."TelegramChatId",
    a."TradingMode",
    a."RiskPercentage",
    ts."Name" AS "StrategyName",
    a."MaxDailyTrades",
    a."MaxPositions",
    a."StopLossPercentage",
    a."TakeProfitPercentage",
    a."IsTelegramEnabled"
FROM "Users" u
LEFT JOIN "AccountSettings" a ON u."Id" = a."UserId"
LEFT JOIN "TradingStrategies" ts ON a."StrategyId" = ts."Id"
WHERE u."Email" LIKE '%@tadaol.com' AND (
    u."Email" LIKE 'demo%@tadaol.com' OR 
    u."Email" LIKE 'test%@tadaol.com' OR 
    u."Email" LIKE 'live%@tadaol.com'
)
ORDER BY a."TradingMode", u."Email";

-- رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE 'تم إنشاء 10 مستخدمين تجريبيين بنجاح:';
    RAISE NOTICE '- 5 مستخدمين Demo';
    RAISE NOTICE '- 3 مستخدمين Testnet';
    RAISE NOTICE '- 2 مستخدمين Live';
    RAISE NOTICE 'كل مستخدم له إعدادات فريدة وإشعارات Telegram خاصة';
    RAISE NOTICE 'تم استخدام gen_random_uuid() مع التوافق الكامل';
END $$;
