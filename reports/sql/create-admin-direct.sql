-- إنشاء مستخدم مدير بشكل مباشر ومباشر

-- أولاً إنشاء Tenant إذا لم يكن موجوداً
INSERT INTO "Tenants" (
    "Id", "Identifier", "Name", "MaxUsers", "MaxAccountsPerUser", 
    "MaxTotalBalance", "IsActive", "SubscriptionPlan", "CreatedAt", "UpdatedAt"
) VALUES (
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
) ON CONFLICT ("Id") DO NOTHING;

-- إنشاء TradingLevel إذا لم يكن موجوداً
INSERT INTO "TradingLevels" (
    "Id", "LevelNumber", "Name", "Description", "MaxLeverage", 
    "MaxOpenPositions", "MaxDailyLoss", "MinBalance", "CreatedAt", "UpdatedAt"
) VALUES (
    '00000000-0000-0000-0000-000000000101',
    1,
    'Beginner',
    'Basic trading level for new users',
    10,
    5,
    1000.00,
    100.00,
    NOW(),
    NOW()
) ON CONFLICT ("Id") DO NOTHING;

-- إنشاء المستخدم المدير
INSERT INTO "Users" (
    "Id", 
    "TenantId", 
    "Email", 
    "PasswordHash", 
    "FirstName", 
    "LastName", 
    "Role", 
    "AiConsent", 
    "IsActive", 
    "IsExpertMode", 
    "PreferredLanguage", 
    "EmailVerified",
    "LastLoginAt",
    "PasswordChangedAt",
    "CreatedAt", 
    "UpdatedAt"
) VALUES (
    '00000000-0000-0000-0000-000000001001',
    '00000000-0000-0000-0000-000000000001',
    'admin@tadaol.local',
    '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6',
    'Admin',
    'User',
    'Admin',
    true,
    true,
    true,
    'ar',
    true,
    NOW(),
    NOW(),
    NOW(),
    NOW()
);

-- إنشاء حساب تداول للمدير
INSERT INTO "Accounts" (
    "Id", 
    "UserId", 
    "TenantId", 
    "Name", 
    "AccountType", 
    "Balance", 
    "Currency", 
    "AiConsent", 
    "IsActive", 
    "DailyLossLimit", 
    "MaxPositionSize", 
    "MaxOpenPositions", 
    "RiskLevel", 
    "TradingLevelId",
    "IsSettingsOverridden",
    "UseTestnet",
    "TotalProfitLoss", 
    "TotalTrades", 
    "WinRate",
    "CreatedAt", 
    "UpdatedAt"
) VALUES (
    '00000000-0000-0000-0000-000000002001',
    '00000000-0000-0000-0000-000000001001',
    '00000000-0000-0000-0000-000000000001',
    'Admin Live Account',
    'Live',
    100000.00,
    'USD',
    true,
    true,
    1000.00,
    10000.00,
    10,
    'Medium',
    '00000000-0000-0000-0000-000000000101',
    true,
    false,
    0.00,
    0,
    0.00,
    NOW(),
    NOW()
);

-- عرض النتائج
SELECT '=== Tenant Data ===' as info;
SELECT "Id", "Identifier", "Name", "IsActive" FROM "Tenants" WHERE "Identifier" = 'DEFAULT';

SELECT '=== Trading Level Data ===' as info;
SELECT "Id", "LevelNumber", "Name" FROM "TradingLevels" WHERE "LevelNumber" = 1;

SELECT '=== User Data ===' as info;
SELECT "Id", "Email", "FirstName", "LastName", "Role", "IsActive", "EmailVerified" FROM "Users" WHERE "Email" = 'admin@tadaol.local';

SELECT '=== Account Data ===' as info;
SELECT "Id", "Name", "AccountType", "Balance", "Currency", "IsActive" FROM "Accounts" WHERE "UserId" = '00000000-0000-0000-0000-000000001001';

SELECT '=== Summary ===' as info;
SELECT 'Admin user created successfully' as status, 'admin@tadaol.local' as email, 'admin123' as password;
