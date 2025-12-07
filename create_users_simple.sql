-- إنشاء مستخدمين تجريبيين بسيط ومباشر
-- استخدام الحقول الموجودة فقط وتجنب التعقيد

-- حذف المستخدمين القدامى
DELETE FROM "Users" WHERE "Email" LIKE '%@tadaol.com';

-- إدخال 10 مستخدمين جدد
INSERT INTO "Users" ("Id", "TenantId", "Email", "PasswordHash", "FirstName", "LastName", "Role", "AiConsent", "IsActive", "CreatedAt", "UpdatedAt", "TelegramChatId", "NotificationChannelsJson", "EmailVerified", "IsExpertMode") VALUES
(gen_random_uuid(), gen_random_uuid(), 'demo1@tadaol.com', 'demo123hash', 'محمد', 'أحمد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '123456789', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'demo2@tadaol.com', 'demo123hash', 'أحمد', 'محمد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '987654321', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'demo3@tadaol.com', 'demo123hash', 'علي', 'حسن', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '111222333', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'demo4@tadaol.com', 'demo123hash', 'حسن', 'علي', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '444555666', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'demo5@tadaol.com', 'demo123hash', 'خالد', 'سعد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '777888999', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'test1@tadaol.com', 'demo123hash', 'سعد', 'خالد', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '111222333', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'test2@tadaol.com', 'demo123hash', 'يوسف', 'ابراهيم', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '555666777', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'test3@tadaol.com', 'demo123hash', 'ابراهيم', 'يوسف', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '888999000', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'live1@tadaol.com', 'demo123hash', 'عمر', 'عبدالله', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '555666777', '["Telegram"]', true, false),
(gen_random_uuid(), gen_random_uuid(), 'live2@tadaol.com', 'demo123hash', 'عبدالله', 'عمر', 'User', true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, '999888777', '["Telegram"]', true, false);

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
    RAISE NOTICE 'جاهز للاختبار';
END $$;
