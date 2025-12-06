-- TADAOL Platform - Simple Initial Data Setup

-- Clear existing data first
DELETE FROM Accounts;
DELETE FROM Users;
DELETE FROM Tenants;
DELETE FROM SystemDefaults;

-- Insert Default Tenant
DECLARE @TenantId UNIQUEIDENTIFIER;
SET @TenantId = NEWID();

INSERT INTO Tenants (Id, Identifier, Name, Description, AdminEmail, AdminPhone, MaxUsers, MaxAccountsPerUser, SubscriptionPlan, MaxTotalBalance, IsActive, CreatedAt, UpdatedAt) VALUES 
(@TenantId, 'default-tenant', 'Default Tenant', 'Default tenant for TADAOL Platform', 'admin@tadaol.com', '+1234567890', 1000, 10, 'Premium', 1000000.00, 1, GETDATE(), GETDATE());

-- Insert Default Admin User
DECLARE @UserId UNIQUEIDENTIFIER;
SET @UserId = NEWID();

INSERT INTO Users (Id, TenantId, Email, PasswordHash, FirstName, LastName, PhoneNumber, PreferredLanguage, Timezone, EmailVerified, AiConsent, IsActive, Role, CreatedAt, UpdatedAt) VALUES 
(@UserId, @TenantId, 'admin@tadaol.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Administrator', '+1234567890', 'en', 'UTC', 1, 1, 1, 'Admin', GETDATE(), GETDATE());

-- Insert Default Account for Admin User
DECLARE @AccountId UNIQUEIDENTIFIER;
SET @AccountId = NEWID();

INSERT INTO Accounts (Id, TenantId, UserId, Name, AccountType, Balance, Currency, DailyLossLimit, TotalProfitLoss, WinRate, MaxPositionSize, IsActive, CreatedAt, UpdatedAt) VALUES 
(@AccountId, @TenantId, @UserId, 'Default Trading Account', 'TRADING', 10000.00, 'USD', 1000.00, 0.00, 0.0000, 5000.00, 1, GETDATE(), GETDATE());

-- Insert Basic System Settings
INSERT INTO SystemDefaults (Id, SettingKey, SettingValue, SettingType, Category, IsCritical, IsEncrypted, Description, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'SystemName', 'TADAOL Trading Platform', 'String', 'System', 1, 0, 'System name displayed in UI', GETDATE(), GETDATE()),
(NEWID(), 'DefaultCurrency', 'USD', 'String', 'System', 1, 0, 'Default currency for the platform', GETDATE(), GETDATE()),
(NEWID(), 'JwtExpirationHours', '24', 'Integer', 'Security', 1, 0, 'JWT token expiration in hours', GETDATE(), GETDATE());

PRINT 'Simple initial data setup completed successfully';
PRINT 'Admin User: admin@tadaol.com / password';
PRINT 'Default Account Balance: $10,000 USD';
PRINT 'Tenant: default-tenant';
PRINT 'Tenant ID: ' + CAST(@TenantId AS VARCHAR(36));
PRINT 'User ID: ' + CAST(@UserId AS VARCHAR(36));
PRINT 'Account ID: ' + CAST(@AccountId AS VARCHAR(36));
