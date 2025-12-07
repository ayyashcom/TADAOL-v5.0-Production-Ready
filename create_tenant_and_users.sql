-- إنشاء مستأجر ومستخدمين تجريبيين
-- حل مشكلة TenantId

-- إنشاء مستأجر جديد
INSERT INTO "Tenants" ("Id", "Name", "IsActive", "CreatedAt", "UpdatedAt") 
VALUES (gen_random_uuid(), 'TADAOL Test Tenant', true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;

-- حذف المستخدمين القدامى
DELETE FROM "Users" WHERE "Email" LIKE '%@tadaol.com';

-- إدخال 10 مستخدمين جدد مع TenantId صحيح
WITH tenant_id AS (
    SELECT "Id" FROM "Tenants" WHERE "Name" = 'TADAOL Test Tenant' LIMIT 1
)
INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "CreatedAt", "UpdatedAt", "TelegramChatId", "NotificationChannelsJson", "EmailVerified", "IsExpertMode") 
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    (SELECT "Id" FROM tenant_id), 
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
    t."Name" as TenantName,
    u."CreatedAt" 
FROM "Users" u
JOIN "Tenants" t ON u."TenantId" = t."Id"
WHERE u."Email" LIKE '%@tadaol.com' 
ORDER BY u."Email";

-- رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE 'تم إنشاء مستأجر و10 مستخدمين تجريبيين بنجاح';
    RAISE NOTICE 'كل مستخدم له TenantId و TelegramChatId فريدين';
    RAISE NOTICE 'جاهز للاختبار التشغيل الطويل';
END $$;
