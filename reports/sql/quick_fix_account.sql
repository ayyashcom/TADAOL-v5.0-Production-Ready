-- Quick fix for Account creation with all required fields
INSERT INTO Accounts (Id, UserId, TenantId, Name, AccountType, Currency, Balance, DailyLossLimit, AiConsent, IsActive, MaxPositionSize, MaxOpenPositions, RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, WinRate, UseTestnet)
SELECT '44444444-4444-4444-4444-444444444444', Id, (SELECT Id FROM Tenants WHERE Identifier = 'default-tenant'), 'Demo Trading Account', 'Demo', 'USD', 10000.00, 500.00, 1, 1, 1000.00, 10, 'Medium', GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.00000, 1
FROM Users WHERE Email = 'admin@tadaol.com';
