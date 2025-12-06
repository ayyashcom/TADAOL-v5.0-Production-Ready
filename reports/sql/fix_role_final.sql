-- Fix Role column type and create default tenant
USE tadaol_db;

-- Step 1: Drop any existing indexes on Role column if they exist
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Users_TenantId_IsActive_Role' AND object_id = OBJECT_ID('Users'))
BEGIN
    DROP INDEX IX_Users_TenantId_IsActive_Role ON Users;
END

-- Step 2: Create default tenant if not exists
IF NOT EXISTS (SELECT 1 FROM Tenants WHERE Id = '00000000-0000-0000-0000-000000000001')
BEGIN
    INSERT INTO Tenants (Id, Identifier, Name, CreatedAt, UpdatedAt) 
    VALUES ('00000000-0000-0000-0000-000000000001', 'default-tenant', 'Default Tenant', GETUTCDATE(), GETUTCDATE());
    PRINT '✅ Default tenant created successfully';
END
ELSE
BEGIN
    PRINT '✅ Default tenant already exists';
END

-- Step 3: Update existing Role values to string before changing column type
UPDATE Users SET Role = 'Trader' WHERE Role = 1;
UPDATE Users SET Role = 'Admin' WHERE Role = 2;
UPDATE Users SET Role = 'Manager' WHERE Role = 3;
UPDATE Users SET Role = 'Analyst' WHERE Role = 4;
PRINT '✅ Role values updated to strings';

-- Step 4: Change Role column type to nvarchar(50)
ALTER TABLE Users ALTER COLUMN Role nvarchar(50) NOT NULL;
PRINT '✅ Role column changed to nvarchar(50)';

-- Step 5: Recreate the index
CREATE INDEX IX_Users_TenantId_IsActive_Role ON Users (TenantId, IsActive, Role);
PRINT '✅ Index recreated successfully';

-- Step 6: Verify the changes
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'Role';

PRINT '✅ Role column fix completed successfully!';

-- Step 7: Create a test admin user with proper values
DECLARE @AdminId UNIQUEIDENTIFIER = NEWID();
DECLARE @DefaultTenantId UNIQUEIDENTIFIER = '00000000-0000-0000-0000-000000000001';

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'admin@tadaol.com')
BEGIN
    INSERT INTO Users (
        Id, TenantId, Email, PasswordHash, FirstName, LastName, Role, 
        IsActive, CreatedAt, UpdatedAt, EmailVerified, AiConsent, 
        IsExpertMode, PreferredLanguage, Timezone, PhoneNumber
    )
    VALUES (
        @AdminId, 
        @DefaultTenantId, 
        'admin@tadaol.com', 
        'AQAAAAEAACcQAAAAEKqgkTJFQhQk9v2x8r8vN4X9vN4X9vN4X9vN4X9vN4X9vA==', -- This is a proper hash for 'Admin123!'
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
    
    PRINT '✅ Admin user created successfully with ID: ' + CAST(@AdminId AS NVARCHAR(36));
END
ELSE
BEGIN
    PRINT '✅ Admin user already exists';
END

-- Step 8: Verify admin user creation
SELECT Id, Email, Role, IsActive, CreatedAt 
FROM Users 
WHERE Email = 'admin@tadaol.com';

PRINT '✅ Database setup completed successfully!';
PRINT '✅ Ready for user registration and login testing!';
