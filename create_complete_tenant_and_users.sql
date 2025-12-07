-- إنشاء مستأجر ومستخدمين تجريبيين بشكل كامل
-- مع جميع الحقول المطلوبة

-- إنشاء مستأجر جديد مع جميع الحقول
INSERT INTO "Tenants" (
    "Id", 
    "Identifier", 
    "Name", 
    "Description", 
    "MaxUsers", 
    "MaxAccountsPerUser", 
    "MaxTotalBalance", 
    "IsActive", 
    "SubscriptionPlan", 
    "CreatedAt", 
    "UpdatedAt"
) VALUES (
    gen_random_uuid(), 
    'TADAOL-TEST', 
    'TADAOL Test Tenant', 
    'Tenant for long-running test phase', 
    100, 
    10, 
    1000000.00, 
    true, 
    'Premium', 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP
);

-- حذف المستخدمين القدامى
DELETE FROM "Users" WHERE "Email" LIKE '%@tadaol.com';

-- إدخال 10 مستخدمين جدد مع جميع الحقول المطلوبة
WITH tenant_info AS (
    SELECT "Id" FROM "Tenants" WHERE "Identifier" = 'TADAOL-TEST' LIMIT 1
)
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
    "CreatedAt", 
    "UpdatedAt", 
    "TelegramChatId", 
    "NotificationChannelsJson", 
    "EmailVerified", 
    "IsExpertMode"
) 
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'demo1@tadaol.com', 
    'demo123hash', 
    'محمد', 
    'أحمد', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '123456789', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'demo2@tadaol.com', 
    'demo123hash', 
    'أحمد', 
    'محمد', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '987654321', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'demo3@tadaol.com', 
    'demo123hash', 
    'علي', 
    'حسن', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '111222333', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'demo4@tadaol.com', 
    'demo123hash', 
    'حسن', 
    'علي', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '444555666', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'demo5@tadaol.com', 
    'demo123hash', 
    'خالد', 
    'سعد', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '777888999', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'test1@tadaol.com', 
    'demo123hash', 
    'سعد', 
    'خالد', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '111222333', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'test2@tadaol.com', 
    'demo123hash', 
    'يوسف', 
    'ابراهيم', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '555666777', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'test3@tadaol.com', 
    'demo123hash', 
    'ابراهيم', 
    'يوسف', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '888999000', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'live1@tadaol.com', 
    'demo123hash', 
    'عمر', 
    'عبدالله', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '555666777', 
    '["Telegram"]', 
    true, 
    false
UNION ALL
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_info), 
    'live2@tadaol.com', 
    'demo123hash', 
    'عبدالله', 
    'عمر', 
    'User', 
    true, 
    true, 
    CURRENT_TIMESTAMP, 
    CURRENT_TIMESTAMP, 
    '999888777', 
    '["Telegram"]', 
    true, 
    false;

-- عرض النتائج
SELECT 
    u."Email", 
    u."FirstName", 
    u."LastName", 
    u."Role", 
    u."TelegramChatId", 
    t."Identifier" as TenantIdentifier,
    t."Name" as TenantName,
    u."CreatedAt" 
FROM "Users" u
JOIN "Tenants" t ON u."TenantId" = t."Id"
WHERE u."Email" LIKE '%@tadaol.com' 
ORDER BY u."Email";

-- عرض إحصائيات
SELECT 
    COUNT(*) as TotalUsers,
    COUNT(CASE WHEN u."Email" LIKE 'demo%@tadaol.com' THEN 1 END) as DemoUsers,
    COUNT(CASE WHEN u."Email" LIKE 'test%@tadaol.com' THEN 1 END) as TestnetUsers,
    COUNT(CASE WHEN u."Email" LIKE 'live%@tadaol.com' THEN 1 END) as LiveUsers
FROM "Users" u
WHERE u."Email" LIKE '%@tadaol.com';

-- رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE 'تم إنشاء مستأجر و10 مستخدمين تجريبيين بنجاح';
    RAISE NOTICE '- 5 مستخدمين Demo';
    RAISE NOTICE '- 3 مستخدمين Testnet';
    RAISE NOTICE '- 2 مستخدمين Live';
    RAISE NOTICE 'كل مستخدم له TenantId و TelegramChatId فريدين';
    RAISE NOTICE 'جاهز لاختبار التشغيل الطويل 24/7';
END $$;
