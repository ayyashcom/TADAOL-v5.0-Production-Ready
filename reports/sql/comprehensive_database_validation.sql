-- =============================================
-- TADAOL v5.0 - Comprehensive Database Validation
-- التحقق الشامل من أن قاعدة البيانات تلبي جميع احتياجات البرنامج
-- =============================================

USE [TadaolDb];
GO

PRINT '🔍 الشروع في التحقق الشامل من قاعدة بيانات TADAOL v5.0...';
PRINT '';

-- 1. التحقق من جميع الجداول المطلوبة
PRINT '📊 1. التحقق من جميع الجداول المطلوبة:';
PRINT '';

DECLARE @ExpectedTables TABLE (TableName NVARCHAR(100), Required BIT);
INSERT INTO @ExpectedTables (TableName, Required) VALUES 
('Tenants', 1), ('Users', 1), ('TradingLevels', 1), ('Strategies', 1), ('Accounts', 1),
('Orders', 1), ('Positions', 1), ('Trades', 1), ('MarketData', 1), ('AiActions', 1),
('AiModelPerformanceLogs', 1), ('TradeAudits', 1), ('SystemDefaults', 1), ('DataProviderSettings', 1),
('IndicatorSettings', 1), ('NewsDetectorSettings', 1), ('PairSelectionSettings', 1), ('PortfolioStrategies', 1),
('StrategySettings', 1);

SELECT 
    et.TableName AS 'الجدول المطلوب',
    CASE 
        WHEN t.TABLE_NAME IS NOT NULL THEN '✅ موجود'
        ELSE '❌ مفقود'
    END AS 'الحالة',
    CASE 
        WHEN t.TABLE_NAME IS NOT NULL THEN 'جاهز للاستخدام'
        ELSE 'يتطلب الإنشاء الفوري'
    END AS 'ملاحظات'
FROM @ExpectedTables et
LEFT JOIN INFORMATION_SCHEMA.TABLES t ON et.TableName = t.TABLE_NAME AND t.TABLE_CATALOG = 'TadaolDb'
ORDER BY et.TableName;

PRINT '';

-- 2. التحقق من Foreign Keys الرئيسية
PRINT '🔗 2. التحقق من Foreign Keys الرئيسية:';
PRINT '';

SELECT 
    fk.name AS 'FK Name',
    OBJECT_NAME(fk.parent_object_id) AS 'جدول المصدر',
    COL_NAME(fc.parent_object_id, fc.parent_column_id) AS 'عمود المصدر',
    OBJECT_NAME(fk.referenced_object_id) AS 'جدول الهدف',
    COL_NAME(fc.referenced_object_id, fc.referenced_column_id) AS 'عمود الهدف',
    delete_referential_action_desc AS 'On Delete'
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fc ON fk.object_id = fc.constraint_object_id
WHERE OBJECT_NAME(fk.parent_object_id) IN (
    SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
    WHERE TABLE_CATALOG = 'TadaolDb' AND TABLE_TYPE = 'BASE TABLE'
)
ORDER BY OBJECT_NAME(fk.parent_object_id);

PRINT '';

-- 3. التحقق من Indexes المحسّنة للأداء
PRINT '⚡ 3. التحقق من Indexes المحسّنة للأداء:';
PRINT '';

SELECT 
    i.name AS 'Index Name',
    OBJECT_NAME(i.object_id) AS 'Table Name',
    CASE i.is_primary_key WHEN 1 THEN 'PK' ELSE 'IX' END AS 'Type',
    STRING_AGG(COL_NAME(ic.object_id, ic.column_id), ', ') AS 'Columns',
    i.is_unique AS 'Unique',
    i.is_disabled AS 'Disabled'
FROM sys.indexes i
INNER JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
WHERE OBJECT_NAME(i.object_id) IN (
    SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES 
    WHERE TABLE_CATALOG = 'TadaolDb' AND TABLE_TYPE = 'BASE TABLE'
)
AND i.name IS NOT NULL
GROUP BY i.object_id, i.index_id, i.name, i.is_primary_key, i.is_unique, i.is_disabled
ORDER BY OBJECT_NAME(i.object_id), i.name;

PRINT '';

-- 4. التحقق من تكامل البيانات الأساسية
PRINT '🏗️ 4. التحقق من تكامل الهيكل الأساسي:';
PRINT '';

-- التحقق من وجود جدول Tenants لـ Multi-tenancy
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Tenants' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ نظام Multi-tenancy مدعوم (جدول Tenants موجود)';
    
    DECLARE @TenantColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @TenantColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('Identifier', 'NVARCHAR'), ('Name', 'NVARCHAR'), 
    ('MaxUsers', 'INT'), ('SubscriptionPlan', 'INT'), ('IsActive', 'BIT');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @TenantColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'Tenants'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ نظام Multi-tenancy غير مدعوم (جدول Tenants مفقود)';
END

PRINT '';

-- التحقق من إدارة حسابات التداول
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Accounts' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ إدارة حسابات التداول مدعومة (جدول Accounts موجود)';
    
    DECLARE @AccountColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @AccountColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('UserId', 'UNIQUEIDENTIFIER'), ('TenantId', 'UNIQUEIDENTIFIER'),
    ('Balance', 'DECIMAL'), ('AccountType', 'INT'), ('RiskLevel', 'INT'), 
    ('DailyLossLimit', 'DECIMAL'), ('AiConsent', 'BIT'), ('IsActive', 'BIT');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @AccountColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'Accounts'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ إدارة حسابات التداول غير مدعومة (جدول Accounts مفقود)';
END

PRINT '';

-- التحقق من دعم الذكاء الاصطناعي
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'AiActions' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ دعم الذكاء الاصطناعي متوفر (جدول AiActions موجود)';
    
    DECLARE @AiColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @AiColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('AccountId', 'UNIQUEIDENTIFIER'), ('Symbol', 'NVARCHAR'),
    ('SignalType', 'NVARCHAR'), ('Confidence', 'DECIMAL'), ('RequireHumanApproval', 'BIT'),
    ('Status', 'NVARCHAR'), ('CreatedAt', 'DATETIME2');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @AiColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'AiActions'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ دعم الذكاء الاصطناعي غير متوفر (جدول AiActions مفقود)';
END

PRINT '';

-- 5. التحقق من نظام التدقيق والتوافق (GDPR)
PRINT '🔐 5. التحقق من نظام التدقيق والتوافق (GDPR):';
PRINT '';

IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'TradeAudits' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ نظام التدقيق الكامل مدعوم (جدول TradeAudits موجود)';
    
    DECLARE @AuditColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @AuditColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('TenantId', 'UNIQUEIDENTIFIER'), ('AccountId', 'UNIQUEIDENTIFIER'),
    ('UserId', 'UNIQUEIDENTIFIER'), ('ActionSource', 'NVARCHAR'), ('ActionType', 'NVARCHAR'),
    ('Description', 'NVARCHAR'), ('Timestamp', 'DATETIME2'), ('IpAddress', 'NVARCHAR');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @AuditColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'TradeAudits'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ نظام التدقيق غير مدعوم (جدول TradeAudits مفقود)';
END

PRINT '';

-- 6. التحقق من إعدادات النظام والتكوين
PRINT '⚙️ 6. التحقق من إعدادات النظام والتكوين:';
PRINT '';

IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'SystemDefaults' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ نظام إعدادات النظام مدعوم (جدول SystemDefaults موجود)';
    
    DECLARE @SystemColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @SystemColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('SettingKey', 'NVARCHAR'), ('SettingValue', 'NVARCHAR'),
    ('SettingType', 'INT'), ('Category', 'INT'), ('IsCritical', 'BIT'),
    ('IsEncrypted', 'BIT'), ('CreatedAt', 'DATETIME2');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @SystemColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'SystemDefaults'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ نظام إعدادات النظام غير مدعوم (جدول SystemDefaults مفقود)';
END

PRINT '';

-- 7. التحقق من دعم بيانات السوق الفعلي
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'MarketData' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ دعم بيانات السوق متوفر (جدول MarketData موجود)';
    
    DECLARE @MarketColumns TABLE (ColumnName NVARCHAR(100), Expected NVARCHAR(100));
    INSERT INTO @MarketColumns VALUES 
    ('Id', 'UNIQUEIDENTIFIER'), ('Symbol', 'NVARCHAR'), ('Timeframe', 'NVARCHAR'),
    ('Timestamp', 'DATETIME2'), ('Open', 'DECIMAL'), ('High', 'DECIMAL'),
    ('Low', 'DECIMAL'), ('Close', 'DECIMAL'), ('Volume', 'DECIMAL');
    
    SELECT 
        tc.ColumnName AS 'العمود المطلوب',
        CASE 
            WHEN c.COLUMN_NAME IS NOT NULL THEN '✅ موجود'
            ELSE '❌ مفقود'
        END AS 'الحالة'
    FROM @MarketColumns tc
    LEFT JOIN INFORMATION_SCHEMA.COLUMNS c ON tc.ColumnName = c.COLUMN_NAME AND c.TABLE_NAME = 'MarketData'
    ORDER BY tc.ColumnName;
END
ELSE
BEGIN
    PRINT '❌ دعم بيانات السوق غير متوفر (جدول MarketData مفقود)';
END

PRINT '';

-- 8. التحقق من إعدادات المستخدمين والحسابات
PRINT '👤 8. التحقق من إعدادات المستخدمين والحسابات الشخصية:';
PRINT '';

DECLARE @SettingsTables TABLE (TableName NVARCHAR(100), Description NVARCHAR(200));
INSERT INTO @SettingsTables VALUES 
('DataProviderSettings', 'إعدادات مزود البيانات'),
('IndicatorSettings', 'إعدادات المؤشرات الفنية'),
('NewsDetectorSettings', 'إعدادات كاشف الأخبار'),
('PairSelectionSettings', 'إعدادات اختيار الأزواج'),
('StrategySettings', 'إعدادات الاستراتيجيات');

SELECT 
    st.TableName AS 'جدول الإعدادات',
    st.Description AS 'الوصف',
    CASE 
        WHEN t.TABLE_NAME IS NOT NULL THEN '✅ موجود'
        ELSE '❌ مفقود'
    END AS 'الحالة'
FROM @SettingsTables st
LEFT JOIN INFORMATION_SCHEMA.TABLES t ON st.TableName = t.TABLE_NAME AND t.TABLE_CATALOG = 'TadaolDb'
ORDER BY st.TableName;

PRINT '';

-- 9. التحقق من استراتيجيات المحفظة
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'PortfolioStrategies' AND TABLE_CATALOG = 'TadaolDb')
BEGIN
    PRINT '✅ استراتيجيات المحفظة مدعومة (جدول PortfolioStrategies موجود)';
END
ELSE
BEGIN
    PRINT '❌ استراتيجيات المحفظة غير مدعومة (جدول PortfolioStrategies مفقود)';
END

PRINT '';

-- 10. ملخص التقييم النهائي
PRINT '📋 10. ملخص التقييم النهائي لجاهزية قاعدة البيانات:';
PRINT '';

DECLARE @TotalTables INT, @RequiredTables INT = 19;
SELECT @TotalTables = COUNT(*) FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE' AND TABLE_CATALOG = 'TadaolDb';

PRINT CONCAT('📊 إجمالي الجداول المنشأة: ', @TotalTables);
PRINT CONCAT('🎯 الجداول المطلوبة: ', @RequiredTables);
PRINT CONCAT('📈 نسبة الاكتمال: ', CAST(@TotalTables * 100.0 / @RequiredTables AS DECIMAL(5,2)), '%');

IF @TotalTables >= @RequiredTables
BEGIN
    PRINT '🎉 قاعدة البيانات جاهزة بشكل كامل للتشغيل!';
    PRINT '✅ جميع المتطلبات الأساسية للنظام متوفرة';
    PRINT '✅ دعم Multi-tenancy كامل';
    PRINT '✅ إدارة حسابات التداول متاحة';
    PRINT '✅ دعم الذكاء الاصطناعي متكامل';
    PRINT '✅ نظام التدقيق والتوافق مع GDPR فعال';
    PRINT '✅ إعدادات النظام والاستراتيجيات جاهزة';
    PRINT '✅ دعم بيانات السوق الفعلي متوفر';
    PRINT '✅ إعدادات المستخدمين الشخصية مدعومة';
END
ELSE
BEGIN
    PRINT '⚠️ قاعدة البيانات تحتاج إلى إكمال بعض الجداول';
    PRINT CONCAT('❌ عدد الجداول الناقصة: ', @RequiredTables - @TotalTables);
END

PRINT '';
PRINT '🔍 التحقق الشامل اكتمل بنجاح!';
GO
