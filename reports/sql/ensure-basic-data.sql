-- إضافة البيانات الأساسية لضمان تشغيل TADAOL v5.0
-- متوافق مع الهيكل الفعلي للجداول بعد EF Core Migrations

-- إضافة Tenant افتراضي
INSERT INTO "Tenants" ("Id", "Identifier", "Name", "Description", "MaxUsers", "MaxAccountsPerUser", "MaxTotalBalance", "IsActive", "SettingsJson", "AdminEmail", "AdminPhone", "SubscriptionPlan", "CreatedAt", "UpdatedAt")
VALUES (
    gen_random_uuid(),
    'DEFAULT',
    'Default Tenant',
    'Default tenant for TADAOL platform',
    100,
    10,
    1000000.00,
    true,
    '{"theme": "light", "language": "ar"}',
    'admin@tadaol.local',
    '+966500000000',
    'Professional',
    NOW(),
    NOW()
) ON CONFLICT ("Identifier") DO NOTHING;

-- إضافة مستويات التداول الأساسية
INSERT INTO "TradingLevels" ("Id", "LevelName", "LevelNumber", "MinimumPositionSize", "MaximumPositionSize", "MaximumLeverage", "RiskPercentage", "RiskLevel", "LevelDescription", "FiltersJson", "IsActive", "CreatedAt", "UpdatedAt")
VALUES 
    (
        gen_random_uuid(),
        'مبتدئ',
        1,
        0.001,
        0.1,
        10,
        1.0,
        'Low',
        'مستوى التداول للمبتدئين مع مخاطرة منخفضة',
        '{"maxPositions": 3, "maxDailyLoss": 50}',
        true,
        NOW(),
        NOW()
    ),
    (
        gen_random_uuid(),
        'متوسط',
        2,
        0.01,
        1.0,
        20,
        2.0,
        'Medium',
        'مستوى التداول المتوسط مع مخاطرة معتدلة',
        '{"maxPositions": 5, "maxDailyLoss": 100}',
        true,
        NOW(),
        NOW()
    ),
    (
        gen_random_uuid(),
        'خبير',
        3,
        0.1,
        10.0,
        50,
        3.0,
        'High',
        'مستوى التداول للخبراء مع مخاطرة عالية',
        '{"maxPositions": 10, "maxDailyLoss": 200}',
        true,
        NOW(),
        NOW()
    ) ON CONFLICT ("LevelNumber") DO NOTHING;

-- إضافة إعدادات النظام الأساسية
INSERT INTO "SystemDefaults" ("Id", "SettingKey", "SettingValue", "FallbackValue", "SettingType", "Description", "Category", "IsCritical", "IsEncrypted", "CreatedAt", "UpdatedAt")
VALUES 
    (
        gen_random_uuid(),
        'MAX_DAILY_TRADES',
        '50',
        '50',
        'Integer',
        'الحد الأقصى للصفقات اليومية',
        'Trading',
        true,
        false,
        NOW(),
        NOW()
    ),
    (
        gen_random_uuid(),
        'MIN_BALANCE',
        '100',
        '100',
        'Decimal',
        'الحد الأدنى للرصيد',
        'Trading',
        true,
        false,
        NOW(),
        NOW()
    ),
    (
        gen_random_uuid(),
        'DEFAULT_LEVERAGE',
        '10',
        '10',
        'Integer',
        'الرافعة المالية الافتراضية',
        'Trading',
        true,
        false,
        NOW(),
        NOW()
    ) ON CONFLICT ("SettingKey") DO NOTHING;

-- الحصول على Tenant ID
DO $$
DECLARE
    default_tenant_id UUID;
BEGIN
    SELECT "Id" INTO default_tenant_id FROM "Tenants" WHERE "Identifier" = 'DEFAULT' LIMIT 1;
    
    -- إضافة مستخدمين أساسيين إذا لم يكونوا موجودين
    INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "PreferredLanguage", "EmailVerified", "CreatedAt", "UpdatedAt")
    VALUES 
        (
            gen_random_uuid(),
            default_tenant_id,
            'admin@tadaol.local',
            '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6',
            'Admin',
            'User',
            'Admin',
            true,
            true,
            'ar',
            true,
            NOW(),
            NOW()
        ),
        (
            gen_random_uuid(),
            default_tenant_id,
            'trader@tadaol.local',
            '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6',
            'Trader',
            'User',
            'Trader',
            true,
            true,
            'ar',
            true,
            NOW(),
            NOW()
        ) ON CONFLICT ("TenantId", "Email") DO NOTHING;
END $$;

-- إشاء حسابات تداول للمستخدمين
DO $$
DECLARE
    admin_user_id UUID;
    trader_user_id UUID;
    default_tenant_id UUID;
    beginner_level_id UUID;
BEGIN
    -- الحصول على IDs
    SELECT "Id" INTO admin_user_id FROM "Users" WHERE "Email" = 'admin@tadaol.local' LIMIT 1;
    SELECT "Id" INTO trader_user_id FROM "Users" WHERE "Email" = 'trader@tadaol.local' LIMIT 1;
    SELECT "Id" INTO default_tenant_id FROM "Tenants" WHERE "Identifier" = 'DEFAULT' LIMIT 1;
    SELECT "Id" INTO beginner_level_id FROM "TradingLevels" WHERE "LevelNumber" = 1 LIMIT 1;
    
    -- إشاء حسابات للمستخدمين
    INSERT INTO "Accounts" ("Id", "UserId", "TenantId", "Name", "AccountType", "Balance", "Currency", "AiConsent", "IsActive", "DailyLossLimit", "MaxPositionSize", "MaxOpenPositions", "RiskLevel", "TradingLevelId", "CreatedAt", "UpdatedAt", "TotalProfitLoss", "TotalTrades", "WinRate", "UseTestnet")
    VALUES 
        (
            gen_random_uuid(),
            admin_user_id,
            default_tenant_id,
            'Admin Live Account',
            'Live',
            10000.00,
            'USD',
            true,
            true,
            100.00,
            1000.00,
            5,
            'Medium',
            beginner_level_id,
            NOW(),
            NOW(),
            0.00,
            0,
            0.00,
            true
        ),
        (
            gen_random_uuid(),
            trader_user_id,
            default_tenant_id,
            'Trader Demo Account',
            'Demo',
            10000.00,
            'USD',
            true,
            true,
            50.00,
            500.00,
            3,
            'Low',
            beginner_level_id,
            NOW(),
            NOW(),
            0.00,
            0,
            0.00,
            true
        ) ON CONFLICT ("UserId", "Name") DO NOTHING;
END $$;

-- إضافة استراتيجيات تداول أساسية
INSERT INTO "Strategies" ("Id", "Name", "Description", "ClassName", "Type", "IsActive", "MinBalance", "MaxRiskPerTrade", "CreatedAt", "UpdatedAt")
VALUES 
    (
        gen_random_uuid(),
        'MA Cross Strategy',
        'Strategy based on moving averages crossover',
        'MACrossStrategy',
        1,
        true,
        100.00,
        2.0,
        NOW(),
        NOW()
    ),
    (
        gen_random_uuid(),
        'RSI Strategy',
        'Strategy based on RSI indicator',
        'RSIStrategy',
        1,
        true,
        100.00,
        1.5,
        NOW(),
        NOW()
    ) ON CONFLICT DO NOTHING;

-- بيانات السوق النموذجية
INSERT INTO "MarketData" ("Id", "Symbol", "Timeframe", "Source", "Timestamp", "Open", "High", "Low", "Close", "Volume", "Bid", "Ask")
VALUES 
    (
        gen_random_uuid(),
        'BTCUSDT',
        '1h',
        'Binance',
        NOW() - INTERVAL '1 hour',
        45000.00,
        45500.00,
        44800.00,
        45200.00,
        1250.50,
        45199.00,
        45201.00
    ),
    (
        gen_random_uuid(),
        'ETHUSDT',
        '1h',
        'Binance',
        NOW() - INTERVAL '1 hour',
        3200.00,
        3250.00,
        3180.00,
        3220.00,
        850.25,
        3219.00,
        3221.00
    ) ON CONFLICT DO NOTHING;

-- عرض ملخص البيانات المضافة
SELECT 
    'Data Summary' as info_type,
    COUNT(DISTINCT t."Id") as tenant_count,
    COUNT(DISTINCT u."Id") as user_count,
    COUNT(DISTINCT a."Id") as account_count,
    COUNT(DISTINCT tl."Id") as trading_levels_count,
    COUNT(DISTINCT sd."Id") as system_defaults_count,
    COUNT(DISTINCT s."Id") as strategies_count,
    COUNT(DISTINCT md."Id") as market_data_count
FROM "Tenants" t
LEFT JOIN "Users" u ON t."Id" = u."TenantId"
LEFT JOIN "Accounts" a ON u."Id" = a."UserId"
LEFT JOIN "TradingLevels" tl ON tl."Id" = a."TradingLevelId"
LEFT JOIN "SystemDefaults" sd ON 1=1
LEFT JOIN "Strategies" s ON 1=1
LEFT JOIN "MarketData" md ON 1=1;

SELECT 'TADAOL v5.0 Database is now fully populated and ready for operation!' as status;
