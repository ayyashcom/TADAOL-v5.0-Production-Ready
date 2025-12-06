-- Simple fix for Role column and create admin user
USE tadaol_db;

-- Step 1: Change Role column type to nvarchar(50)
ALTER TABLE Users ALTER COLUMN Role nvarchar(50) NULL;
PRINT '✅ Role column changed to nvarchar(50)';

-- Step 2: Create default tenant with all required fields
IF NOT EXISTS (SELECT 1 FROM Tenants WHERE Id = '00000000-0000-0000-0000-000000000001')
BEGIN
    INSERT INTO Tenants (Id, Identifier, Name, MaxUsers, CreatedAt, UpdatedAt, IsActive) 
    VALUES ('00000000-0000-0000-0000-000000000001', 'default', 'Default Tenant', 100, GETUTCDATE(), GETUTCDATE(), 1);
    PRINT '✅ Default tenant created';
END

-- Step 3: Update existing users to have proper Role values
UPDATE Users SET Role = 'Trader' WHERE Role IS NULL OR Role = '';
UPDATE Users SET Role = 'Admin' WHERE Email LIKE '%admin%';
PRINT '✅ User roles updated';

-- Step 4: Set Role to NOT NULL
ALTER TABLE Users ALTER COLUMN Role nvarchar(50) NOT NULL;
PRINT '✅ Role column set to NOT NULL';

-- Step 5: Create admin user if not exists
IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'admin@tadaol.com')
BEGIN
    INSERT INTO Users (
        Id, TenantId, Email, PasswordHash, FirstName, LastName, Role, 
        IsActive, CreatedAt, UpdatedAt, EmailVerified, AiConsent, 
        IsExpertMode, PreferredLanguage, Timezone, PhoneNumber
    )
    VALUES (
        NEWID(), 
        '00000000-0000-0000-0000-000000000001', 
        'admin@tadaol.com', 
        'AQAAAAEAACcQAAAAEKqgkTJFQhQk9v2x8r8vN4X9vN4X9vN4X9vN4X9vA==', 
        'System', 
        'Administrator', 
        'Admin', 
        1, 
        GETUTCDATE(), 
        GETUTCDATE(), 
        1, 
        1,
        0,
        'en-US',
        'UTC',
        '+1234567890'
    );
    PRINT '✅ Admin user created';
END

-- Step 6: Verify
SELECT 'Users Count: ' + CAST(COUNT(*) AS NVARCHAR(10)) FROM Users;
SELECT 'Admin Users: ' + CAST(COUNT(*) AS NVARCHAR(10)) FROM Users WHERE Email = 'admin@tadaol.com';
SELECT 'Tenants Count: ' + CAST(COUNT(*) AS NVARCHAR(10)) FROM Tenants;

PRINT '✅ Fix completed successfully!';
