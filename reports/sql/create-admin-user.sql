-- إنشاء مستخدم مدير مع كل الصلاحيات
-- متوافق مع هيكل الجداول الفعلي

-- أولاً نتأكد من وجود Tenant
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
) ON CONFLICT ("Id") DO NOTHING;

-- إنشاء مستخدم مدير مع جميع الصلاحيات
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
    "IsEmailVerified",
    "IsPhoneVerified",
    "TwoFactorEnabled",
    "AccountLocked",
    "FailedLoginAttempts",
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
    true,
    false,
    false,
    false,
    0,
    NOW(),
    NOW(),
    NOW(),
    NOW()
) ON CONFLICT ("Email") DO NOTHING;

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
    (SELECT "Id" FROM "TradingLevels" WHERE "LevelNumber" = 1 LIMIT 1),
    true,
    true,
    0.00,
    0,
    0.00,
    NOW(),
    NOW()
) ON CONFLICT ("UserId", "Name") DO NOTHING;

-- عرض بيانات المستخدم المدير
SELECT 
    '=== بيانات المستخدم المدير ===' as info,
    u."Id" as user_id,
    u."Email" as email,
    u."FirstName" as first_name,
    u."LastName" as last_name,
    u."Role" as role,
    u."IsActive" as is_active,
    u."IsExpertMode" as is_expert_mode,
    u."AiConsent" as ai_consent,
    u."PreferredLanguage" as language,
    u."EmailVerified" as email_verified,
    u."TwoFactorEnabled" as two_factor_enabled,
    u."AccountLocked" as account_locked,
    u."CreatedAt" as created_at
FROM "Users" u 
WHERE u."Role" = 'Admin' AND u."Email" = 'admin@tadaol.local';

-- عرض بيانات حساب المدير
SELECT 
    '=== بيانات حساب المدير ===' as info,
    a."Id" as account_id,
    a."Name" as account_name,
    a."AccountType" as account_type,
    a."Balance" as balance,
    a."Currency" as currency,
    a."DailyLossLimit" as daily_loss_limit,
    a."MaxPositionSize" as max_position_size,
    a."MaxOpenPositions" as max_open_positions,
    a."RiskLevel" as risk_level,
    a."IsSettingsOverridden" as settings_overridden,
    a."UseTestnet" as use_testnet,
    a."TotalProfitLoss" as total_pnl,
    a."TotalTrades" as total_trades,
    a."WinRate" as win_rate
FROM "Accounts" a 
JOIN "Users" u ON a."UserId" = u."Id"
WHERE u."Role" = 'Admin' AND u."Email" = 'admin@tadaol.local';

SELECT 
    'معلومات الدخول للمدير:' as access_info,
    'البريد الإلكتروني: admin@tadaol.local' as email,
    'كلمة المرور: admin123' as password,
    'الدور: Admin (صلاحيات كاملة)' as role,
    'اللغة: العربية' as language,
    'الحساب: Admin Live Account' as account;
