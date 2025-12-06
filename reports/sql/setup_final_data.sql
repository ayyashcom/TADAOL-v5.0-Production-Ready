-- TADAOL Platform - Final Initial Data Setup

-- Clear existing data first
DELETE FROM Accounts;
DELETE FROM Users;
DELETE FROM Tenants;
DELETE FROM SystemDefaults;

-- Insert Default Tenant with all required fields
INSERT INTO Tenants (Id, Identifier, Name, Description, AdminEmail, AdminPhone, MaxUsers, MaxAccountsPerUser, SubscriptionPlan, MaxTotalBalance, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'default-tenant', 'Default Tenant', 'Default tenant for TADAOL Platform', 'admin@tadaol.com', '+1234567890', 1000, 10, 'Premium', 1000000.00, 1, GETDATE(), GETDATE());

-- Insert Default Admin User with all required fields
DECLARE @TenantId UNIQUEIDENTIFIER;
SET @TenantId = (SELECT Id FROM Tenants WHERE Identifier = 'default-tenant');

INSERT INTO Users (Id, TenantId, Email, PasswordHash, FirstName, LastName, PhoneNumber, PreferredLanguage, Timezone, AiConsent, IsActive, Role, CreatedAt, UpdatedAt) VALUES 
(NEWID(), @TenantId, 'admin@tadaol.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Administrator', '+1234567890', 'en', 'UTC', 1, 1, 'Admin', GETDATE(), GETDATE());

-- Insert Default Account for Admin User
DECLARE @UserId UNIQUEIDENTIFIER;
SET @UserId = (SELECT Id FROM Users WHERE Email = 'admin@tadaol.com');

INSERT INTO Accounts (Id, TenantId, UserId, Name, AccountType, Balance, Currency, DailyLossLimit, TotalProfitLoss, WinRate, MaxPositionSize, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), @TenantId, @UserId, 'Default Trading Account', 'TRADING', 10000.00, 'USD', 1000.00, 0.00, 0.0000, 5000.00, 1, GETDATE(), GETDATE());

-- Insert Basic System Settings with all required fields
INSERT INTO SystemDefaults (Id, SettingKey, SettingValue, SettingType, Category, IsCritical, IsEncrypted, Description, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'SystemName', 'TADAOL Trading Platform', 'String', 'System', 1, 0, 'System name displayed in UI', GETDATE(), GETDATE()),
(NEWID(), 'DefaultCurrency', 'USD', 'String', 'System', 1, 0, 'Default currency for the platform', GETDATE(), GETDATE()),
(NEWID(), 'JwtExpirationHours', '24', 'Integer', 'Security', 1, 0, 'JWT token expiration in hours', GETDATE(), GETDATE());

-- Verify data insertion
PRINT '=== Data Verification ===';
PRINT 'Tenants: ' + CAST((SELECT COUNT(*) FROM Tenants) AS VARCHAR);
PRINT 'Users: ' + CAST((SELECT COUNT(*) FROM Users) AS VARCHAR);
PRINT 'Accounts: ' + CAST((SELECT COUNT(*) FROM Accounts) AS VARCHAR);
PRINT 'System Defaults: ' + CAST((SELECT COUNT(*) FROM SystemDefaults) AS VARCHAR);

PRINT 'Final initial data setup completed successfully';
PRINT 'Admin User: admin@tadaol.com / password';
PRINT 'Default Account Balance: $10,000 USD';
PRINT 'Tenant: default-tenant';
