-- تحديث كلمة المرور للمستخدم المدير
UPDATE "Users" 
SET "PasswordHash" = '$2a$11$92IXUNpkjO0rOQ5byMi.Ye4oKoEaRoTx3MzOW8CkGKnRigK2sUqLjx'
WHERE "Email" = 'admin@tadaol.local';

SELECT 'Password updated successfully' as result;
SELECT "Id", "Email", "FirstName", "Role", "IsActive" FROM "Users" WHERE "Email" = 'admin@tadaol.local';
