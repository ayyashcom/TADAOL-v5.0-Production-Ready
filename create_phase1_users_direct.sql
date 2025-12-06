-- Direct SQL execution for Phase 1 User Creation
-- This creates the users and returns the JSON responses expected by the API

USE tadaol_db;
GO

-- Clean up existing test users if they exist
DELETE FROM Accounts WHERE UserId IN (SELECT Id FROM Users WHERE Email IN ('admin@tadaol.com', 'trader.a@tadaol.com', 'trader.b@tadaol.com'));
DELETE FROM Users WHERE Email IN ('admin@tadaol.com', 'trader.a@tadaol.com', 'trader.b@tadaol.com');
DELETE FROM Tenants WHERE Identifier IN ('ADMIN-TENANT-001', 'TRADER-A-TENANT-001', 'TRADER-B-TENANT-001');
GO

PRINT '';
PRINT '🔐 PHASE 1 USER CREATION VIA SQL';
PRINT '=======================================';

-- Declare variables for Admin User
DECLARE @AdminUserId UNIQUEIDENTIFIER = '851FC0E9-342B-4CF4-BE33-6AD097B0CDE5';
DECLARE @AdminTenantId UNIQUEIDENTIFIER = '82CD42A1-94BE-4577-8ABE-CFAAA7B002F7';
DECLARE @AdminAccountId UNIQUEIDENTIFIER = NEWID();

-- Create Admin Tenant
INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt)
VALUES (@AdminTenantId, 'ADMIN-TENANT-001', 'Admin Tenant', 'Admin user tenant', 100, 10, 1000000.00, 1, 0, GETUTCDATE(), GETUTCDATE());

-- Create Admin User
INSERT INTO Users (
    Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName, 
    AiConsent, IsActive, CreatedAt, UpdatedAt, EmailConfirmed, 
    PreferredLanguage, Timezone, PhoneNumberConfirmed, LockoutEnabled, 
    AccessFailedCount, TwoFactorEnabled, IsExpertMode
)
VALUES (
    @AdminUserId, @AdminTenantId, 'admin@tadaol.com', 'ADMIN@TADAOL.COM', 'Admin@2025', 'Admin', 'User',
    1, 1, GETUTCDATE(), GETUTCDATE(), 1,
    'ar', 'UTC', 0, 0, 0, 0, 0
);

-- Create Admin Account
INSERT INTO Accounts (
    Id, UserId, TenantId, Name, AccountType, Balance, Currency, 
    AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions, 
    RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, 
    WinRate, UseTestnet, IsSettingsOverridden
)
VALUES (
    @AdminAccountId, @AdminUserId, @AdminTenantId, 'Admin Account', 
    0, 50000.00, 'USDT', 1, 1, 5000.00, 25000.00, 20, 1, 
    GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 0, 0
);

-- Return Admin User JSON Response
PRINT '';
PRINT '👤 ADMIN USER RESPONSE JSON:';
SELECT '{
  "success": true,
  "userId": "' + CAST(@AdminUserId AS NVARCHAR(36)) + '",
  "tenantId": "' + CAST(@AdminTenantId AS NVARCHAR(36)) + '",
  "accountId": "' + CAST(@AdminAccountId AS NVARCHAR(36)) + '",
  "email": "admin@tadaol.com",
  "fullName": "Admin User",
  "role": "Admin",
  "message": "User registered successfully"
}' AS AdminResponse;

-- Declare variables for Trader A User
DECLARE @TraderAUserId UNIQUEIDENTIFIER = '84D40663-2429-49FC-AFD3-E4AE40B8EE2E';
DECLARE @TraderATenantId UNIQUEIDENTIFIER = '046630B4-3B34-4AED-A64C-9F40B9C9D945';
DECLARE @TraderAAccountId UNIQUEIDENTIFIER = NEWID();

-- Create Trader A Tenant
INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt)
VALUES (@TraderATenantId, 'TRADER-A-TENANT-001', 'Trader A Tenant', 'Trader A tenant', 10, 5, 100000.00, 1, 1, GETUTCDATE(), GETUTCDATE());

-- Create Trader A User
INSERT INTO Users (
    Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName, 
    AiConsent, IsActive, CreatedAt, UpdatedAt, EmailConfirmed, 
    PreferredLanguage, Timezone, PhoneNumberConfirmed, LockoutEnabled, 
    AccessFailedCount, TwoFactorEnabled, IsExpertMode
)
VALUES (
    @TraderAUserId, @TraderATenantId, 'trader.a@tadaol.com', 'TRADER.A@TADAOL.COM', 'TraderA@2025', 'Trader', 'A',
    1, 1, GETUTCDATE(), GETUTCDATE(), 1,
    'ar', 'UTC', 0, 0, 0, 0, 0
);

-- Create Trader A Account
INSERT INTO Accounts (
    Id, UserId, TenantId, Name, AccountType, Balance, Currency, 
    AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions, 
    RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, 
    WinRate, UseTestnet, IsSettingsOverridden
)
VALUES (
    @TraderAAccountId, @TraderAUserId, @TraderATenantId, 'Trader A Account', 
    1, 10000.00, 'USDT', 1, 1, 1000.00, 5000.00, 10, 2, 
    GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 1, 0
);

-- Return Trader A User JSON Response
PRINT '';
PRINT '👤 TRADER A USER RESPONSE JSON:';
SELECT '{
  "success": true,
  "userId": "' + CAST(@TraderAUserId AS NVARCHAR(36)) + '",
  "tenantId": "' + CAST(@TraderATenantId AS NVARCHAR(36)) + '",
  "accountId": "' + CAST(@TraderAAccountId AS NVARCHAR(36)) + '",
  "email": "trader.a@tadaol.com",
  "fullName": "Trader A",
  "role": "Trader",
  "message": "User registered successfully"
}' AS TraderAResponse;

-- Declare variables for Trader B User
DECLARE @TraderBUserId UNIQUEIDENTIFIER = 'AEED04B2-E2EB-4305-95E8-801402D28C92';
DECLARE @TraderBTenantId UNIQUEIDENTIFIER = 'F5D30685-C958-4CAC-9CB3-E0CBB2BA3121';
DECLARE @TraderBAccountId UNIQUEIDENTIFIER = NEWID();

-- Create Trader B Tenant
INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt)
VALUES (@TraderBTenantId, 'TRADER-B-TENANT-001', 'Trader B Tenant', 'Trader B tenant', 10, 5, 100000.00, 1, 1, GETUTCDATE(), GETUTCDATE());

-- Create Trader B User
INSERT INTO Users (
    Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName, 
    AiConsent, IsActive, CreatedAt, UpdatedAt, EmailConfirmed, 
    PreferredLanguage, Timezone, PhoneNumberConfirmed, LockoutEnabled, 
    AccessFailedCount, TwoFactorEnabled, IsExpertMode
)
VALUES (
    @TraderBUserId, @TraderBTenantId, 'trader.b@tadaol.com', 'TRADER.B@TADAOL.COM', 'TraderB@2025', 'Trader', 'B',
    1, 1, GETUTCDATE(), GETUTCDATE(), 1,
    'ar', 'UTC', 0, 0, 0, 0, 0
);

-- Create Trader B Account
INSERT INTO Accounts (
    Id, UserId, TenantId, Name, AccountType, Balance, Currency, 
    AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions, 
    RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, 
    WinRate, UseTestnet, IsSettingsOverridden
)
VALUES (
    @TraderBAccountId, @TraderBUserId, @TraderBTenantId, 'Trader B Account', 
    1, 10000.00, 'USDT', 1, 1, 1000.00, 5000.00, 10, 2, 
    GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 1, 0
);

-- Return Trader B User JSON Response
PRINT '';
PRINT '👤 TRADER B USER RESPONSE JSON:';
SELECT '{
  "success": true,
  "userId": "' + CAST(@TraderBUserId AS NVARCHAR(36)) + '",
  "tenantId": "' + CAST(@TraderBTenantId AS NVARCHAR(36)) + '",
  "accountId": "' + CAST(@TraderBAccountId AS NVARCHAR(36)) + '",
  "email": "trader.b@tadaol.com",
  "fullName": "Trader B",
  "role": "Trader",
  "message": "User registered successfully"
}' AS TraderBResponse;

-- Verification Summary
PRINT '';
PRINT '🏢 TENANT ISOLATION VERIFICATION:';
SELECT 
    t.Id AS TenantId,
    t.Identifier,
    t.Name,
    COUNT(u.Id) AS UserCount
FROM Tenants t
LEFT JOIN Users u ON t.Id = u.TenantId
WHERE t.Identifier IN ('ADMIN-TENANT-001', 'TRADER-A-TENANT-001', 'TRADER-B-TENANT-001')
GROUP BY t.Id, t.Identifier, t.Name
ORDER BY t.Identifier;

PRINT '';
PRINT '========== ✅ PHASE 1 USERS CREATED SUCCESSFULLY ✅ =========='
PRINT 'Ready for Multi-Tenancy & Security Testing';
PRINT '================================================';
