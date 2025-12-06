-- =============================================
-- TADAOL v5.0 - Complete Database Schema
-- Created from all Entities in src\Tadaol.Domain\Entities
-- SQL Server Script for TadaolDb Database
-- Connection: Server=localhost\SQLEXPRESS;Database=TadaolDb;Trusted_Connection=true;TrustServerCertificate=true;MultipleActiveResultSets=true
-- =============================================

USE [TadaolDb];
GO

-- =============================================
-- 1. Tenant Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Tenants')
BEGIN
    CREATE TABLE [Tenants] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Tenants_Id] DEFAULT (NEWID()),
        [Identifier] NVARCHAR(100) NOT NULL,
        [Name] NVARCHAR(200) NOT NULL,
        [Description] NVARCHAR(500) NULL,
        [MaxUsers] INT NOT NULL CONSTRAINT [DF_Tenants_MaxUsers] DEFAULT (100),
        [MaxAccountsPerUser] INT NOT NULL CONSTRAINT [DF_Tenants_MaxAccountsPerUser] DEFAULT (2),
        [MaxTotalBalance] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Tenants_MaxTotalBalance] DEFAULT (1000000.00),
        [IsActive] BIT NOT NULL CONSTRAINT [DF_Tenants_IsActive] DEFAULT (1),
        [SettingsJson] NVARCHAR(MAX) NULL,
        [AdminEmail] NVARCHAR(255) NULL,
        [AdminPhone] NVARCHAR(50) NULL,
        [SubscriptionPlan] INT NOT NULL CONSTRAINT [DF_Tenants_SubscriptionPlan] DEFAULT (1), -- 1=Basic, 2=Professional, 3=Enterprise
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Tenants_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Tenants_UpdatedAt] DEFAULT (GETUTCDATE()),
        [SubscriptionExpiresAt] DATETIME2 NULL,
        CONSTRAINT [PK_Tenants] PRIMARY KEY ([Id]),
        CONSTRAINT [UQ_Tenants_Identifier] UNIQUE ([Identifier])
    );
    PRINT '✅ Tenants table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Tenants table already exists';
END
GO

-- =============================================
-- 2. User Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    CREATE TABLE [Users] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Users_Id] DEFAULT (NEWID()),
        [TenantId] UNIQUEIDENTIFIER NOT NULL,
        [Email] NVARCHAR(255) NOT NULL,
        [PasswordHash] NVARCHAR(500) NOT NULL,
        [FirstName] NVARCHAR(100) NULL,
        [LastName] NVARCHAR(100) NULL,
        [Role] INT NOT NULL CONSTRAINT [DF_Users_Role] DEFAULT (1), -- 1=Trader, 2=Admin, 3=Viewer
        [AiConsent] BIT NOT NULL CONSTRAINT [DF_Users_AiConsent] DEFAULT (0),
        [IsActive] BIT NOT NULL CONSTRAINT [DF_Users_IsActive] DEFAULT (1),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Users_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Users_UpdatedAt] DEFAULT (GETUTCDATE()),
        [LastLoginAt] DATETIME2 NULL,
        [PreferredLanguage] NVARCHAR(10) NOT NULL CONSTRAINT [DF_Users_PreferredLanguage] DEFAULT ('en'),
        [Timezone] NVARCHAR(50) NULL,
        [PhoneNumber] NVARCHAR(50) NULL,
        [TelegramChatId] NVARCHAR(100) NULL,
        [WhatsAppNumber] NVARCHAR(50) NULL,
        [NotificationEmail] NVARCHAR(255) NULL,
        [NotificationChannelsJson] NVARCHAR(MAX) NULL,
        [EmailVerified] BIT NOT NULL CONSTRAINT [DF_Users_EmailVerified] DEFAULT (0),
        [EmailVerificationToken] NVARCHAR(500) NULL,
        [PasswordResetToken] NVARCHAR(500) NULL,
        [PasswordResetTokenExpiresAt] DATETIME2 NULL,
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_Users_IsExpertMode] DEFAULT (0),
        [ExpertModeRequestedAt] DATETIME2 NULL,
        [ExpertModeApprovedAt] DATETIME2 NULL,
        [ExpertModeApprovedBy] UNIQUEIDENTIFIER NULL,
        [TradingLevelId] UNIQUEIDENTIFIER NULL,
        [SettingsJson] NVARCHAR(MAX) NULL,
        CONSTRAINT [PK_Users] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Users_Tenants_TenantId] FOREIGN KEY ([TenantId]) REFERENCES [Tenants]([Id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_Users_Email_TenantId] UNIQUE ([Email], [TenantId])
    );
    PRINT '✅ Users table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Users table already exists';
END
GO

-- =============================================
-- 3. TradingLevel Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TradingLevels')
BEGIN
    CREATE TABLE [TradingLevels] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_TradingLevels_Id] DEFAULT (NEWID()),
        [LevelName] NVARCHAR(100) NOT NULL,
        [LevelNumber] INT NOT NULL,
        [MinimumPositionSize] DECIMAL(18,2) NOT NULL,
        [MaximumPositionSize] DECIMAL(18,2) NOT NULL,
        [MaximumLeverage] DECIMAL(18,2) NOT NULL,
        [RiskPercentage] DECIMAL(5,2) NOT NULL CONSTRAINT [DF_TradingLevels_RiskPercentage] DEFAULT (10.00),
        [RiskLevel] NVARCHAR(50) NOT NULL,
        [LevelDescription] NVARCHAR(500) NOT NULL CONSTRAINT [DF_TradingLevels_LevelDescription] DEFAULT (''),
        [FiltersJson] NVARCHAR(MAX) NOT NULL CONSTRAINT [DF_TradingLevels_FiltersJson] DEFAULT ('{}'),
        [IsActive] BIT NOT NULL CONSTRAINT [DF_TradingLevels_IsActive] DEFAULT (1),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_TradingLevels_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_TradingLevels_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_TradingLevels] PRIMARY KEY ([Id]),
        CONSTRAINT [UQ_TradingLevels_LevelName] UNIQUE ([LevelName])
    );
    PRINT '✅ TradingLevels table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ TradingLevels table already exists';
END
GO

-- =============================================
-- 4. Strategy Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Strategies')
BEGIN
    CREATE TABLE [Strategies] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Strategies_Id] DEFAULT (NEWID()),
        [Name] NVARCHAR(200) NOT NULL,
        [Description] NVARCHAR(1000) NOT NULL CONSTRAINT [DF_Strategies_Description] DEFAULT (''),
        [ClassName] NVARCHAR(200) NOT NULL,
        [Type] INT NOT NULL CONSTRAINT [DF_Strategies_Type] DEFAULT (0), -- 0=Technical, 1=Fundamental, 2=AI, 3=Hybrid
        [IsActive] BIT NOT NULL CONSTRAINT [DF_Strategies_IsActive] DEFAULT (1),
        [MinBalance] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Strategies_MinBalance] DEFAULT (1000.00),
        [MaxRiskPerTrade] DECIMAL(5,4) NOT NULL CONSTRAINT [DF_Strategies_MaxRiskPerTrade] DEFAULT (0.0200),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Strategies_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Strategies_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_Strategies] PRIMARY KEY ([Id]),
        CONSTRAINT [UQ_Strategies_ClassName] UNIQUE ([ClassName])
    );
    PRINT '✅ Strategies table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Strategies table already exists';
END
GO

-- =============================================
-- 5. Account Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Accounts')
BEGIN
    CREATE TABLE [Accounts] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Accounts_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [TenantId] UNIQUEIDENTIFIER NOT NULL,
        [Name] NVARCHAR(200) NOT NULL,
        [AccountType] INT NOT NULL CONSTRAINT [DF_Accounts_AccountType] DEFAULT (1), -- 1=Live, 2=Demo, 3=Paper
        [Balance] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Accounts_Balance] DEFAULT (0.00),
        [Currency] NVARCHAR(10) NOT NULL CONSTRAINT [DF_Accounts_Currency] DEFAULT ('USD'),
        [AiConsent] BIT NOT NULL CONSTRAINT [DF_Accounts_AiConsent] DEFAULT (0),
        [IsActive] BIT NOT NULL CONSTRAINT [DF_Accounts_IsActive] DEFAULT (1),
        [DailyLossLimit] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Accounts_DailyLossLimit] DEFAULT (1000.00),
        [MaxPositionSize] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Accounts_MaxPositionSize] DEFAULT (10000.00),
        [MaxOpenPositions] INT NOT NULL CONSTRAINT [DF_Accounts_MaxOpenPositions] DEFAULT (10),
        [RiskLevel] INT NOT NULL CONSTRAINT [DF_Accounts_RiskLevel] DEFAULT (2), -- 1=Conservative, 2=Moderate, 3=Aggressive
        [TradingLevelId] UNIQUEIDENTIFIER NULL,
        [SettingsJson] NVARCHAR(MAX) NULL,
        [MetadataJson] NVARCHAR(MAX) NULL,
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Accounts_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Accounts_UpdatedAt] DEFAULT (GETUTCDATE()),
        [LastTradeAt] DATETIME2 NULL,
        [TotalProfitLoss] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Accounts_TotalProfitLoss] DEFAULT (0.00),
        [TotalTrades] INT NOT NULL CONSTRAINT [DF_Accounts_TotalTrades] DEFAULT (0),
        [WinRate] DECIMAL(5,2) NOT NULL CONSTRAINT [DF_Accounts_WinRate] DEFAULT (0.00),
        [Notes] NVARCHAR(1000) NULL,
        [BinanceApiKey] NVARCHAR(500) NULL,
        [BinanceApiSecret] NVARCHAR(500) NULL,
        [UseTestnet] BIT NOT NULL CONSTRAINT [DF_Accounts_UseTestnet] DEFAULT (1),
        [ExchangeApiUrl] NVARCHAR(500) NULL,
        [WebSocketUrl] NVARCHAR(500) NULL,
        [AccountSettingsJson] NVARCHAR(MAX) NULL,
        [TradingConfigJson] NVARCHAR(MAX) NULL,
        [RiskSettingsJson] NVARCHAR(MAX) NULL,
        [NotificationPrefsJson] NVARCHAR(MAX) NULL,
        [IsSettingsOverridden] BIT NOT NULL CONSTRAINT [DF_Accounts_IsSettingsOverridden] DEFAULT (0),
        [SettingsOverrideRequestedAt] DATETIME2 NULL,
        [SettingsOverrideApprovedAt] DATETIME2 NULL,
        [SettingsOverrideApprovedBy] UNIQUEIDENTIFIER NULL,
        CONSTRAINT [PK_Accounts] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Accounts_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Accounts_Tenants_TenantId] FOREIGN KEY ([TenantId]) REFERENCES [Tenants]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Accounts_TradingLevels_TradingLevelId] FOREIGN KEY ([TradingLevelId]) REFERENCES [TradingLevels]([Id])
    );
    PRINT '✅ Accounts table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Accounts table already exists';
END
GO

-- =============================================
-- 6. Order Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Orders')
BEGIN
    CREATE TABLE [Orders] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Orders_Id] DEFAULT (NEWID()),
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [Symbol] NVARCHAR(50) NOT NULL,
        [OrderType] INT NOT NULL, -- From OrderType enum
        [Side] INT NOT NULL, -- From OrderSide enum
        [Status] INT NOT NULL CONSTRAINT [DF_Orders_Status] DEFAULT (0), -- From OrderStatus enum
        [Price] DECIMAL(18,8) NOT NULL,
        [Quantity] DECIMAL(18,8) NOT NULL,
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Orders_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Orders_UpdatedAt] DEFAULT (GETUTCDATE()),
        [ExecutedAt] DATETIME2 NULL,
        [CancelledAt] DATETIME2 NULL,
        [CancellationReason] NVARCHAR(500) NULL,
        [ExternalOrderId] NVARCHAR(100) NULL,
        [ExchangeOrderId] NVARCHAR(100) NOT NULL CONSTRAINT [DF_Orders_ExchangeOrderId] DEFAULT (''),
        CONSTRAINT [PK_Orders] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Orders_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Orders_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id])
    );
    PRINT '✅ Orders table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Orders table already exists';
END
GO

-- =============================================
-- 7. Position Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Positions')
BEGIN
    CREATE TABLE [Positions] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Positions_Id] DEFAULT (NEWID()),
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [Symbol] NVARCHAR(50) NOT NULL,
        [Side] INT NOT NULL, -- From PositionSide enum
        [Quantity] DECIMAL(18,8) NOT NULL,
        [EntryPrice] DECIMAL(18,8) NOT NULL,
        [ExitPrice] DECIMAL(18,8) NULL,
        [ClosedAt] DATETIME2 NULL,
        [Status] INT NOT NULL, -- From PositionStatus enum
        [CreatedAt] DATETIME2 NOT NULL,
        [UpdatedAt] DATETIME2 NOT NULL,
        [MarginUsed] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Positions_MarginUsed] DEFAULT (0.00),
        [UnrealizedPnLValue] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Positions_UnrealizedPnLValue] DEFAULT (0.00),
        [RealizedPnLValue] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Positions_RealizedPnLValue] DEFAULT (0.00),
        CONSTRAINT [PK_Positions] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Positions_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ Positions table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Positions table already exists';
END
GO

-- =============================================
-- 8. Trade Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Trades')
BEGIN
    CREATE TABLE [Trades] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_Trades_Id] DEFAULT (NEWID()),
        [OrderId] UNIQUEIDENTIFIER NOT NULL,
        [PositionId] UNIQUEIDENTIFIER NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [Symbol] NVARCHAR(50) NOT NULL,
        [Side] INT NOT NULL, -- From OrderSide enum
        [Quantity] DECIMAL(18,8) NOT NULL,
        [Price] DECIMAL(18,8) NOT NULL,
        [ExecutedPrice] DECIMAL(18,8) NOT NULL,
        [ExecutedQuantity] DECIMAL(18,8) NOT NULL,
        [Fee] DECIMAL(18,8) NOT NULL CONSTRAINT [DF_Trades_Fee] DEFAULT (0.00),
        [RealizedPnL] DECIMAL(18,2) NOT NULL CONSTRAINT [DF_Trades_RealizedPnL] DEFAULT (0.00),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Trades_CreatedAt] DEFAULT (GETUTCDATE()),
        [ExecutedAt] DATETIME2 NOT NULL CONSTRAINT [DF_Trades_ExecutedAt] DEFAULT (GETUTCDATE()),
        [ClosedAt] DATETIME2 NULL,
        [ExternalTradeId] NVARCHAR(100) NULL,
        [Type] INT NOT NULL, -- From TradeType enum
        CONSTRAINT [PK_Trades] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Trades_Orders_OrderId] FOREIGN KEY ([OrderId]) REFERENCES [Orders]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_Trades_Positions_PositionId] FOREIGN KEY ([PositionId]) REFERENCES [Positions]([Id]),
        CONSTRAINT [FK_Trades_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ Trades table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ Trades table already exists';
END
GO

-- =============================================
-- 9. MarketData Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'MarketData')
BEGIN
    CREATE TABLE [MarketData] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_MarketData_Id] DEFAULT (NEWID()),
        [Symbol] NVARCHAR(50) NOT NULL,
        [Timeframe] NVARCHAR(10) NOT NULL CONSTRAINT [DF_MarketData_Timeframe] DEFAULT ('1m'),
        [Source] NVARCHAR(50) NOT NULL CONSTRAINT [DF_MarketData_Source] DEFAULT ('System'),
        [Timestamp] DATETIME2 NOT NULL,
        [Open] DECIMAL(18,8) NOT NULL,
        [High] DECIMAL(18,8) NOT NULL,
        [Low] DECIMAL(18,8) NOT NULL,
        [Close] DECIMAL(18,8) NOT NULL,
        [Volume] DECIMAL(18,8) NOT NULL,
        [Bid] DECIMAL(18,8) NOT NULL,
        [Ask] DECIMAL(18,8) NOT NULL,
        CONSTRAINT [PK_MarketData] PRIMARY KEY ([Id]),
        CONSTRAINT [IX_MarketData_Symbol_Timeframe_Timestamp] UNIQUE NONCLUSTERED ([Symbol], [Timeframe], [Timestamp])
    );
    PRINT '✅ MarketData table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ MarketData table already exists';
END
GO

-- =============================================
-- 10. AiAction Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AiActions')
BEGIN
    CREATE TABLE [AiActions] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AiActions_Id] DEFAULT (NEWID()),
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [Symbol] NVARCHAR(50) NOT NULL,
        [SignalType] NVARCHAR(50) NOT NULL,
        [Confidence] DECIMAL(5,4) NOT NULL,
        [SuggestedPrice] DECIMAL(18,8) NOT NULL,
        [SuggestedQuantity] DECIMAL(18,8) NOT NULL,
        [Status] NVARCHAR(50) NOT NULL CONSTRAINT [DF_AiActions_Status] DEFAULT ('Created'),
        [RequireHumanApproval] BIT NOT NULL CONSTRAINT [DF_AiActions_RequireHumanApproval] DEFAULT (1),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_AiActions_CreatedAt] DEFAULT (GETUTCDATE()),
        [ApprovedAt] DATETIME2 NULL,
        [ApprovedBy] NVARCHAR(255) NULL,
        [Notes] NVARCHAR(1000) NULL,
        [SymbolId] UNIQUEIDENTIFIER NOT NULL,
        [UserId] UNIQUEIDENTIFIER NULL,
        [Type] INT NOT NULL, -- From AiActionType enum
        [ConfidenceScore] FLOAT NOT NULL,
        [Explanation] NVARCHAR(1000) NOT NULL CONSTRAINT [DF_AiActions_Explanation] DEFAULT (''),
        [ModelName] NVARCHAR(100) NOT NULL CONSTRAINT [DF_AiActions_ModelName] DEFAULT (''),
        [ExecutedAt] DATETIME2 NULL,
        [IsExecuted] BIT NOT NULL CONSTRAINT [DF_AiActions_IsExecuted] DEFAULT (0),
        [IsApproved] BIT NOT NULL CONSTRAINT [DF_AiActions_IsApproved] DEFAULT (0),
        CONSTRAINT [PK_AiActions] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AiActions_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_AiActions_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id])
    );
    PRINT '✅ AiActions table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ AiActions table already exists';
END
GO

-- =============================================
-- 11. AiModelPerformanceLog Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AiModelPerformanceLogs')
BEGIN
    CREATE TABLE [AiModelPerformanceLogs] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_AiModelPerformanceLogs_Id] DEFAULT (NEWID()),
        [ModelName] NVARCHAR(100) NOT NULL,
        [AiActionId] UNIQUEIDENTIFIER NOT NULL,
        [SignalOutcome] BIT NOT NULL,
        [ActualPnL] DECIMAL(18,2) NOT NULL,
        [PredictedConfidence] DECIMAL(5,4) NOT NULL,
        [SignalAccuracy] DECIMAL(5,4) NOT NULL,
        [LoggedAt] DATETIME2 NOT NULL CONSTRAINT [DF_AiModelPerformanceLogs_LoggedAt] DEFAULT (GETUTCDATE()),
        [TradeClosedAt] DATETIME2 NULL,
        [Notes] NVARCHAR(1000) NULL,
        CONSTRAINT [PK_AiModelPerformanceLogs] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AiModelPerformanceLogs_AiActions_AiActionId] FOREIGN KEY ([AiActionId]) REFERENCES [AiActions]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ AiModelPerformanceLogs table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ AiModelPerformanceLogs table already exists';
END
GO

-- =============================================
-- 12. TradeAudit Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TradeAudits')
BEGIN
    CREATE TABLE [TradeAudits] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_TradeAudits_Id] DEFAULT (NEWID()),
        [TenantId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [TradeId] UNIQUEIDENTIFIER NULL,
        [OrderId] UNIQUEIDENTIFIER NULL,
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [ActionSource] NVARCHAR(50) NOT NULL,
        [ActionType] NVARCHAR(100) NOT NULL,
        [Description] NVARCHAR(1000) NOT NULL,
        [AmountValue] DECIMAL(18,2) NULL,
        [Symbol] NVARCHAR(50) NULL,
        [Reason] NVARCHAR(500) NULL,
        [DetailsJson] NVARCHAR(MAX) NULL,
        [Timestamp] DATETIME2 NOT NULL CONSTRAINT [DF_TradeAudits_Timestamp] DEFAULT (GETUTCDATE()),
        [IpAddress] NVARCHAR(45) NULL,
        [UserAgent] NVARCHAR(500) NULL,
        [IsCritical] BIT NOT NULL CONSTRAINT [DF_TradeAudits_IsCritical] DEFAULT (0),
        [RiskScore] DECIMAL(5,4) NOT NULL CONSTRAINT [DF_TradeAudits_RiskScore] DEFAULT (0.0000),
        CONSTRAINT [PK_TradeAudits] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_TradeAudits_Tenants_TenantId] FOREIGN KEY ([TenantId]) REFERENCES [Tenants]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_TradeAudits_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_TradeAudits_Trades_TradeId] FOREIGN KEY ([TradeId]) REFERENCES [Trades]([Id]),
        CONSTRAINT [FK_TradeAudits_Orders_OrderId] FOREIGN KEY ([OrderId]) REFERENCES [Orders]([Id]),
        CONSTRAINT [FK_TradeAudits_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id])
    );
    PRINT '✅ TradeAudits table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ TradeAudits table already exists';
END
GO

-- =============================================
-- 13. SystemDefault Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'SystemDefaults')
BEGIN
    CREATE TABLE [SystemDefaults] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_SystemDefaults_Id] DEFAULT (NEWID()),
        [SettingKey] NVARCHAR(200) NOT NULL,
        [SettingValue] NVARCHAR(MAX) NOT NULL,
        [FallbackValue] NVARCHAR(MAX) NULL,
        [SettingType] INT NOT NULL CONSTRAINT [DF_SystemDefaults_SettingType] DEFAULT (0), -- 0=String, 1=Integer, 2=Decimal, 3=Boolean, 4=Json, 5=Encrypted
        [Description] NVARCHAR(500) NULL,
        [Category] INT NOT NULL CONSTRAINT [DF_SystemDefaults_Category] DEFAULT (0), -- 0=General, 1=Security, 2=Trading, 3=Risk, 4=AI, 5=Notifications, 6=Database, 7=System
        [IsCritical] BIT NOT NULL CONSTRAINT [DF_SystemDefaults_IsCritical] DEFAULT (0),
        [IsEncrypted] BIT NOT NULL CONSTRAINT [DF_SystemDefaults_IsEncrypted] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_SystemDefaults_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_SystemDefaults_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_SystemDefaults] PRIMARY KEY ([Id]),
        CONSTRAINT [UQ_SystemDefaults_SettingKey] UNIQUE ([SettingKey])
    );
    PRINT '✅ SystemDefaults table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ SystemDefaults table already exists';
END
GO

-- =============================================
-- 14. DataProviderSettings Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'DataProviderSettings')
BEGIN
    CREATE TABLE [DataProviderSettings] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_DataProviderSettings_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [CacheDurationSeconds] INT NOT NULL CONSTRAINT [DF_DataProviderSettings_CacheDurationSeconds] DEFAULT (30),
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_DataProviderSettings_IsExpertMode] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_DataProviderSettings_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_DataProviderSettings_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_DataProviderSettings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DataProviderSettings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_DataProviderSettings_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ DataProviderSettings table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ DataProviderSettings table already exists';
END
GO

-- =============================================
-- 15. IndicatorSettings Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'IndicatorSettings')
BEGIN
    CREATE TABLE [IndicatorSettings] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_IndicatorSettings_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [AtrPeriod] INT NOT NULL CONSTRAINT [DF_IndicatorSettings_AtrPeriod] DEFAULT (14),
        [RsiPeriod] INT NOT NULL CONSTRAINT [DF_IndicatorSettings_RsiPeriod] DEFAULT (14),
        [RsiOverbought] INT NOT NULL CONSTRAINT [DF_IndicatorSettings_RsiOverbought] DEFAULT (70),
        [RsiOversold] INT NOT NULL CONSTRAINT [DF_IndicatorSettings_RsiOversold] DEFAULT (30),
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_IndicatorSettings_IsExpertMode] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_IndicatorSettings_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_IndicatorSettings_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_IndicatorSettings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_IndicatorSettings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_IndicatorSettings_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ IndicatorSettings table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ IndicatorSettings table already exists';
END
GO

-- =============================================
-- 16. NewsDetectorSettings Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'NewsDetectorSettings')
BEGIN
    CREATE TABLE [NewsDetectorSettings] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_NewsDetectorSettings_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [Enabled] BIT NOT NULL CONSTRAINT [DF_NewsDetectorSettings_Enabled] DEFAULT (0),
        [HaltBeforeMinutes] INT NOT NULL CONSTRAINT [DF_NewsDetectorSettings_HaltBeforeMinutes] DEFAULT (30),
        [HaltAfterMinutes] INT NOT NULL CONSTRAINT [DF_NewsDetectorSettings_HaltAfterMinutes] DEFAULT (30),
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_NewsDetectorSettings_IsExpertMode] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_NewsDetectorSettings_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_NewsDetectorSettings_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_NewsDetectorSettings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_NewsDetectorSettings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_NewsDetectorSettings_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ NewsDetectorSettings table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ NewsDetectorSettings table already exists';
END
GO

-- =============================================
-- 17. PairSelectionSettings Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'PairSelectionSettings')
BEGIN
    CREATE TABLE [PairSelectionSettings] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PairSelectionSettings_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [Enabled] BIT NOT NULL CONSTRAINT [DF_PairSelectionSettings_Enabled] DEFAULT (1),
        [AnalysisTimeframe] NVARCHAR(10) NOT NULL CONSTRAINT [DF_PairSelectionSettings_AnalysisTimeframe] DEFAULT ('1h'),
        [AnalysisPeriod] INT NOT NULL CONSTRAINT [DF_PairSelectionSettings_AnalysisPeriod] DEFAULT (100),
        [NumPairsToSelect] INT NOT NULL CONSTRAINT [DF_PairSelectionSettings_NumPairsToSelect] DEFAULT (5),
        [MinAtrPercentage] DECIMAL(5,4) NOT NULL CONSTRAINT [DF_PairSelectionSettings_MinAtrPercentage] DEFAULT (0.0300),
        [CacheDurationMinutes] INT NOT NULL CONSTRAINT [DF_PairSelectionSettings_CacheDurationMinutes] DEFAULT (60),
        [ForexUniverse] NVARCHAR(MAX) NULL,
        [CryptoUniverse] NVARCHAR(MAX) NULL,
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_PairSelectionSettings_IsExpertMode] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_PairSelectionSettings_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_PairSelectionSettings_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_PairSelectionSettings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PairSelectionSettings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_PairSelectionSettings_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ PairSelectionSettings table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ PairSelectionSettings table already exists';
END
GO

-- =============================================
-- 18. PortfolioStrategy Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'PortfolioStrategies')
BEGIN
    CREATE TABLE [PortfolioStrategies] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_PortfolioStrategies_Id] DEFAULT (NEWID()),
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [StrategyId] UNIQUEIDENTIFIER NOT NULL,
        [IsActive] BIT NOT NULL CONSTRAINT [DF_PortfolioStrategies_IsActive] DEFAULT (1),
        [Weight] DECIMAL(5,2) NOT NULL CONSTRAINT [DF_PortfolioStrategies_Weight] DEFAULT (1.00),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_PortfolioStrategies_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_PortfolioStrategies_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_PortfolioStrategies] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_PortfolioStrategies_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_PortfolioStrategies_Strategies_StrategyId] FOREIGN KEY ([StrategyId]) REFERENCES [Strategies]([Id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_PortfolioStrategies_AccountId_StrategyId] UNIQUE ([AccountId], [StrategyId])
    );
    PRINT '✅ PortfolioStrategies table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ PortfolioStrategies table already exists';
END
GO

-- =============================================
-- 19. StrategySettings Table
-- =============================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'StrategySettings')
BEGIN
    CREATE TABLE [StrategySettings] (
        [Id] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_StrategySettings_Id] DEFAULT (NEWID()),
        [UserId] UNIQUEIDENTIFIER NOT NULL,
        [AccountId] UNIQUEIDENTIFIER NOT NULL,
        [ClassName] NVARCHAR(200) NOT NULL CONSTRAINT [DF_StrategySettings_ClassName] DEFAULT ('EmaRsiCross'),
        [Name] NVARCHAR(200) NOT NULL CONSTRAINT [DF_StrategySettings_Name] DEFAULT ('متوازن'),
        [RequiredDataPoints] INT NOT NULL CONSTRAINT [DF_StrategySettings_RequiredDataPoints] DEFAULT (100),
        [Timeframe] NVARCHAR(10) NOT NULL CONSTRAINT [DF_StrategySettings_Timeframe] DEFAULT ('5m'),
        [EmaShortPeriod] INT NOT NULL CONSTRAINT [DF_StrategySettings_EmaShortPeriod] DEFAULT (8),
        [EmaLongPeriod] INT NOT NULL CONSTRAINT [DF_StrategySettings_EmaLongPeriod] DEFAULT (16),
        [IsExpertMode] BIT NOT NULL CONSTRAINT [DF_StrategySettings_IsExpertMode] DEFAULT (0),
        [CreatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_StrategySettings_CreatedAt] DEFAULT (GETUTCDATE()),
        [UpdatedAt] DATETIME2 NOT NULL CONSTRAINT [DF_StrategySettings_UpdatedAt] DEFAULT (GETUTCDATE()),
        CONSTRAINT [PK_StrategySettings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_StrategySettings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_StrategySettings_Accounts_AccountId] FOREIGN KEY ([AccountId]) REFERENCES [Accounts]([Id]) ON DELETE CASCADE
    );
    PRINT '✅ StrategySettings table created successfully';
END
ELSE
BEGIN
    PRINT 'ℹ️ StrategySettings table already exists';
END
GO

-- =============================================
-- Create Indexes for Performance Optimization
-- =============================================
PRINT '🔄 Creating performance indexes...';

-- Accounts indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Accounts_UserId' AND object_id = OBJECT_ID('Accounts'))
BEGIN
    CREATE INDEX [IX_Accounts_UserId] ON [Accounts] ([UserId]);
    PRINT '✅ IX_Accounts_UserId created';
END

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Accounts_TenantId' AND object_id = OBJECT_ID('Accounts'))
BEGIN
    CREATE INDEX [IX_Accounts_TenantId] ON [Accounts] ([TenantId]);
    PRINT '✅ IX_Accounts_TenantId created';
END

-- Orders indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_AccountId' AND object_id = OBJECT_ID('Orders'))
BEGIN
    CREATE INDEX [IX_Orders_AccountId] ON [Orders] ([AccountId]);
    PRINT '✅ IX_Orders_AccountId created';
END

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Orders_CreatedAt' AND object_id = OBJECT_ID('Orders'))
BEGIN
    CREATE INDEX [IX_Orders_CreatedAt] ON [Orders] ([CreatedAt]);
    PRINT '✅ IX_Orders_CreatedAt created';
END

-- Trades indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Trades_AccountId' AND object_id = OBJECT_ID('Trades'))
BEGIN
    CREATE INDEX [IX_Trades_AccountId] ON [Trades] ([AccountId]);
    PRINT '✅ IX_Trades_AccountId created';
END

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Trades_ExecutedAt' AND object_id = OBJECT_ID('Trades'))
BEGIN
    CREATE INDEX [IX_Trades_ExecutedAt] ON [Trades] ([ExecutedAt]);
    PRINT '✅ IX_Trades_ExecutedAt created';
END

-- MarketData indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_MarketData_Symbol' AND object_id = OBJECT_ID('MarketData'))
BEGIN
    CREATE INDEX [IX_MarketData_Symbol] ON [MarketData] ([Symbol]);
    PRINT '✅ IX_MarketData_Symbol created';
END

-- TradeAudits indexes
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_TradeAudits_AccountId' AND object_id = OBJECT_ID('TradeAudits'))
BEGIN
    CREATE INDEX [IX_TradeAudits_AccountId] ON [TradeAudits] ([AccountId]);
    PRINT '✅ IX_TradeAudits_AccountId created';
END

IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_TradeAudits_Timestamp' AND object_id = OBJECT_ID('TradeAudits'))
BEGIN
    CREATE INDEX [IX_TradeAudits_Timestamp] ON [TradeAudits] ([Timestamp]);
    PRINT '✅ IX_TradeAudits_Timestamp created';
END

PRINT '✅ All performance indexes created successfully';
GO

-- =============================================
-- Final Verification
-- =============================================
PRINT '🔍 Final verification of table creation...';

DECLARE @TableCount INT = 0;
SELECT @TableCount = COUNT(*) FROM sys.tables WHERE name IN (
    'Tenants', 'Users', 'TradingLevels', 'Strategies', 'Accounts', 'Orders', 'Positions', 
    'Trades', 'MarketData', 'AiActions', 'AiModelPerformanceLogs', 'TradeAudits',
    'SystemDefaults', 'DataProviderSettings', 'IndicatorSettings', 'NewsDetectorSettings',
    'PairSelectionSettings', 'PortfolioStrategies', 'StrategySettings'
);

PRINT CONCAT('📊 Total tables created/verified: ', @TableCount, ' out of 19 expected tables');

IF @TableCount = 19
BEGIN
    PRINT '🎉 SUCCESS: All 19 tables have been created successfully!';
    PRINT '🏗️ Database schema creation completed for TADAOL v5.0';
    PRINT '🔗 Connection String: Server=localhost\SQLEXPRESS;Database=TadaolDb;Trusted_Connection=true;TrustServerCertificate=true;MultipleActiveResultSets=true';
END
ELSE
BEGIN
    PRINT '⚠️ WARNING: Some tables may be missing. Please check the output above.';
END

PRINT '✅ Database setup script completed successfully!';
GO
