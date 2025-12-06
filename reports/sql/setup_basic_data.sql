-- TADAOL Platform - Basic Initial Data Setup

-- Insert Default Tenant with required fields
INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, SubscriptionPlan, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'default-tenant', 'Default Tenant', 'Default tenant for TADAOL Platform', 1000, 'Premium', 1, GETDATE(), GETDATE());

-- Insert Default Admin User (Password: password)
DECLARE @TenantId UNIQUEIDENTIFIER;
SET @TenantId = (SELECT Id FROM Tenants WHERE Identifier = 'default-tenant');

INSERT INTO Users (Id, Email, PasswordHash, FirstName, LastName, IsActive, Role, TenantId, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'admin@tadaol.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Administrator', 1, 'Admin', @TenantId, GETDATE(), GETDATE());

-- Insert Default Account for Admin User
DECLARE @UserId UNIQUEIDENTIFIER;
SET @UserId = (SELECT Id FROM Users WHERE Email = 'admin@tadaol.com');

INSERT INTO Accounts (Id, UserId, TenantId, Name, AccountType, Balance, Currency, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), @UserId, @TenantId, 'Default Trading Account', 'TRADING', 10000.00, 'USD', 1, GETDATE(), GETDATE());

-- Insert Basic System Settings with required fields
INSERT INTO SystemDefaults (Id, SettingKey, SettingValue, SettingType, Category, Description, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'SystemName', 'TADAOL Trading Platform', 'String', 'System', 'System name displayed in UI', GETDATE(), GETDATE()),
(NEWID(), 'DefaultCurrency', 'USD', 'String', 'System', 'Default currency for the platform', GETDATE(), GETDATE());

PRINT 'Basic initial data setup completed successfully';
PRINT 'Admin User: admin@tadaol.com / password';
PRINT 'Default Account Balance: $10,000 USD';
