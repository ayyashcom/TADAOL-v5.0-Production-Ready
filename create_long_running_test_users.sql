-- إنشاء 10 مستخدمين تجريبيين لمرحلة التشغيل التجريبي الطويل
-- 5 Demo + 3 Testnet + 2 Live

-- التأكد من وجود الجداول
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Users')
BEGIN
    CREATE TABLE Users (
        Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        Username NVARCHAR(50) UNIQUE NOT NULL,
        Email NVARCHAR(100) UNIQUE NOT NULL,
        PasswordHash NVARCHAR(255) NOT NULL,
        FirstName NVARCHAR(50),
        LastName NVARCHAR(50),
        IsActive BIT DEFAULT 1,
        CreatedAt DATETIME2 DEFAULT GETUTCDATE(),
        UpdatedAt DATETIME2 DEFAULT GETUTCDATE()
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AccountSettings')
BEGIN
    CREATE TABLE AccountSettings (
        Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        UserId UNIQUEIDENTIFIER FOREIGN KEY REFERENCES Users(Id),
        TradingMode NVARCHAR(20) NOT NULL, -- Demo, Testnet, Live
        RiskPercentage DECIMAL(5,2) NOT NULL,
        StrategyId UNIQUEIDENTIFIER NOT NULL,
        TelegramChatId BIGINT NOT NULL,
        MaxDailyTrades INT DEFAULT 10,
        MaxPositions INT DEFAULT 5,
        StopLossPercentage DECIMAL(5,2) DEFAULT 2.0,
        TakeProfitPercentage DECIMAL(5,2) DEFAULT 4.0,
        IsTelegramEnabled BIT DEFAULT 1,
        CreatedAt DATETIME2 DEFAULT GETUTCDATE(),
        UpdatedAt DATETIME2 DEFAULT GETUTCDATE()
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'TradingStrategies')
BEGIN
    CREATE TABLE TradingStrategies (
        Id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        Name NVARCHAR(100) NOT NULL,
        Description NVARCHAR(500),
        Timeframe NVARCHAR(10) NOT NULL,
        IsActive BIT DEFAULT 1,
        CreatedAt DATETIME2 DEFAULT GETUTCDATE()
    );
END

-- إدخال الاستراتيجيات الأساسية
IF NOT EXISTS (SELECT * FROM TradingStrategies WHERE Name = 'Scalping 1m')
BEGIN
    INSERT INTO TradingStrategies (Id, Name, Description, Timeframe) VALUES
    ('11111111-1111-1111-1111-111111111111', 'Scalping 1m', 'استراتيجية سكالبينغ سريعة على دقيقة واحدة', '1m'),
    ('22222222-2222-2222-2222-222222222222', 'Swing 4h', 'استراتيجية سوينغ تريدنج على 4 ساعات', '4h'),
    ('33333333-3333-3333-3333-333333333333', 'Scalping 5m', 'استراتيجية سكالبينغ متوسطة على 5 دقائق', '5m'),
    ('44444444-4444-4444-4444-444444444444', 'Day Trading', 'استراتيجية تداول يومي', '1h'),
    ('55555555-5555-5555-5555-555555555555', 'Position Trading', 'استراتيجية تداول طويلة الأجل', '1d');
END

-- إنشاء المستخدمين التجريبيين
DECLARE @UserId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId6 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId7 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId9 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId10 UNIQUEIDENTIFIER = NEWID();

-- حذف المستخدمين التجريبيين القدامى إن وجدوا
DELETE FROM AccountSettings WHERE UserId IN (
    SELECT Id FROM Users WHERE Username LIKE 'trader.%'
);
DELETE FROM Users WHERE Username LIKE 'trader.%';

-- إدخال المستخدمين الجدد
INSERT INTO Users (Id, Username, Email, PasswordHash, FirstName, LastName) VALUES
(@UserId1, 'trader.demo1', 'demo1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'محمد', 'أحمد'),
(@UserId2, 'trader.demo2', 'demo2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'أحمد', 'محمد'),
(@UserId3, 'trader.demo3', 'demo3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'علي', 'حسن'),
(@UserId4, 'trader.demo4', 'demo4@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'حسن', 'علي'),
(@UserId5, 'trader.demo5', 'demo5@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'خالد', 'سعد'),
(@UserId6, 'trader.test1', 'test1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'سعد', 'خالد'),
(@UserId7, 'trader.test2', 'test2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'يوسف', 'ابراهيم'),
(@UserId8, 'trader.test3', 'test3@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'ابراهيم', 'يوسف'),
(@UserId9, 'trader.live1', 'live1@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'عمر', 'عبدالله'),
(@UserId10, 'trader.live2', 'live2@tadaol.com', 'AQAAAAEAACcQAAAAEKqgkTJF7gJ9m8g2m8g2m8g2m8g2m8g2m8g2m8g2m8g', 'عبدالله', 'عمر');

-- إعدادات حسابات المستخدمين
INSERT INTO AccountSettings (UserId, TradingMode, RiskPercentage, StrategyId, TelegramChatId, MaxDailyTrades, MaxPositions, StopLossPercentage, TakeProfitPercentage, IsTelegramEnabled) VALUES
-- مستخدمي Demo (5)
(@UserId1, 'Demo', 1.0, '11111111-1111-1111-1111-111111111111', 123456789, 20, 10, 1.5, 3.0, 1),
(@UserId2, 'Demo', 3.0, '22222222-2222-2222-2222-222222222222', 987654321, 15, 8, 2.0, 4.0, 1),
(@UserId3, 'Demo', 2.0, '33333333-3333-3333-3333-333333333333', 111222333, 25, 12, 1.8, 3.5, 1),
(@UserId4, 'Demo', 1.5, '44444444-4444-4444-4444-444444444444', 444555666, 18, 9, 2.2, 4.5, 1),
(@UserId5, 'Demo', 2.5, '55555555-5555-5555-5555-555555555555', 777888999, 30, 15, 2.5, 5.0, 1),
-- مستخدمي Testnet (3)
(@UserId6, 'Testnet', 2.0, '11111111-1111-1111-1111-111111111111', 111222333, 12, 6, 1.5, 3.0, 1),
(@UserId7, 'Testnet', 2.5, '33333333-3333-3333-3333-333333333333', 555666777, 20, 10, 2.0, 4.0, 1),
(@UserId8, 'Testnet', 1.8, '22222222-2222-2222-2222-222222222222', 888999000, 15, 8, 1.8, 3.6, 1),
-- مستخدمي Live (2)
(@UserId9, 'Live', 0.8, '11111111-1111-1111-1111-111111111111', 555666777, 5, 3, 1.0, 2.0, 1),
(@UserId10, 'Live', 1.2, '33333333-3333-3333-3333-333333333333', 999888777, 8, 4, 1.2, 2.4, 1);

-- عرض النتائج
SELECT 
    u.Username,
    u.Email,
    a.TradingMode,
    a.RiskPercentage,
    ts.Name AS StrategyName,
    a.TelegramChatId,
    a.MaxDailyTrades,
    a.MaxPositions,
    a.StopLossPercentage,
    a.TakeProfitPercentage,
    a.IsTelegramEnabled
FROM Users u
JOIN AccountSettings a ON u.Id = a.UserId
JOIN TradingStrategies ts ON a.StrategyId = ts.Id
WHERE u.Username LIKE 'trader.%'
ORDER BY a.TradingMode, u.Username;

PRINT 'تم إنشاء 10 مستخدمين تجريبيين بنجاح:';
PRINT '- 5 مستخدمين Demo';
PRINT '- 3 مستخدمين Testnet';
PRINT '- 2 مستخدمين Live';
PRINT 'كل مستخدم له إعدادات فريدة وإشعارات Telegram خاصة';
