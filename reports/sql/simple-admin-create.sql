-- إنشاء مستخدم مدير بسيط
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
    'ar',
    true,
    NOW(),
    NOW(),
    NOW()
);

SELECT 'Admin user created' as result;
SELECT "Id", "Email", "FirstName", "Role", "IsActive" FROM "Users" WHERE "Email" = 'admin@tadaol.local';
