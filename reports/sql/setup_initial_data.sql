-- TADAOL Platform - Initial Data Setup

-- Insert System Defaults
INSERT INTO SystemDefaults (Id, SettingKey, SettingValue, SettingType, Description, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'SystemName', 'TADAOL Trading Platform', 'String', 'System name displayed in UI', GETDATE(), GETDATE()),
(NEWID(), 'DefaultCurrency', 'USD', 'String', 'Default currency for the platform', GETDATE(), GETDATE());

-- Insert Default Tenant
INSERT INTO Tenants (Id, Identifier, Name, Description, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'default-tenant', 'Default Tenant', 'Default tenant for TADAOL Platform', 1, GETDATE(), GETDATE());

-- Insert Default Admin User (Password: password)
DECLARE @TenantId UNIQUEIDENTIFIER;
DECLARE @UserId UNIQUEIDENTIFIER;

SET @TenantId = (SELECT Id FROM Tenants WHERE Name = 'Default Tenant');
SET @UserId = NEWID();

INSERT INTO Users (Id, Email, PasswordHash, FirstName, LastName, IsActive, Role, TenantId, CreatedAt, UpdatedAt) VALUES 
(@UserId, 'admin@tadaol.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System', 'Administrator', 1, 'Admin', @TenantId, GETDATE(), GETDATE());

-- Insert Default Account for Admin User
INSERT INTO Accounts (Id, UserId, TenantId, Name, AccountType, Balance, Currency, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), @UserId, @TenantId, 'Default Trading Account', 'TRADING', 10000.00, 'USD', 1, GETDATE(), GETDATE());

-- Insert Sample Strategies
INSERT INTO Strategies (Id, Name, Description, ClassName, IsActive, CreatedAt, UpdatedAt) VALUES 
(NEWID(), 'Moving Average Crossover', 'Classic MA crossover strategy', 'MovingAverageCrossover', 1, GETDATE(), GETDATE()),
(NEWID(), 'RSI Mean Reversion', 'RSI-based mean reversion strategy', 'RSIMeanReversion', 1, GETDATE(), GETDATE());

PRINT 'Initial data setup completed successfully';
PRINT 'Admin User: admin@tadaol.com / password';
PRINT 'Default Account Balance: $10,000 USD';
