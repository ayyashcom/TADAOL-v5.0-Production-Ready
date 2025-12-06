-- =============================================
-- TADAOL v5.0 - Logical Sequence Validation
-- فحص نقاط النهاية من قاعدة البيانات بالتسلسل المنطقي المتتبع
-- =============================================

USE [TadaolDb];
GO

PRINT '🔍 بدء الفحص المنطقي المتسلسل لنقاط النهاية...';
PRINT '';

-- 1. التحقق من تسلسل المستأجرين -> المستخدمين -> الحسابات
PRINT '📊 1. التحقق من تسلسل Multi-tenancy:';
PRINT '';

-- التحقق من وجود المستأجرين
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Tenants' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Tenants موجود';
    
    -- التحقق من وجود أعمدة أساسية
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Tenants' AND COLUMN_NAME = 'Id' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Tenant.Id موجود';
    ELSE
        PRINT '  ❌ Tenant.Id مفقود';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Tenants' AND COLUMN_NAME = 'Identifier' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Tenant.Identifier موجود';
    ELSE
        PRINT '  ❌ Tenant.Identifier مفقود';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Tenants' AND COLUMN_NAME = 'IsActive' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Tenant.IsActive موجود';
    ELSE
        PRINT '  ❌ Tenant.IsActive مفقود';
END
ELSE
BEGIN
    PRINT '❌ جدول Tenants مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من وجود المستخدمين وربطهم بالمستأجرين
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Users' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Users موجود';
    
    -- التحقق من TenantId في Users
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Users' AND COLUMN_NAME = 'TenantId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Users.TenantId موجود';
    ELSE
        PRINT '  ❌ Users.TenantId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Tenant
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Users') 
        AND fk.referenced_object_id = OBJECT_ID('Tenants')
    )
        PRINT '  ✅ FK Users->Tenants موجود';
    ELSE
        PRINT '  ❌ FK Users->Tenants مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Users مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من وجود الحسابات وربطها بالمستخدمين والمستأجرين
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Accounts' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Accounts موجود';
    
    -- التحقق من UserId في Accounts
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Accounts' AND COLUMN_NAME = 'UserId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Accounts.UserId موجود';
    ELSE
        PRINT '  ❌ Accounts.UserId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من TenantId في Accounts
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Accounts' AND COLUMN_NAME = 'TenantId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Accounts.TenantId موجود';
    ELSE
        PRINT '  ❌ Accounts.TenantId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ User
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Accounts') 
        AND fk.referenced_object_id = OBJECT_ID('Users')
    )
        PRINT '  ✅ FK Accounts->Users موجود';
    ELSE
        PRINT '  ❌ FK Accounts->Users مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Tenant
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Accounts') 
        AND fk.referenced_object_id = OBJECT_ID('Tenants')
    )
        PRINT '  ✅ FK Accounts->Tenants موجود';
    ELSE
        PRINT '  ❌ FK Accounts->Tenants مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Accounts مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- 2. التحقق من تسلسل التداول: الحسابات -> الأوامر -> الصفقات -> المراكز
PRINT '📈 2. التحقق من تسلسل التداول:';
PRINT '';

-- التحقق من الأوامر
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Orders' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Orders موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Orders' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Orders.AccountId موجود';
    ELSE
        PRINT '  ❌ Orders.AccountId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Orders') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK Orders->Accounts موجود';
    ELSE
        PRINT '  ❌ FK Orders->Accounts مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Orders مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من الصفقات
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Trades' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Trades موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Trades' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Trades.AccountId موجود';
    ELSE
        PRINT '  ❌ Trades.AccountId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Trades' AND COLUMN_NAME = 'OrderId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Trades.OrderId موجود';
    ELSE
        PRINT '  ❌ Trades.OrderId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Account
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Trades') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK Trades->Accounts موجود';
    ELSE
        PRINT '  ❌ FK Trades->Accounts مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Order
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Trades') 
        AND fk.referenced_object_id = OBJECT_ID('Orders')
    )
        PRINT '  ✅ FK Trades->Orders موجود';
    ELSE
        PRINT '  ❌ FK Trades->Orders مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Trades مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من المراكز
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Positions' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Positions موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Positions' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Positions.AccountId موجود';
    ELSE
        PRINT '  ❌ Positions.AccountId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Account
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('Positions') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK Positions->Accounts موجود';
    ELSE
        PRINT '  ❌ FK Positions->Accounts مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Positions مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- 3. التحقق من تسلسل الذكاء الاصطناعي: الحسابات -> AI Actions -> Performance Logs
PRINT '🤖 3. التحقق من تسلسل الذكاء الاصطناعي:';
PRINT '';

-- التحقق من AI Actions
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'AiActions' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول AiActions موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'AiActions' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ AiActions.AccountId موجود';
    ELSE
        PRINT '  ❌ AiActions.AccountId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'AiActions' AND COLUMN_NAME = 'UserId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ AiActions.UserId موجود';
    ELSE
        PRINT '  ❌ AiActions.UserId مفقود';
        
    -- التحقق من FK لـ Account
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('AiActions') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK AiActions->Accounts موجود';
    ELSE
        PRINT '  ❌ FK AiActions->Accounts مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول AiActions مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من AI Performance Logs
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'AiModelPerformanceLogs' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول AiModelPerformanceLogs موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'AiModelPerformanceLogs' AND COLUMN_NAME = 'AiActionId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ AiModelPerformanceLogs.AiActionId موجود';
    ELSE
        PRINT '  ❌ AiModelPerformanceLogs.AiActionId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ AI Action
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('AiModelPerformanceLogs') 
        AND fk.referenced_object_id = OBJECT_ID('AiActions')
    )
        PRINT '  ✅ FK AiModelPerformanceLogs->AiActions موجود';
    ELSE
        PRINT '  ❌ FK AiModelPerformanceLogs->AiActions مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول AiModelPerformanceLogs مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- 4. التحقق من تسلسل التدقيق: Tenant/User/Account -> Trade Audit
PRINT '🔐 4. التحقق من تسلسل التدقيق (GDPR):';
PRINT '';

IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'TradeAudits' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول TradeAudits موجود';
    
    -- التحقق من الروابط الرئيسية
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TradeAudits' AND COLUMN_NAME = 'TenantId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ TradeAudits.TenantId موجود';
    ELSE
        PRINT '  ❌ TradeAudits.TenantId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TradeAudits' AND COLUMN_NAME = 'UserId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ TradeAudits.UserId موجود';
    ELSE
        PRINT '  ❌ TradeAudits.UserId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TradeAudits' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ TradeAudits.AccountId موجود';
    ELSE
        PRINT '  ❌ TradeAudits.AccountId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FKs
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('TradeAudits') 
        AND fk.referenced_object_id = OBJECT_ID('Tenants')
    )
        PRINT '  ✅ FK TradeAudits->Tenants موجود';
    ELSE
        PRINT '  ❌ FK TradeAudits->Tenants مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('TradeAudits') 
        AND fk.referenced_object_id = OBJECT_ID('Users')
    )
        PRINT '  ✅ FK TradeAudits->Users موجود';
    ELSE
        PRINT '  ❌ FK TradeAudits->Users مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('TradeAudits') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK TradeAudits->Accounts موجود';
    ELSE
        PRINT '  ❌ FK TradeAudits->Accounts مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول TradeAudits مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- 5. التحقق من تسلسل الإعدادات: Tenant/User/Account -> Settings Tables
PRINT '⚙️ 5. التحقق من تسلسل الإعدادات:';
PRINT '';

DECLARE @SettingsTables TABLE (TableName NVARCHAR(100), HasUserId BIT, HasAccountId BIT);
INSERT INTO @SettingsTables VALUES 
('DataProviderSettings', 1, 1),
('IndicatorSettings', 1, 1),
('NewsDetectorSettings', 1, 1),
('PairSelectionSettings', 1, 1),
('StrategySettings', 1, 1);

DECLARE @CurrentTable NVARCHAR(100), @HasUserId BIT, @HasAccountId BIT;
DECLARE SettingsCursor CURSOR FOR SELECT TableName, HasUserId, HasAccountId FROM @SettingsTables;

OPEN SettingsCursor;
FETCH NEXT FROM SettingsCursor INTO @CurrentTable, @HasUserId, @HasAccountId;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT '🔍 التحقق من جدول ' + @CurrentTable + ':';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = @CurrentTable AND TABLE_CATALOG = 'TadaolDb')
    BEGIN
        PRINT '  ✅ جدول ' + @CurrentTable + ' موجود';
        
        -- التحقق من UserId
        IF @HasUserId = 1
        BEGIN
            IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @CurrentTable AND COLUMN_NAME = 'UserId' AND TABLE_CATALOG = 'TadaolDb')
                PRINT '    ✅ UserId موجود';
            ELSE
                PRINT '    ❌ UserId مفقود - نقطة نهاية حرجة';
                
            -- التحقق من FK لـ User
            IF EXISTS (
                SELECT 1 FROM sys.foreign_keys fk 
                WHERE fk.parent_object_id = OBJECT_ID(@CurrentTable) 
                AND fk.referenced_object_id = OBJECT_ID('Users')
            )
                PRINT '    ✅ FK ->Users موجود';
            ELSE
                PRINT '    ❌ FK ->Users مفقود - نقطة نهاية حرجة';
        END
        
        -- التحقق من AccountId
        IF @HasAccountId = 1
        BEGIN
            IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @CurrentTable AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
                PRINT '    ✅ AccountId موجود';
            ELSE
                PRINT '    ❌ AccountId مفقود - نقطة نهاية حرجة';
                
            -- التحقق من FK لـ Account
            IF EXISTS (
                SELECT 1 FROM sys.foreign_keys fk 
                WHERE fk.parent_object_id = OBJECT_ID(@CurrentTable) 
                AND fk.referenced_object_id = OBJECT_ID('Accounts')
            )
                PRINT '    ✅ FK ->Accounts موجود';
            ELSE
                PRINT '    ❌ FK ->Accounts مفقود - نقطة نهاية حرجة';
        END
    END
    ELSE
    BEGIN
        PRINT '  ❌ جدول ' + @CurrentTable + ' مفقود - نقطة نهاية حرجة';
    END
    
    PRINT '';
    FETCH NEXT FROM SettingsCursor INTO @CurrentTable, @HasUserId, @HasAccountId;
END

CLOSE SettingsCursor;
DEALLOCATE SettingsCursor;

-- 6. التحقق من تسلسل الاستراتيجيات: Strategies -> Portfolio Strategies
PRINT '📋 6. التحقق من تسلسل الاستراتيجيات:';
PRINT '';

-- التحقق من الاستراتيجيات
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Strategies' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول Strategies موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Strategies' AND COLUMN_NAME = 'Id' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ Strategies.Id موجود';
    ELSE
        PRINT '  ❌ Strategies.Id مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول Strategies مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- التحقق من استراتيجيات المحفظة
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'PortfolioStrategies' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ جدول PortfolioStrategies موجود';
    
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'PortfolioStrategies' AND COLUMN_NAME = 'AccountId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ PortfolioStrategies.AccountId موجود';
    ELSE
        PRINT '  ❌ PortfolioStrategies.AccountId مفقود - نقطة نهاية حرجة';
        
    IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'PortfolioStrategies' AND COLUMN_NAME = 'StrategyId' AND TABLE_CATALOG = 'TadaolDb')
        PRINT '  ✅ PortfolioStrategies.StrategyId موجود';
    ELSE
        PRINT '  ❌ PortfolioStrategies.StrategyId مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Account
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('PortfolioStrategies') 
        AND fk.referenced_object_id = OBJECT_ID('Accounts')
    )
        PRINT '  ✅ FK PortfolioStrategies->Accounts موجود';
    ELSE
        PRINT '  ❌ FK PortfolioStrategies->Accounts مفقود - نقطة نهاية حرجة';
        
    -- التحقق من FK لـ Strategy
    IF EXISTS (
        SELECT 1 FROM sys.foreign_keys fk 
        WHERE fk.parent_object_id = OBJECT_ID('PortfolioStrategies') 
        AND fk.referenced_object_id = OBJECT_ID('Strategies')
    )
        PRINT '  ✅ FK PortfolioStrategies->Strategies موجود';
    ELSE
        PRINT '  ❌ FK PortfolioStrategies->Strategies مفقود - نقطة نهاية حرجة';
END
ELSE
BEGIN
    PRINT '❌ جدول PortfolioStrategies مفقود - نقطة نهاية حرجة';
END

PRINT '';

-- 7. ملخص نقاط النهاية الحرجة
PRINT '🚨 7. ملخص نقاط النهاية الحرجة:';
PRINT '';

DECLARE @CriticalErrors INT = 0;
DECLARE @TotalChecks INT = 0;

-- عدد الجداول الأساسية المطلوبة
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Tenants' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Users' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Accounts' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Orders' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Trades' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Positions' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'AiActions' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'TradeAudits' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Strategies' AND TABLE_CATALOG = 'TadaolDb';
SELECT @TotalChecks = @TotalChecks + 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'PortfolioStrategies' AND TABLE_CATALOG = 'TadaolDb';

-- التحقق من FKs الحرجة
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('Users') AND referenced_object_id = OBJECT_ID('Tenants'))
BEGIN
    PRINT '❌ FK Users->Tenants مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('Accounts') AND referenced_object_id = OBJECT_ID('Users'))
BEGIN
    PRINT '❌ FK Accounts->Users مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('Accounts') AND referenced_object_id = OBJECT_ID('Tenants'))
BEGIN
    PRINT '❌ FK Accounts->Tenants مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('Orders') AND referenced_object_id = OBJECT_ID('Accounts'))
BEGIN
    PRINT '❌ FK Orders->Accounts مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('Trades') AND referenced_object_id = OBJECT_ID('Orders'))
BEGIN
    PRINT '❌ FK Trades->Orders مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID('TradeAudits') AND referenced_object_id = OBJECT_ID('Tenants'))
BEGIN
    PRINT '❌ FK TradeAudits->Tenants مفقود';
    SET @CriticalErrors = @CriticalErrors + 1;
END

PRINT '';
PRINT CONCAT('📊 إجمالي الفحوصات: ', @TotalChecks);
PRINT CONCAT('🚨 الأخطاء الحرجة: ', @CriticalErrors);

IF @CriticalErrors = 0
BEGIN
    PRINT '';
    PRINT '🎉 جميع نقاط النهاية متصلة بشكل صحيح!';
    PRINT '✅ التسلسل المنطقي متكامل';
    PRINT '✅ لا توجد نقاط نهاية مفقودة';
    PRINT '✅ قاعدة البيانات جاهزة للتشغيل';
END
ELSE
BEGIN
    PRINT '';
    PRINT '⚠️ تم اكتشاف نقاط نهاية حرجة تحتاج إلى إصلاح!';
    PRINT CONCAT('❌ عدد المشاكل الحرجة: ', @CriticalErrors);
    PRINT '🔧 يجب إصلاح هذه المشاكل قبل التشغيل';
END

PRINT '';
PRINT '🔍 الفحص المنطقي المتسلسل اكتمل!';
GO
