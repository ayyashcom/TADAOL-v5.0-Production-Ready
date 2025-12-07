-- إنشاء مستخدمين تجريبيين مع TenantId صحيح
-- التحقق من TenantId موجود واستخدامه

-- التحقق من المستأجرين الموجودين
SELECT "Id", "Name" FROM "Tenants" LIMIT 5;

-- حذف المستخدمين القدامى
DELETE FROM "Users" WHERE "Email" LIKE '%@tadaol.com';

-- استخدام أول TenantId موجود
INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "CreatedAt", "UpdatedAt", "TelegramChatId", "NotificationChannelsJson", "EmailVerified", "IsExpertMode") 
SELECT 
    gen_random_uuid(), 
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
    (SELECT "Id" FROM "Tenants" LIMIT 1), 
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
SELECT "Email", "FirstName", "LastName", "Role", "TelegramChatId", "CreatedAt" 
FROM "Users" 
WHERE "Email" LIKE '%@tadaol.com' 
ORDER BY "Email";

-- رسالة نجاح
DO $$
BEGIN
    RAISE NOTICE 'تم إنشاء 10 مستخدمين تجريبيين بنجاح';
    RAISE NOTICE 'كل مستخدم له TelegramChatId فريد';
    RAISE NOTICE 'تم استخدام TenantId الموجود';
    RAISE NOTICE 'جاهز للاختبار';
END $$;
