DELETE FROM "Users" WHERE "Email" = 'superadmin@tadaol.local';
INSERT INTO "Users" (
    "Id", "Email", "PasswordHash", "FirstName", "LastName", 
    "Role", "IsActive", "CreatedAt", "UpdatedAt", "FailedLoginAttempts", "IsLocked"
) VALUES (
    '00000000-0000-0000-0000-000000000001',
    'superadmin@tadaol.local',
    '$2a$10$LwT9Z1k3vB8eX5vR8rF9Puez8z8kR8vF9PueR8vF9PueR8vF9PueR8',
    'Super',
    'Admin',
    'Admin',
    true,
    NOW(),
    NOW(),
    0,
    false
);
