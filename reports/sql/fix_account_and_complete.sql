-- Fix Account creation and complete remaining data
-- Database: tadaol_db
-- Server: localhost\SQLEXPRESS

PRINT 'Fixing Account creation and completing remaining data...';
PRINT 'Current timestamp: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Get admin user ID
DECLARE @AdminUserId UNIQUEIDENTIFIER;
SELECT @AdminUserId = Id FROM Users WHERE Email = 'admin@tadaol.com';

-- Get tenant ID
DECLARE @TenantId UNIQUEIDENTIFIER;
SELECT @TenantId = Id FROM Tenants WHERE Identifier = 'default-tenant';

PRINT 'AdminUserId: ' + CONVERT(varchar, @AdminUserId);
PRINT 'TenantId: ' + CONVERT(varchar, @TenantId);

-- Step 1: Create Demo Account with all required fields
PRINT 'Step 1: Creating Demo Account with all required fields...';
IF NOT EXISTS (SELECT 1 FROM Accounts WHERE Name = 'Demo Trading Account')
BEGIN
    INSERT INTO Accounts (
        Id, UserId, TenantId, Name, AccountType, Currency, Balance, 
        DailyLossLimit, AiConsent, IsActive, MaxPositionSize, 
        MaxOpenPositions, RiskLevel, CreatedAt, UpdatedAt,
        TotalProfitLoss, TotalTrades, WinRate
    )
    VALUES (
        '44444444-4444-4444-4444-444444444444', @AdminUserId, @TenantId, 'Demo Trading Account', 'Demo', 'USD', 
        10000.00000000, 500.00000000, 1, 1, 1000.00000000, 10, 'Medium',
        GETUTCDATE(), GETUTCDATE(), 0.00000000, 0, 0.00000
    );
    PRINT 'Demo account created successfully.';
END
ELSE
BEGIN
    PRINT 'Demo account already exists.';
END

-- Get account ID
DECLARE @AccountId UNIQUEIDENTIFIER;
SELECT @AccountId = Id FROM Accounts WHERE Name = 'Demo Trading Account';
PRINT 'AccountId: ' + CONVERT(varchar, @AccountId);

-- Step 2: Create Strategy Settings
PRINT 'Step 2: Creating Strategy Settings...';
IF NOT EXISTS (SELECT 1 FROM StrategySettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO StrategySettings (
        Id, UserId, AccountId, ClassName, Name, RequiredDataPoints, 
        Timeframe, EmaShortPeriod, EmaLongPeriod, IsExpertMode, 
        CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 'DefaultStrategy', 'Default Trading Strategy', 
        100, '1h', 12, 26, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Strategy Settings created successfully.';
END

-- Step 3: Create Indicator Settings
PRINT 'Step 3: Creating Indicator Settings...';
IF NOT EXISTS (SELECT 1 FROM IndicatorSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO IndicatorSettings (
        Id, UserId, AccountId, AtrPeriod, RsiPeriod, RsiOverbought, 
        RsiOversold, IsExpertMode, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 14, 14, 70, 30, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Indicator Settings created successfully.';
END

-- Step 4: Add more Trading Levels
PRINT 'Step 4: Adding more Trading Levels...';
IF NOT EXISTS (SELECT 1 FROM TradingLevels WHERE Id = '00000000-0000-0000-0000-000000000003')
BEGIN
    INSERT INTO TradingLevels (Id, LevelName, LevelNumber, MinimumPositionSize, MaximumPositionSize, MaximumLeverage, RiskPercentage, RiskLevel, LevelDescription, FiltersJson, IsActive, CreatedAt, UpdatedAt)
    VALUES ('00000000-0000-0000-0000-000000000003', 'Advanced', 3, 1000.00000000, 10000.00000000, 50.00000000, 0.0200, 'High', 'Experienced trader with proven track record', '{}', 1, GETUTCDATE(), GETUTCDATE());
    PRINT 'Advanced level inserted successfully.';
END

IF NOT EXISTS (SELECT 1 FROM TradingLevels WHERE Id = '00000000-0000-0000-0000-000000000004')
BEGIN
    INSERT INTO TradingLevels (Id, LevelName, LevelNumber, MinimumPositionSize, MaximumPositionSize, MaximumLeverage, RiskPercentage, RiskLevel, LevelDescription, FiltersJson, IsActive, CreatedAt, UpdatedAt)
    VALUES ('00000000-0000-0000-0000-000000000004', 'Professional', 4, 5000.00000000, 50000.00000000, 100.00000000, 0.0100, 'Very High', 'Professional trader with high capital', '{}', 1, GETUTCDATE(), GETUTCDATE());
    PRINT 'Professional level inserted successfully.';
END

-- Step 5: Add more Strategies
PRINT 'Step 5: Adding more Strategies...';
IF NOT EXISTS (SELECT 1 FROM Strategies WHERE ClassName = 'MacdMomentumStrategy')
BEGIN
    INSERT INTO Strategies (Id, Name, Description, ClassName, Type, IsActive, MinBalance, MaxRiskPerTrade, CreatedAt, UpdatedAt)
    VALUES (NEWID(), 'MACD Momentum', 'MACD momentum following strategy', 'MacdMomentumStrategy', 3, 1, 2000.00000000, 3.00000000, GETUTCDATE(), GETUTCDATE());
    PRINT 'MACD Strategy inserted successfully.';
END

IF NOT EXISTS (SELECT 1 FROM Strategies WHERE ClassName = 'BollingerBandsStrategy')
BEGIN
    INSERT INTO Strategies (Id, Name, Description, ClassName, Type, IsActive, MinBalance, MaxRiskPerTrade, CreatedAt, UpdatedAt)
    VALUES (NEWID(), 'Bollinger Bands', 'Bollinger bands breakout strategy', 'BollingerBandsStrategy', 4, 1, 1500.00000000, 2.50000000, GETUTCDATE(), GETUTCDATE());
    PRINT 'Bollinger Bands Strategy inserted successfully.';
END

-- Final Verification
PRINT 'Step 6: Final Verification...';
SELECT 
    'Tenants' as TableName, COUNT(*) as [RowCount] 
FROM Tenants
UNION ALL
SELECT 
    'Users' as TableName, COUNT(*) as [RowCount] 
FROM Users
UNION ALL
SELECT 
    'Accounts' as TableName, COUNT(*) as [RowCount] 
FROM Accounts
UNION ALL
SELECT 
    'TradingLevels' as TableName, COUNT(*) as [RowCount] 
FROM TradingLevels
UNION ALL
SELECT 
    'Strategies' as TableName, COUNT(*) as [RowCount] 
FROM Strategies
UNION ALL
SELECT 
    'StrategySettings' as TableName, COUNT(*) as [RowCount] 
FROM StrategySettings
UNION ALL
SELECT 
    'IndicatorSettings' as TableName, COUNT(*) as [RowCount] 
FROM IndicatorSettings
UNION ALL
SELECT 
    'SystemDefaults' as TableName, COUNT(*) as [RowCount] 
FROM SystemDefaults
ORDER BY TableName;

PRINT 'Account fix and completion finished successfully!';
PRINT 'Setup completed at: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Display admin credentials for testing
PRINT '=== ADMIN CREDENTIALS FOR TESTING ===';
PRINT 'Email: admin@tadaol.com';
PRINT 'Password: [Check User creation in application]';
PRINT '====================================';
