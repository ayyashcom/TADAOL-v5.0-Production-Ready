DELETE FROM "Users" WHERE "Email" = 'superadmin@tadaol.local';

INSERT INTO "Users" (
  "Id", "Email", "PasswordHash", "FirstName", "LastName", "Role", 
  "IsActive", "CreatedAt", "UpdatedAt", "FailedLoginAttempts", "IsLocked"
) VALUES (
  '00000000-0000-0000-0000-000000000001',
  'superadmin@tadaol.local',
  '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
  'Super',
  'Admin',
  'Admin',
  true,
  NOW(),
  NOW(),
  0,
  false
) ON CONFLICT ("Email") DO UPDATE SET
  "PasswordHash" = EXCLUDED."PasswordHash",
  "UpdatedAt" = NOW(),
  "FailedLoginAttempts" = 0,
  "IsLocked" = false;
