-- Perfect Database Setup for TADAOL Trading Platform
-- Based on actual table structure
-- Database: tadaol_db
-- Server: localhost\SQLEXPRESS

PRINT 'Starting perfect database setup...';
PRINT 'Current timestamp: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Step 1: Insert Trading Levels (using correct schema)
PRINT 'Step 1: Inserting Trading Levels...';
IF NOT EXISTS (SELECT 1 FROM TradingLevels WHERE Id = '00000000-0000-0000-0000-000000000001')
BEGIN
    INSERT INTO TradingLevels (
        Id, LevelName, LevelNumber, MinimumPositionSize, MaximumPositionSize, 
        MaximumLeverage, RiskPercentage, RiskLevel, LevelDescription, 
        FiltersJson, IsActive, CreatedAt, UpdatedAt
    )
    VALUES 
    ('00000000-0000-0000-0000-000000000001', 'Beginner', 1, 100.00000000, 1000.00000000, 10.00000000, 0.0500, 'Low', 'New trader with limited experience', '{}', 1, GETUTCDATE(), GETUTCDATE()),
    ('00000000-0000-0000-0000-000000000002', 'Intermediate', 2, 500.00000000, 5000.00000000, 20.00000000, 0.0300, 'Medium', 'Trader with moderate experience', '{}', 1, GETUTCDATE(), GETUTCDATE()),
    ('00000000-0000-0000-0000-000000000003', 'Advanced', 3, 1000.00000000, 10000.00000000, 50.00000000, 0.0200, 'High', 'Experienced trader with proven track record', '{}', 1, GETUTCDATE(), GETUTCDATE()),
    ('00000000-0000-0000-0000-000000000004', 'Professional', 4, 5000.00000000, 50000.00000000, 100.00000000, 0.0100, 'Very High', 'Professional trader with high capital', '{}', 1, GETUTCDATE(), GETUTCDATE());
    PRINT 'Trading Levels inserted successfully.';
END
ELSE
BEGIN
    PRINT 'Trading Levels already exist.';
END

-- Step 2: Insert Admin User (using correct schema)
PRINT 'Step 2: Inserting Admin User...';
DECLARE @TenantId UNIQUEIDENTIFIER;
DECLARE @AdminUserId UNIQUEIDENTIFIER;

-- Get the existing tenant ID
SELECT @TenantId = Id FROM Tenants WHERE Identifier = 'default-tenant';

IF @TenantId IS NULL
BEGIN
    PRINT 'ERROR: Default tenant not found!';
    RETURN;
END

-- Check if admin user already exists
IF NOT EXISTS (SELECT 1 FROM Users WHERE Email = 'admin@tadaol.com')
BEGIN
    SET @AdminUserId = '11111111-1111-1111-1111-111111111111';
    
    INSERT INTO Users (
        Id, TenantId, Email, PasswordHash, FirstName, LastName, Role, 
        AiConsent, IsActive, CreatedAt, UpdatedAt, EmailVerified, 
        PreferredLanguage, IsExpertMode, TradingLevelId
    )
    VALUES (
        @AdminUserId, @TenantId, 'admin@tadaol.com', 
        '$2a$10$YourHashedPasswordHere', 'Admin', 'User', 'SuperAdmin', 1, 1,
        GETUTCDATE(), GETUTCDATE(), 1, 'en', 0, 
        '00000000-0000-0000-0000-000000000001'
    );
    PRINT 'Admin user inserted successfully.';
END
ELSE
BEGIN
    SELECT @AdminUserId = Id FROM Users WHERE Email = 'admin@tadaol.com';
    PRINT 'Admin user already exists.';
END

-- Step 3: Insert Demo Account (using correct schema)
PRINT 'Step 3: Inserting Demo Account...';
DECLARE @AccountId UNIQUEIDENTIFIER;

IF NOT EXISTS (SELECT 1 FROM Accounts WHERE Name = 'Demo Trading Account')
BEGIN
    SET @AccountId = '44444444-4444-4444-4444-444444444444';
    
    INSERT INTO Accounts (
        Id, UserId, TenantId, Name, AccountType, Currency, Balance, 
        DailyLossLimit, AiConsent, IsActive, MaxPositionSize, 
        MaxOpenPositions, RiskLevel, CreatedAt, UpdatedAt
    )
    VALUES (
        @AccountId, @AdminUserId, @TenantId, 'Demo Trading Account', 'Demo', 'USD', 
        10000.00000000, 500.00000000, 1, 1000.00000000, 10, 'Medium',
        GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Demo account inserted successfully.';
END
ELSE
BEGIN
    SELECT @AccountId = Id FROM Accounts WHERE Name = 'Demo Trading Account';
    PRINT 'Demo account already exists.';
END

-- Step 4: Insert Strategy Settings (using correct schema)
PRINT 'Step 4: Inserting Strategy Settings...';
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
    PRINT 'Strategy Settings inserted successfully.';
END

-- Step 5: Insert Indicator Settings (using correct schema)
PRINT 'Step 5: Inserting Indicator Settings...';
IF NOT EXISTS (SELECT 1 FROM IndicatorSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO IndicatorSettings (
        Id, UserId, AccountId, AtrPeriod, RsiPeriod, RsiOverbought, 
        RsiOversold, IsExpertMode, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 14, 14, 70, 30, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Indicator Settings inserted successfully.';
END

-- Step 6: Insert Pair Selection Settings (using correct schema)
PRINT 'Step 6: Inserting Pair Selection Settings...';
IF NOT EXISTS (SELECT 1 FROM PairSelectionSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO PairSelectionSettings (
        Id, UserId, AccountId, Enabled, AnalysisTimeframe, AnalysisPeriod, 
        NumPairsToSelect, MinAtrPercentage, CacheDurationMinutes, 
        IsExpertMode, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 1, '1h', 24, 10, 0.0200, 60, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Pair Selection Settings inserted successfully.';
END

-- Step 7: Insert Data Provider Settings (using correct schema)
PRINT 'Step 7: Inserting Data Provider Settings...';
IF NOT EXISTS (SELECT 1 FROM DataProviderSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO DataProviderSettings (
        Id, UserId, AccountId, CacheDurationSeconds, IsExpertMode, 
        CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 300, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Data Provider Settings inserted successfully.';
END

-- Step 8: Insert News Detector Settings (using correct schema)
PRINT 'Step 8: Inserting News Detector Settings...';
IF NOT EXISTS (SELECT 1 FROM NewsDetectorSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO NewsDetectorSettings (
        Id, UserId, AccountId, Enabled, HaltBeforeMinutes, HaltAfterMinutes, 
        IsExpertMode, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 1, 5, 55, 0, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'News Detector Settings inserted successfully.';
END

-- Step 9: Insert Default Strategies (using correct schema)
PRINT 'Step 9: Inserting Default Strategies...';
IF NOT EXISTS (SELECT 1 FROM Strategies WHERE ClassName = 'SimpleMovingAverageStrategy')
BEGIN
    INSERT INTO Strategies (
        Id, Name, Description, ClassName, Type, IsActive, MinBalance, 
        MaxRiskPerTrade, CreatedAt, UpdatedAt
    )
    VALUES 
    (NEWID(), 'Simple Moving Average', 'Basic SMA crossover strategy', 'SimpleMovingAverageStrategy', 1, 1, 1000.00000000, 2.00000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'RSI Mean Reversion', 'RSI-based mean reversion strategy', 'RsiMeanReversionStrategy', 2, 1, 500.00000000, 1.50000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'MACD Momentum', 'MACD momentum following strategy', 'MacdMomentumStrategy', 3, 1, 2000.00000000, 3.00000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'Bollinger Bands', 'Bollinger bands breakout strategy', 'BollingerBandsStrategy', 4, 1, 1500.00000000, 2.50000000, GETUTCDATE(), GETUTCDATE());
    PRINT 'Default strategies inserted successfully.';
END

-- Final Verification
PRINT 'Step 10: Final Verification...';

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
    'PairSelectionSettings' as TableName, COUNT(*) as [RowCount] 
FROM PairSelectionSettings
UNION ALL
SELECT 
    'DataProviderSettings' as TableName, COUNT(*) as [RowCount] 
FROM DataProviderSettings
UNION ALL
SELECT 
    'NewsDetectorSettings' as TableName, COUNT(*) as [RowCount] 
FROM NewsDetectorSettings
UNION ALL
SELECT 
    'SystemDefaults' as TableName, COUNT(*) as [RowCount] 
FROM SystemDefaults
ORDER BY TableName;

PRINT 'Perfect database setup finished successfully!';
PRINT 'Setup completed at: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Display admin credentials for testing
PRINT '=== ADMIN CREDENTIALS FOR TESTING ===';
PRINT 'Email: admin@tadaol.com';
PRINT 'Password: [Check User creation in application]';
PRINT '====================================';
