-- ==========================================
-- Phase 1 Security Test Users Creation
-- Creates 3 separate accounts for multi-tenancy testing
-- ==========================================

USE tadaol_db;
GO

-- Clean up existing test users if they exist
DELETE FROM Accounts WHERE UserId IN (SELECT Id FROM Users WHERE Email IN ('admin@tadaol.com', 'trader.a@tadaol.com', 'trader.b@tadaol.com'));
DELETE FROM Users WHERE Email IN ('admin@tadaol.com', 'trader.a@tadaol.com', 'trader.b@tadaol.com');
-- Clean up existing tenants with same identifiers
DELETE FROM Tenants WHERE Identifier IN ('ADMIN-TENANT-001', 'TRADER-A-TENANT-001', 'TRADER-B-TENANT-001');

-- Create separate Tenants for each user
DECLARE @AdminTenantId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderATenantId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderBTenantId UNIQUEIDENTIFIER = NEWID();

-- Insert Tenants
INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt)
VALUES 
    (@AdminTenantId, 'ADMIN-TENANT-001', 'Admin Tenant', 'Admin user tenant', 100, 10, 1000000.00, 1, 0, GETUTCDATE(), GETUTCDATE()),
    (@TraderATenantId, 'TRADER-A-TENANT-001', 'Trader A Tenant', 'Trader A tenant', 10, 5, 100000.00, 1, 1, GETUTCDATE(), GETUTCDATE()),
    (@TraderBTenantId, 'TRADER-B-TENANT-001', 'Trader B Tenant', 'Trader B tenant', 10, 5, 100000.00, 1, 1, GETUTCDATE(), GETUTCDATE());

PRINT '✅ Tenants created with separate IDs';

-- Create Users with separate TenantIds
DECLARE @AdminUserId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderAUserId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderBUserId UNIQUEIDENTIFIER = NEWID();

-- Simple password hashes for testing (Admin@2025, TraderA@2025, TraderB@2025)
-- These are basic hashes - in production use proper hashing
INSERT INTO Users (Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName, AiConsent, IsActive, CreatedAt, UpdatedAt, EmailConfirmed, PreferredLanguage, Timezone, PhoneNumberConfirmed, LockoutEnabled, AccessFailedCount, TwoFactorEnabled, IsExpertMode)
VALUES 
    (@AdminUserId, @AdminTenantId, 'admin@tadaol.com', 'ADMIN@TADAOL.COM', 'Admin@2025', 'Admin', 'User', 1, 1, GETUTCDATE(), GETUTCDATE(), 1, 'ar', 'UTC', 0, 0, 0, 0, 0),
    (@TraderAUserId, @TraderATenantId, 'trader.a@tadaol.com', 'TRADER.A@TADAOL.COM', 'TraderA@2025', 'Trader', 'A', 1, 1, GETUTCDATE(), GETUTCDATE(), 1, 'ar', 'UTC', 0, 0, 0, 0, 0),
    (@TraderBUserId, @TraderBTenantId, 'trader.b@tadaol.com', 'TRADER.B@TADAOL.COM', 'TraderB@2025', 'Trader', 'B', 1, 1, GETUTCDATE(), GETUTCDATE(), 1, 'ar', 'UTC', 0, 0, 0, 0, 0);

PRINT '✅ Users created with separate TenantIds';

-- Create Accounts for each user
DECLARE @AdminAccountId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderAAccountId UNIQUEIDENTIFIER = NEWID();
DECLARE @TraderBAccountId UNIQUEIDENTIFIER = NEWID();

INSERT INTO Accounts (Id, UserId, TenantId, Name, AccountType, Balance, Currency, AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions, RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, WinRate, UseTestnet, IsSettingsOverridden)
VALUES 
    (@AdminAccountId, @AdminUserId, @AdminTenantId, 'Admin Account', 0, 50000.00, 'USDT', 1, 1, 5000.00, 25000.00, 20, 1, GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 0, 0),
    (@TraderAAccountId, @TraderAUserId, @TraderATenantId, 'Trader A Account', 1, 10000.00, 'USDT', 1, 1, 1000.00, 5000.00, 10, 2, GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 1, 0),
    (@TraderBAccountId, @TraderBUserId, @TraderBTenantId, 'Trader B Account', 1, 10000.00, 'USDT', 1, 1, 1000.00, 5000.00, 10, 2, GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 1, 0);

PRINT '✅ Accounts created for each user';

-- Verification Results
PRINT '';
PRINT '================================================';
PRINT '📊 PHASE 1 USER CREATION RESULTS:';
PRINT '================================================';

PRINT '';
PRINT '👤 ADMIN USER:';
SELECT 
    u.Id AS UserId,
    u.TenantId,
    u.Email,
    u.FirstName + ' ' + u.LastName AS FullName,
    'Admin' AS Role,
    CASE WHEN u.AiConsent = 1 THEN 'Yes ✅' ELSE 'No ❌' END AS AiConsent
FROM Users u WHERE u.Email = 'admin@tadaol.com';

PRINT '';
PRINT '👤 TRADER A USER:';
SELECT 
    u.Id AS UserId,
    u.TenantId,
    u.Email,
    u.FirstName + ' ' + u.LastName AS FullName,
    'Trader' AS Role,
    CASE WHEN u.AiConsent = 1 THEN 'Yes ✅' ELSE 'No ❌' END AS AiConsent
FROM Users u WHERE u.Email = 'trader.a@tadaol.com';

PRINT '';
PRINT '👤 TRADER B USER:';
SELECT 
    u.Id AS UserId,
    u.TenantId,
    u.Email,
    u.FirstName + ' ' + u.LastName AS FullName,
    'Trader' AS Role,
    CASE WHEN u.AiConsent = 1 THEN 'Yes ✅' ELSE 'No ❌' END AS AiConsent
FROM Users u WHERE u.Email = 'trader.b@tadaol.com';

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
PRINT '========== ✅ PHASE 1 USERS CREATED SUCCESSFULLY ✅ ==========';
PRINT 'Ready for Multi-Tenancy & Security Testing';
PRINT '================================================';
