-- إنشاء مستخدم مدير مع كلمة مرور مشفرة بشكل صحيح
-- كلمة المرور: admin123
-- الـ Hash تم إنشاؤه باستخدام BCrypt

-- حذف المستخدم القديم أولاً
DELETE FROM "Users" WHERE "Email" = 'admin@tadaol.local';

-- إنشاء المستخدم الجديد مع كلمة مرور صحيحة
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
    "CreatedAt", 
    "UpdatedAt"
) VALUES (
    '00000000-0000-0000-0000-000000001002',
    '9d8da962-92f3-4a7f-9c2e-57c319252596',
    'admin@tadaol.local',
