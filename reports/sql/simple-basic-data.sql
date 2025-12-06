-- بيانات أساسية مبسطة لضمان تشغيل TADAOL v5.0
-- متوافق مع الهيكل الفعلي للجداول

-- إضافة Tenant افتراضي
INSERT INTO "Tenants" ("Id", "Identifier", "Name", "MaxUsers", "MaxAccountsPerUser", "MaxTotalBalance", "IsActive", "SubscriptionPlan", "CreatedAt", "UpdatedAt")
VALUES (
    '00000000-0000-0000-0000-000000000001',
    'DEFAULT',
    'Default Tenant',
    100,
    10,
    1000000.00,
    true,
    'Professional',
    NOW(),
    NOW()
) ON CONFLICT ("Identifier") DO NOTHING;

-- إضافة مستويات التداول الأساسية
INSERT INTO "TradingLevels" ("Id", "LevelName", "LevelNumber", "MinimumPositionSize", "MaximumPositionSize", "MaximumLeverage", "RiskPercentage", "RiskLevel", "LevelDescription", "FiltersJson", "IsActive", "CreatedAt", "UpdatedAt")
VALUES 
    ('00000000-0000-0000-0000-000000000010', 'مبتدئ', 1, 0.001, 0.1, 10, 1.0, 'Low', 'مستوى المبتدئين', '{"maxPositions": 3}', true, NOW(), NOW()),
    ('00000000-0000-0000-0000-000000000020', 'متوسط', 2, 0.01, 1.0, 20, 2.0, 'Medium', 'مستوى المتوسط', '{"maxPositions": 5}', true, NOW(), NOW()),
    ('00000000-0000-0000-0000-000000000030', 'خبير', 3, 0.1, 10.0, 50, 3.0, 'High', 'مستوى الخبراء', '{"maxPositions": 10}', true, NOW(), NOW())
ON CONFLICT ("LevelNumber") DO NOTHING;

-- إضافة إعدادات النظام الأساسية
INSERT INTO "SystemDefaults" ("Id", "SettingKey", "SettingValue", "SettingType", "Description", "Category", "IsCritical", "IsEncrypted", "CreatedAt", "UpdatedAt")
VALUES 
    ('00000000-0000-0000-0000-000000000100', 'MAX_DAILY_TRADES', '50', 'Integer', 'الحد الأقصى للصفقات', 'Trading', true, false, NOW(), NOW()),
    ('00000000-0000-0000-0000-000000000200', 'MIN_BALANCE', '100', 'Decimal', 'الحد الأدنى للرصيد', 'Trading', true, false, NOW(), NOW()),
    ('00000000-0000-0000-0000-000000000300', 'DEFAULT_LEVERAGE', '10', 'Integer', 'الرافعة المالية', 'Trading', true, false, NOW(), NOW())
ON CONFLICT ("SettingKey") DO NOTHING;

-- إضافة مستخدمين أساسيين
INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "IsExpertMode", "PreferredLanguage", "EmailVerified", "CreatedAt", "UpdatedAt")
VALUES 
    ('00000000-0000-0000-0000-000000001001', '00000000-0000-0000-0000-000000000001', 'admin@tadaol.local', '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6', 'Admin', 'User', 'Admin', true, true, false, 'ar', true, NOW(), NOW()),
    ('00000000-0000-0000-0000-000000001002', '00000000-0000-0000-0000-000000000001', 'trader@tadaol.local', '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6', 'Trader', 'User', 'Trader', true, true, false, 'ar', true, NOW(), NOW())
ON CONFLICT ("TenantId", "Email") DO NOTHING;

-- إشاء حسابات تداول
INSERT INTO "Accounts" ("Id", "UserId", "TenantId", "Name", "AccountType", "Balance", "Currency", "AiConsent", "IsActive", "DailyLossLimit", "MaxPositionSize", "MaxOpenPositions", "RiskLevel", "TradingLevelId", "CreatedAt", "UpdatedAt", "TotalProfitLoss", "TotalTrades", "WinRate", "UseTestnet")
VALUES 
    ('00000000-0000-0000-0000-000000002001', '00000000-0000-0000-0000-000000001001', '00000000-0000-0000-0000-000000000001', 'Admin Live Account', 'Live', 10000.00, 'USD', true, true, 100.00, 1000.00, 5, 'Medium', '00000000-0000-0000-0000-000000000010', NOW(), NOW(), 0.00, 0, 0.00, true),
    ('00000000-0000-0000-0000-000000002002', '00000000-0000-0000-0000-000000001002', '00000000-0000-0000-0000-000000000001', 'Trader Demo Account', 'Demo', 10000.00, 'USD', true, true, 50.00, 500.00, 3, 'Low', '00000000-0000-0000-0000-000000000010', NOW(), NOW(), 0.00, 0, 0.00, true)
ON CONFLICT ("UserId", "Name") DO NOTHING;

-- عرض ملخص البيانات
SELECT 
    'Data Summary' as info_type,
    COUNT(DISTINCT t."Id") as tenant_count,
    COUNT(DISTINCT u."Id") as user_count,
    COUNT(DISTINCT a."Id") as account_count,
    COUNT(DISTINCT tl."Id") as trading_levels_count,
    COUNT(DISTINCT sd."Id") as system_defaults_count
FROM "Tenants" t
LEFT JOIN "Users" u ON t."Id" = u."TenantId"
LEFT JOIN "Accounts" a ON u."Id" = a."UserId"
LEFT JOIN "TradingLevels" tl ON 1=1
LEFT JOIN "SystemDefaults" sd ON 1=1;

SELECT 'TADAOL v5.0 Database is now populated with basic data and ready for operation!' as status;
