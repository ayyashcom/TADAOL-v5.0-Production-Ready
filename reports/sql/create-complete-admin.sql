-- حذف المستخدم القديم وإنشاء مستخدم جديد كامل
DELETE FROM "Users" WHERE "Email" = 'admin@tadaol.local';

-- إضافة مستخدم مدير جديد مع جميع الحقول المطلوبة
INSERT INTO "Users" (
    "Id", 
    "TenantId", 
    "Email", 
    "PasswordHash", 
    "FirstName", 
    "LastName", 
    "Role", 
    "IsActive", 
    "EmailVerified", 
    "AiConsent",
    "PreferredLanguage",
    "IsExpertMode",
    "TradingLevelId",
    "CreatedAt",
    "UpdatedAt"
) VALUES (
    '00000000-0000-0000-0000-000000001001',
    '9d8da962-92f3-4a7f-9c2e-57c319252596',
    'admin@tadaol.local',
    '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6',
    'Admin',
    'User',
    'Admin',
    true,
    true,
    true,
    'en',
    false,
    'DEFAULT_LEVEL_ID',
    NOW(),
    NOW()
);

SELECT 'Complete admin user created successfully' as result;
SELECT "Id", "Email", "FirstName", "Role", "IsActive", "AiConsent" FROM "Users" WHERE "Email" = 'admin@tadaol.local';
