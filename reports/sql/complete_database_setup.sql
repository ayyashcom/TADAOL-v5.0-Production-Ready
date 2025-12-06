-- Complete Database Setup for TADAOL Trading Platform
-- This script completes all missing data in the database
-- Database: tadaol_db
-- Server: localhost\SQLEXPRESS

PRINT 'Starting complete database setup...';
PRINT 'Current timestamp: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Step 1: Insert Trading Levels
PRINT 'Step 1: Inserting Trading Levels...';
IF NOT EXISTS (SELECT 1 FROM TradingLevels WHERE Id = 1)
BEGIN
    INSERT INTO TradingLevels (Id, LevelNumber, LevelName, LevelDescription, MinimumBalance, MaximumLeverage, MaximumPositionSize, IsActive, CreatedAt, UpdatedAt)
    VALUES 
    (1, 1, 'Beginner', 'New trader with limited experience', 1000.00000000, 10.00000000, 1000.00000000, 1, GETUTCDATE(), GETUTCDATE()),
    (2, 2, 'Intermediate', 'Trader with moderate experience', 5000.00000000, 20.00000000, 5000.00000000, 1, GETUTCDATE(), GETUTCDATE()),
    (3, 3, 'Advanced', 'Experienced trader with proven track record', 10000.00000000, 50.00000000, 10000.00000000, 1, GETUTCDATE(), GETUTCDATE()),
    (4, 4, 'Professional', 'Professional trader with high capital', 50000.00000000, 100.00000000, 50000.00000000, 1, GETUTCDATE(), GETUTCDATE());
    PRINT 'Trading Levels inserted successfully.';
END
ELSE
BEGIN
    PRINT 'Trading Levels already exist.';
END

-- Step 2: Insert Admin User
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
        Id, TenantId, Email, PasswordHash, FirstName, LastName, Role, IsActive, 
        EmailVerified, IsExpertMode, AiConsent, PreferredLanguage, 
        CreatedAt, UpdatedAt, EmailVerificationToken, TradingLevelId
    )
    VALUES (
        @AdminUserId, @TenantId, 'admin@tadaol.com', 
        '$2a$10$YourHashedPasswordHere', 'Admin', 'User', 'SuperAdmin', 1,
        1, 1, 1, 'en',
        GETUTCDATE(), GETUTCDATE(), 'verified', 1
    );
    PRINT 'Admin user inserted successfully.';
END
ELSE
BEGIN
    SELECT @AdminUserId = Id FROM Users WHERE Email = 'admin@tadaol.com';
    PRINT 'Admin user already exists.';
END

-- Step 3: Insert Demo Account
PRINT 'Step 3: Inserting Demo Account...';
DECLARE @AccountId UNIQUEIDENTIFIER;

IF NOT EXISTS (SELECT 1 FROM Accounts WHERE Name = 'Demo Trading Account')
BEGIN
    SET @AccountId = '44444444-4444-4444-4444-444444444444';
    
    INSERT INTO Accounts (
        Id, UserId, TenantId, Name, AccountType, Currency, Balance, 
        DailyLossLimit, IsActive, RiskLevel, IsAiEnabled, AiConsent,
        CreatedAt, UpdatedAt
    )
    VALUES (
        @AccountId, @AdminUserId, @TenantId, 'Demo Trading Account', 'Demo', 'USD', 
        10000.00000000, 500.00000000, 1, 'Medium', 1, 1,
        GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Demo account inserted successfully.';
END
ELSE
BEGIN
    SELECT @AccountId = Id FROM Accounts WHERE Name = 'Demo Trading Account';
    PRINT 'Demo account already exists.';
END

-- Step 4: Insert Strategy Settings
PRINT 'Step 4: Inserting Strategy Settings...';
IF NOT EXISTS (SELECT 1 FROM StrategySettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO StrategySettings (
        Id, UserId, AccountId, ClassName, Name, Description, IsActive, 
        Timeframe, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 'DefaultStrategy', 'Default Trading Strategy', 
        'Default strategy for new users', 1, '1h', GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Strategy Settings inserted successfully.';
END

-- Step 5: Insert Indicator Settings
PRINT 'Step 5: Inserting Indicator Settings...';
IF NOT EXISTS (SELECT 1 FROM IndicatorSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO IndicatorSettings (
        Id, UserId, AccountId, RsiPeriod, RsiOverbought, RsiOversold,
        MacdFast, MacdSlow, MacdSignal, MaShort, MaLong,
        BollingerPeriod, BollingerStdDev, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 14, 70, 30,
        12, 26, 9, 20, 50, 20, 2, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Indicator Settings inserted successfully.';
END

-- Step 6: Insert Pair Selection Settings
PRINT 'Step 6: Inserting Pair Selection Settings...';
IF NOT EXISTS (SELECT 1 FROM PairSelectionSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO PairSelectionSettings (
        Id, UserId, AccountId, MinVolume, MinMarketCap, MinLiquidity,
        MaxSpreadPercentage, MinAtrPercentage, BlacklistedSymbols,
        PreferredSymbols, AnalysisTimeframe, CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 1000000.00000000, 10000000.00000000, 
        500000.00000000, 0.1000, 0.0200, 'PennyStocks,BTCUSDT',
        'EURUSD,GBPUSD,USDJPY', '1h', GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Pair Selection Settings inserted successfully.';
END

-- Step 7: Insert Data Provider Settings
PRINT 'Step 7: Inserting Data Provider Settings...';
IF NOT EXISTS (SELECT 1 FROM DataProviderSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO DataProviderSettings (
        Id, UserId, AccountId, PrimaryProvider, BackupProvider,
        ApiKey, RefreshInterval, RetryAttempts, TimeoutMs,
        CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 'Binance', 'Coinbase',
        'demo-api-key', 60, 3, 5000, GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'Data Provider Settings inserted successfully.';
END

-- Step 8: Insert News Detector Settings
PRINT 'Step 8: Inserting News Detector Settings...';
IF NOT EXISTS (SELECT 1 FROM NewsDetectorSettings WHERE UserId = @AdminUserId)
BEGIN
    INSERT INTO NewsDetectorSettings (
        Id, UserId, AccountId, IsEnabled, SentimentThreshold,
        Keywords, ExcludedSources, UpdateFrequency, ConfidenceThreshold,
        CreatedAt, UpdatedAt
    )
    VALUES (
        NEWID(), @AdminUserId, @AccountId, 1, 0.7000,
        'bitcoin,cryptocurrency,trading,market', 'spam,fake', 300, 0.8000,
        GETUTCDATE(), GETUTCDATE()
    );
    PRINT 'News Detector Settings inserted successfully.';
END

-- Step 9: Insert Default Strategies
PRINT 'Step 9: Inserting Default Strategies...';
IF NOT EXISTS (SELECT 1 FROM Strategies WHERE ClassName = 'SimpleMovingAverageStrategy')
BEGIN
    INSERT INTO Strategies (
        Id, Name, Description, ClassName, IsActive, MaxRiskPerTrade, 
        MinBalance, CreatedAt, UpdatedAt
    )
    VALUES 
    (NEWID(), 'Simple Moving Average', 'Basic SMA crossover strategy', 'SimpleMovingAverageStrategy', 1, 2.00000000, 1000.00000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'RSI Mean Reversion', 'RSI-based mean reversion strategy', 'RsiMeanReversionStrategy', 1, 1.50000000, 500.00000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'MACD Momentum', 'MACD momentum following strategy', 'MacdMomentumStrategy', 1, 3.00000000, 2000.00000000, GETUTCDATE(), GETUTCDATE()),
    (NEWID(), 'Bollinger Bands', 'Bollinger bands breakout strategy', 'BollingerBandsStrategy', 1, 2.50000000, 1500.00000000, GETUTCDATE(), GETUTCDATE());
    PRINT 'Default strategies inserted successfully.';
END

-- Step 10: Insert Portfolio Strategies
PRINT 'Step 10: Inserting Portfolio Strategies...';
DECLARE @Strategy1Id UNIQUEIDENTIFIER;
DECLARE @Strategy2Id UNIQUEIDENTIFIER;

-- Get strategy IDs
SELECT TOP 1 @Strategy1Id = Id FROM Strategies WHERE ClassName = 'SimpleMovingAverageStrategy';
SELECT TOP 1 @Strategy2Id = Id FROM Strategies WHERE ClassName = 'RsiMeanReversionStrategy';

IF @Strategy1Id IS NOT NULL AND @AccountId IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM PortfolioStrategies WHERE AccountId = @AccountId AND StrategyId = @Strategy1Id)
    BEGIN
        INSERT INTO PortfolioStrategies (Id, AccountId, StrategyId, Weight, IsActive, CreatedAt, UpdatedAt)
        VALUES (NEWID(), @AccountId, @Strategy1Id, 0.60000000, 1, GETUTCDATE(), GETUTCDATE());
    END
END

IF @Strategy2Id IS NOT NULL AND @AccountId IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM PortfolioStrategies WHERE AccountId = @AccountId AND StrategyId = @Strategy2Id)
    BEGIN
        INSERT INTO PortfolioStrategies (Id, AccountId, StrategyId, Weight, IsActive, CreatedAt, UpdatedAt)
        VALUES (NEWID(), @AccountId, @Strategy2Id, 0.40000000, 1, GETUTCDATE(), GETUTCDATE());
    END
END

-- Step 11: Insert Sample Market Data
PRINT 'Step 11: Inserting Sample Market Data...';
IF NOT EXISTS (SELECT 1 FROM MarketData WHERE Symbol = 'BTCUSDT' AND Timeframe = '1h')
BEGIN
INSERT INTO MarketData (
        Id, Symbol, Timeframe, [Open], [High], [Low], [Close], Volume,
        Bid, Ask, Source, Timestamp
    )
    VALUES (
        NEWID(), 'BTCUSDT', '1h', 45000.00000000, 45500.00000000, 44800.00000000, 
        45200.00000000, 1234.56700000, 45199.99000000, 45200.01000000, 
        'Binance', GETUTCDATE()
    );
    PRINT 'Sample market data inserted successfully.';
END

-- Final Verification
PRINT 'Step 12: Final Verification...';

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
    'PortfolioStrategies' as TableName, COUNT(*) as [RowCount] 
FROM PortfolioStrategies
UNION ALL
SELECT 
    'StrategySettings' as TableName, COUNT(*) as [RowCount] 
FROM StrategySettings
UNION ALL
SELECT 
    'SystemDefaults' as TableName, COUNT(*) as [RowCount] 
FROM SystemDefaults
ORDER BY TableName;

PRINT 'Complete database setup finished successfully!';
PRINT 'Setup completed at: ' + CONVERT(varchar, GETUTCDATE(), 120);

-- Display admin credentials for testing
PRINT '=== ADMIN CREDENTIALS FOR TESTING ===';
PRINT 'Email: admin@tadaol.com';
PRINT 'Password: [Check User creation in application]';
PRINT '====================================';
