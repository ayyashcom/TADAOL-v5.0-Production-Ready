-- Apply Complete Domain Schema Migration
-- Generated from 20251123011700_CompleteDomainSchema.cs

-- Drop existing tables if they exist (clean migration)
DROP TABLE IF EXISTS "AiModelPerformanceLogs" CASCADE;
DROP TABLE IF EXISTS "PortfolioStrategies" CASCADE;
DROP TABLE IF EXISTS "Strategies" CASCADE;
DROP TABLE IF EXISTS "NewsDetectorSettings" CASCADE;
DROP TABLE IF EXISTS "DataProviderSettings" CASCADE;
DROP TABLE IF EXISTS "PairSelectionSettings" CASCADE;
DROP TABLE IF EXISTS "IndicatorSettings" CASCADE;
DROP TABLE IF EXISTS "StrategySettings" CASCADE;
DROP TABLE IF EXISTS "TradingLevels" CASCADE;
DROP TABLE IF EXISTS "SystemDefaults" CASCADE;
DROP TABLE IF EXISTS "TradeAudits" CASCADE;
DROP TABLE IF EXISTS "MarketData" CASCADE;
DROP TABLE IF EXISTS "AiActions" CASCADE;
DROP TABLE IF EXISTS "Positions" CASCADE;
DROP TABLE IF EXISTS "Trades" CASCADE;
DROP TABLE IF EXISTS "Orders" CASCADE;
DROP TABLE IF EXISTS "Accounts" CASCADE;
DROP TABLE IF EXISTS "Users" CASCADE;
DROP TABLE IF EXISTS "Tenants" CASCADE;

-- Create Tenant table
CREATE TABLE "Tenants" (
    "Id" uuid NOT NULL,
    "Identifier" character varying(100) NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" character varying(500),
    "MaxUsers" integer NOT NULL,
    "MaxAccountsPerUser" integer NOT NULL,
    "MaxTotalBalance" numeric(18,8) NOT NULL,
    "IsActive" boolean NOT NULL,
    "SettingsJson" text,
    "AdminEmail" character varying(255),
    "AdminPhone" character varying(50),
    "SubscriptionPlan" text NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "SubscriptionExpiresAt" timestamp with time zone,
    CONSTRAINT "PK_Tenants" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_Tenants_Identifier" ON "Tenants" ("Identifier");
CREATE INDEX "IX_Tenants_SubscriptionPlan_IsActive" ON "Tenants" ("SubscriptionPlan", "IsActive");

-- Create User table
CREATE TABLE "Users" (
    "Id" uuid NOT NULL,
    "TenantId" uuid NOT NULL,
    "Email" character varying(255) NOT NULL,
    "PasswordHash" character varying(500) NOT NULL,
    "FirstName" character varying(100),
    "LastName" character varying(100),
    "Role" text NOT NULL,
    "AiConsent" boolean NOT NULL,
    "IsActive" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "LastLoginAt" timestamp with time zone,
    "PreferredLanguage" character varying(10) NOT NULL,
    "Timezone" character varying(50),
    "PhoneNumber" character varying(50),
    "TelegramChatId" character varying(100),
    "WhatsAppNumber" character varying(50),
    "NotificationEmail" character varying(255),
    "NotificationChannelsJson" text,
    "EmailVerified" boolean NOT NULL,
    "EmailVerificationToken" character varying(255),
    "PasswordResetToken" character varying(255),
    "PasswordResetTokenExpiresAt" timestamp with time zone,
    "IsExpertMode" boolean NOT NULL,
    "ExpertModeRequestedAt" timestamp with time zone,
    "ExpertModeApprovedAt" timestamp with time zone,
    "ExpertModeApprovedBy" uuid,
    "TradingLevelId" uuid,
    "SettingsJson" text,
    CONSTRAINT "PK_Users" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Users_Tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES "Tenants" ("Id") ON DELETE RESTRICT
);

CREATE UNIQUE INDEX "IX_Users_TenantId_Email" ON "Users" ("TenantId", "Email");
CREATE INDEX "IX_Users_TenantId_IsActive_Role" ON "Users" ("TenantId", "IsActive", "Role");
CREATE INDEX "IX_Users_TradingLevelId" ON "Users" ("TradingLevelId");

-- Create TradingLevel table
CREATE TABLE "TradingLevels" (
    "Id" uuid NOT NULL,
    "LevelName" character varying(100) NOT NULL,
    "LevelNumber" integer NOT NULL,
    "MinimumPositionSize" numeric(18,8) NOT NULL,
    "MaximumPositionSize" numeric(18,8) NOT NULL,
    "MaximumLeverage" numeric(18,8) NOT NULL,
    "RiskPercentage" numeric(18,8) NOT NULL,
    "RiskLevel" text NOT NULL,
    "LevelDescription" character varying(500) NOT NULL,
    "FiltersJson" text NOT NULL,
    "IsActive" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_TradingLevels" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_TradingLevels_LevelNumber" ON "TradingLevels" ("LevelNumber");
CREATE INDEX "IX_TradingLevels_IsActive" ON "TradingLevels" ("IsActive");

-- Create Account table
CREATE TABLE "Accounts" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "TenantId" uuid NOT NULL,
    "Name" character varying(200) NOT NULL,
    "AccountType" text NOT NULL,
    "Balance" numeric(18,8) NOT NULL,
    "Currency" character varying(10) NOT NULL,
    "AiConsent" boolean NOT NULL,
    "IsActive" boolean NOT NULL,
    "DailyLossLimit" numeric(18,8) NOT NULL,
    "MaxPositionSize" numeric(18,8) NOT NULL,
    "MaxOpenPositions" integer NOT NULL,
    "RiskLevel" text NOT NULL,
    "TradingLevelId" uuid,
    "SettingsJson" text,
    "MetadataJson" text,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "LastTradeAt" timestamp with time zone,
    "TotalProfitLoss" numeric(18,8) NOT NULL,
    "TotalTrades" integer NOT NULL,
    "WinRate" numeric(18,8) NOT NULL,
    "Notes" character varying(1000),
    "BinanceApiKey" character varying(500),
    "BinanceApiSecret" character varying(500),
    "UseTestnet" boolean NOT NULL,
    "ExchangeApiUrl" character varying(500),
    "WebSocketUrl" character varying(500),
    "AccountSettingsJson" text,
    "TradingConfigJson" text,
    "RiskSettingsJson" text,
    "NotificationPrefsJson" text,
    "IsSettingsOverridden" boolean NOT NULL,
    "SettingsOverrideRequestedAt" timestamp with time zone,
    "SettingsOverrideApprovedAt" timestamp with time zone,
    "SettingsOverrideApprovedBy" uuid,
    CONSTRAINT "PK_Accounts" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Accounts_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Accounts_Tenants_TenantId" FOREIGN KEY ("TenantId") REFERENCES "Tenants" ("Id") ON DELETE RESTRICT,
    CONSTRAINT "FK_Accounts_TradingLevels_TradingLevelId" FOREIGN KEY ("TradingLevelId") REFERENCES "TradingLevels" ("Id") ON DELETE SET NULL
);

CREATE UNIQUE INDEX "IX_Accounts_UserId_Name" ON "Accounts" ("UserId", "Name");
CREATE INDEX "IX_Accounts_TenantId_IsActive_AccountType" ON "Accounts" ("TenantId", "IsActive", "AccountType");
CREATE INDEX "IX_Accounts_Currency" ON "Accounts" ("Currency");
CREATE INDEX "IX_Accounts_LastTradeAt" ON "Accounts" ("LastTradeAt");

-- Add foreign key constraint for Users TradingLevelId
ALTER TABLE "Users" ADD CONSTRAINT "FK_Users_TradingLevels_TradingLevelId" FOREIGN KEY ("TradingLevelId") REFERENCES "TradingLevels" ("Id") ON DELETE SET NULL;

-- Create Order table
CREATE TABLE "Orders" (
    "Id" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "Symbol" character varying(20) NOT NULL,
    "OrderType" text NOT NULL,
    "Side" text NOT NULL,
    "Status" text NOT NULL,
    "Price" numeric(18,8) NOT NULL,
    "Quantity" numeric(18,8) NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "ExecutedAt" timestamp with time zone,
    "CancelledAt" timestamp with time zone,
    "CancellationReason" text,
    "ExternalOrderId" text,
    "ExchangeOrderId" text NOT NULL,
    CONSTRAINT "PK_Orders" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Orders_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE RESTRICT
);

CREATE INDEX "IX_Orders_AccountId" ON "Orders" ("AccountId");
CREATE INDEX "IX_Orders_CreatedAt" ON "Orders" ("CreatedAt");
CREATE INDEX "IX_Orders_AccountId_Status_CreatedAt" ON "Orders" ("AccountId", "Status", "CreatedAt");

-- Create Trade table
CREATE TABLE "Trades" (
    "Id" uuid NOT NULL,
    "OrderId" uuid NOT NULL,
    "PositionId" uuid,
    "AccountId" uuid NOT NULL,
    "Symbol" text NOT NULL,
    "Side" text NOT NULL,
    "Quantity" numeric(18,8) NOT NULL,
    "Price" numeric(18,8) NOT NULL,
    "ExecutedPrice" numeric(18,8) NOT NULL,
    "ExecutedQuantity" numeric(18,8) NOT NULL,
    "Fee" numeric(18,8) NOT NULL,
    "RealizedPnL" numeric(18,8) NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "ExecutedAt" timestamp with time zone NOT NULL,
    "ClosedAt" timestamp with time zone,
    "ExternalTradeId" text,
    "Type" text NOT NULL,
    CONSTRAINT "PK_Trades" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Trades_Orders_OrderId" FOREIGN KEY ("OrderId") REFERENCES "Orders" ("Id") ON DELETE RESTRICT
);

CREATE INDEX "IX_Trades_OrderId" ON "Trades" ("OrderId");

-- Create Position table
CREATE TABLE "Positions" (
    "Id" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "Symbol" character varying(20) NOT NULL,
    "Side" text NOT NULL,
    "Quantity" numeric(18,8) NOT NULL,
    "EntryPrice" numeric(18,8) NOT NULL,
    "ExitPrice" numeric(18,8),
    "ClosedAt" timestamp with time zone,
    "Status" text NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    "MarginUsed" numeric(18,8) NOT NULL,
    "UnrealizedPnLValue" numeric(18,8) NOT NULL,
    "RealizedPnLValue" numeric(18,8) NOT NULL,
    CONSTRAINT "PK_Positions" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_Positions_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE RESTRICT
);

CREATE INDEX "IX_Positions_AccountId" ON "Positions" ("AccountId");
CREATE INDEX "IX_Positions_AccountId_Symbol_Status" ON "Positions" ("AccountId", "Symbol", "Status");

-- Create AiAction table
CREATE TABLE "AiActions" (
    "Id" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "Symbol" character varying(20) NOT NULL,
    "SignalType" character varying(50) NOT NULL,
    "Status" character varying(20) NOT NULL,
    "RequireHumanApproval" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "ApprovedAt" timestamp with time zone,
    "ApprovedBy" character varying(255),
    "Notes" character varying(1000),
    "SymbolId" uuid NOT NULL,
    "UserId" uuid,
    "Type" text NOT NULL,
    "ConfidenceScore" double precision NOT NULL,
    "Explanation" character varying(2000) NOT NULL,
    "ModelName" character varying(100) NOT NULL,
    "ExecutedAt" timestamp with time zone,
    "IsExecuted" boolean NOT NULL,
    "IsApproved" boolean NOT NULL,
    "Confidence" numeric(5,4) NOT NULL,
    "SuggestedPrice" numeric(18,8) NOT NULL,
    "SuggestedQuantity" numeric(18,8) NOT NULL,
    CONSTRAINT "PK_AiActions" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_AiActions_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE RESTRICT
);

CREATE INDEX "IX_AiActions_AccountId" ON "AiActions" ("AccountId");
CREATE INDEX "IX_AiActions_AccountId_Status" ON "AiActions" ("AccountId", "Status");
CREATE INDEX "IX_AiActions_CreatedAt" ON "AiActions" ("CreatedAt");

-- Create TradeAudit table
CREATE TABLE "TradeAudits" (
    "Id" uuid NOT NULL,
    "TenantId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "TradeId" uuid,
    "OrderId" uuid,
    "UserId" uuid NOT NULL,
    "ActionSource" text NOT NULL,
    "ActionType" text NOT NULL,
    "Description" text NOT NULL,
    "AmountValue" numeric(18,8),
    "Symbol" text,
    "Reason" text,
    "DetailsJson" text,
    "Timestamp" timestamp with time zone NOT NULL,
    "IpAddress" text,
    "UserAgent" text,
    "IsCritical" boolean NOT NULL,
    "RiskScore" numeric(18,8) NOT NULL,
    CONSTRAINT "PK_TradeAudits" PRIMARY KEY ("Id")
);

CREATE INDEX "IX_TradeAudits_TenantId" ON "TradeAudits" ("TenantId");
CREATE INDEX "IX_TradeAudits_AccountId" ON "TradeAudits" ("AccountId");
CREATE INDEX "IX_TradeAudits_Timestamp" ON "TradeAudits" ("Timestamp");

-- Create MarketData table
CREATE TABLE "MarketData" (
    "Id" uuid NOT NULL,
    "Symbol" character varying(20) NOT NULL,
    "Timeframe" text NOT NULL,
    "Source" text NOT NULL,
    "Timestamp" timestamp with time zone NOT NULL,
    "Open" numeric(18,8) NOT NULL,
    "High" numeric(18,8) NOT NULL,
    "Low" numeric(18,8) NOT NULL,
    "Close" numeric(18,8) NOT NULL,
    "Volume" numeric(18,8) NOT NULL,
    "Bid" numeric(18,8) NOT NULL,
    "Ask" numeric(18,8) NOT NULL,
    CONSTRAINT "PK_MarketData" PRIMARY KEY ("Id")
);

CREATE INDEX "IX_MarketData_Symbol_Timestamp" ON "MarketData" ("Symbol", "Timestamp");

-- Create SystemDefault table
CREATE TABLE "SystemDefaults" (
    "Id" uuid NOT NULL,
    "SettingKey" character varying(200) NOT NULL,
    "SettingValue" character varying(2000) NOT NULL,
    "FallbackValue" character varying(2000),
    "SettingType" text NOT NULL,
    "Description" character varying(500),
    "Category" text NOT NULL,
    "IsCritical" boolean NOT NULL,
    "IsEncrypted" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_SystemDefaults" PRIMARY KEY ("Id")
);

CREATE UNIQUE INDEX "IX_SystemDefaults_SettingKey" ON "SystemDefaults" ("SettingKey");
CREATE INDEX "IX_SystemDefaults_Category_IsCritical" ON "SystemDefaults" ("Category", "IsCritical");

-- Create StrategySettings table
CREATE TABLE "StrategySettings" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "ClassName" character varying(100) NOT NULL,
    "Name" character varying(100) NOT NULL,
    "RequiredDataPoints" integer NOT NULL,
    "Timeframe" character varying(20) NOT NULL,
    "EmaShortPeriod" integer NOT NULL,
    "EmaLongPeriod" integer NOT NULL,
    "IsExpertMode" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_StrategySettings" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_StrategySettings_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_StrategySettings_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_StrategySettings_UserId_AccountId" ON "StrategySettings" ("UserId", "AccountId");

-- Create IndicatorSettings table
CREATE TABLE "IndicatorSettings" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "AtrPeriod" integer NOT NULL,
    "RsiPeriod" integer NOT NULL,
    "RsiOverbought" integer NOT NULL,
    "RsiOversold" integer NOT NULL,
    "IsExpertMode" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_IndicatorSettings" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_IndicatorSettings_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_IndicatorSettings_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_IndicatorSettings_UserId_AccountId" ON "IndicatorSettings" ("UserId", "AccountId");

-- Create PairSelectionSettings table
CREATE TABLE "PairSelectionSettings" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "Enabled" boolean NOT NULL,
    "AnalysisTimeframe" character varying(20) NOT NULL,
    "AnalysisPeriod" integer NOT NULL,
    "NumPairsToSelect" integer NOT NULL,
    "MinAtrPercentage" numeric(18,8) NOT NULL,
    "CacheDurationMinutes" integer NOT NULL,
    "IsExpertMode" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_PairSelectionSettings" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_PairSelectionSettings_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_PairSelectionSettings_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_PairSelectionSettings_UserId_AccountId" ON "PairSelectionSettings" ("UserId", "AccountId");

-- Create DataProviderSettings table
CREATE TABLE "DataProviderSettings" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "CacheDurationSeconds" integer NOT NULL,
    "IsExpertMode" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_DataProviderSettings" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_DataProviderSettings_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_DataProviderSettings_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_DataProviderSettings_UserId_AccountId" ON "DataProviderSettings" ("UserId", "AccountId");

-- Create NewsDetectorSettings table
CREATE TABLE "NewsDetectorSettings" (
    "Id" uuid NOT NULL,
    "UserId" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "Enabled" boolean NOT NULL,
    "HaltBeforeMinutes" integer NOT NULL,
    "HaltAfterMinutes" integer NOT NULL,
    "IsExpertMode" boolean NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_NewsDetectorSettings" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_NewsDetectorSettings_Users_UserId" FOREIGN KEY ("UserId") REFERENCES "Users" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_NewsDetectorSettings_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_NewsDetectorSettings_UserId_AccountId" ON "NewsDetectorSettings" ("UserId", "AccountId");

-- Create Strategy table
CREATE TABLE "Strategies" (
    "Id" uuid NOT NULL,
    "Name" character varying(200) NOT NULL,
    "Description" character varying(1000) NOT NULL,
    "ClassName" character varying(200) NOT NULL,
    "Type" integer NOT NULL,
    "IsActive" boolean NOT NULL,
    "MinBalance" numeric(18,8) NOT NULL,
    "MaxRiskPerTrade" numeric(18,8) NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_Strategies" PRIMARY KEY ("Id")
);

-- Create PortfolioStrategy table
CREATE TABLE "PortfolioStrategies" (
    "Id" uuid NOT NULL,
    "AccountId" uuid NOT NULL,
    "StrategyId" uuid NOT NULL,
    "IsActive" boolean NOT NULL,
    "Weight" numeric(18,8) NOT NULL,
    "CreatedAt" timestamp with time zone NOT NULL,
    "UpdatedAt" timestamp with time zone NOT NULL,
    CONSTRAINT "PK_PortfolioStrategies" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_PortfolioStrategies_Accounts_AccountId" FOREIGN KEY ("AccountId") REFERENCES "Accounts" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_PortfolioStrategies_Strategies_StrategyId" FOREIGN KEY ("StrategyId") REFERENCES "Strategies" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX "IX_PortfolioStrategies_AccountId_StrategyId" ON "PortfolioStrategies" ("AccountId", "StrategyId");

-- Create AiModelPerformanceLog table
CREATE TABLE "AiModelPerformanceLogs" (
    "Id" uuid NOT NULL,
    "ModelName" character varying(100) NOT NULL,
    "AiActionId" uuid NOT NULL,
    "SignalOutcome" boolean NOT NULL,
    "ActualPnL" numeric(18,8) NOT NULL,
    "PredictedConfidence" numeric(18,8) NOT NULL,
    "SignalAccuracy" numeric(18,8) NOT NULL,
    "LoggedAt" timestamp with time zone NOT NULL,
    "TradeClosedAt" timestamp with time zone,
    "Notes" text,
    CONSTRAINT "PK_AiModelPerformanceLogs" PRIMARY KEY ("Id"),
    CONSTRAINT "FK_AiModelPerformanceLogs_AiActions_AiActionId" FOREIGN KEY ("AiActionId") REFERENCES "AiActions" ("Id") ON DELETE CASCADE
);

CREATE INDEX "IX_AiModelPerformanceLogs_ModelName" ON "AiModelPerformanceLogs" ("ModelName");
CREATE INDEX "IX_AiModelPerformanceLogs_LoggedAt" ON "AiModelPerformanceLogs" ("LoggedAt");
CREATE INDEX "IX_AiModelPerformanceLogs_ModelName_LoggedAt" ON "AiModelPerformanceLogs" ("ModelName", "LoggedAt");

-- Insert basic data
INSERT INTO "Tenants" ("Id", "Identifier", "Name", "Description", "MaxUsers", "MaxAccountsPerUser", "MaxTotalBalance", "IsActive", "SubscriptionPlan", "CreatedAt", "UpdatedAt")
VALUES ('00000000-0000-0000-0000-000000000001', 'default', 'Default Tenant', 'Default system tenant', 1000, 10, 1000000.00, true, 'Professional', NOW(), NOW());

INSERT INTO "TradingLevels" ("Id", "LevelName", "LevelNumber", "MinimumPositionSize", "MaximumPositionSize", "MaximumLeverage", "RiskPercentage", "RiskLevel", "LevelDescription", "FiltersJson", "IsActive", "CreatedAt", "UpdatedAt")
VALUES 
('00000000-0000-0000-0000-000000000001', 'Beginner', 1, 10.00, 100.00, 2.00, 1.00, 'Low', 'Beginner trading level with conservative risk management', '{}', true, NOW(), NOW()),
('00000000-0000-0000-0000-000000000002', 'Intermediate', 2, 50.00, 500.00, 5.00, 2.00, 'Medium', 'Intermediate trading level with moderate risk', '{}', true, NOW(), NOW()),
('00000000-0000-0000-0000-000000000003', 'Advanced', 3, 100.00, 1000.00, 10.00, 3.00, 'High', 'Advanced trading level with higher risk tolerance', '{}', true, NOW(), NOW());

INSERT INTO "SystemDefaults" ("Id", "SettingKey", "SettingValue", "FallbackValue", "SettingType", "Description", "Category", "IsCritical", "IsEncrypted", "CreatedAt", "UpdatedAt")
VALUES 
('00000000-0000-0000-0000-000000000001', 'DefaultMaxPositionSize', '100.00', '50.00', 'Decimal', 'Default maximum position size for new accounts', 'Trading', true, false, NOW(), NOW()),
('00000000-0000-0000-0000-000000000002', 'DefaultRiskLevel', 'Medium', 'Low', 'String', 'Default risk level for new accounts', 'Trading', true, false, NOW(), NOW()),
('00000000-0000-0000-0000-000000000003', 'AiEnabled', 'true', 'false', 'Boolean', 'Enable AI trading features', 'AI', true, false, NOW(), NOW());

-- Migration completed successfully
SELECT 'Complete Domain Schema Migration Applied Successfully' as result;
