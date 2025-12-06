-- تحديث كلمة المرور للمستخدم المدير
UPDATE "Users" 
SET "PasswordHash" = '$2a$11$lQ28jGB5i6m.KXwyGX3IueE1P7sH8H8q6T8k9J8k2fW8a8l9dR6'
WHERE "Email" = 'admin@tadaol.local';

SELECT 'Password updated' as result;
SELECT "Id", "Email", "FirstName", "Role", "IsActive" FROM "Users" WHERE "Email" = 'admin@tadaol.local';
