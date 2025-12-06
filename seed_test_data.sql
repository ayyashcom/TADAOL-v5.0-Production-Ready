-- ==========================================
-- سكريبت إضافة بيانات اختبار للمهمة 12.0
-- ==========================================

USE TadaolDb;
GO

-- 1. إضافة Tenant (مع جميع الأعمدة الإلزامية)
DECLARE @TenantId UNIQUEIDENTIFIER = NEWID();
INSERT INTO Tenants (
    Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, 
    MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt
)
VALUES (
    @TenantId, 'TENANT-TEST-001', 'Test Tenant', 'Tenant for Task 12.0 Testing', 
    100, 10, 1000000.00, 1, 0, GETUTCDATE(), GETUTCDATE()
);

PRINT '✅ Tenant created: ' + CAST(@TenantId AS VARCHAR(MAX));

-- 2. إضافة User مع AiConsent = 1
DECLARE @UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO Users (
    Id, TenantId, Email, PasswordHash, FirstName, LastName, 
    Role, AiConsent, IsActive, CreatedAt, UpdatedAt, EmailVerified,
    PreferredLanguage, Timezone
)
VALUES (
    @UserId, @TenantId, 'testadmin@tadaol.com', 
    'AQAAAAEAAYagAAAAEK4dKLlrxZeJ5HlL9qVdJ0dXmVjh8vQvUgZkQYTp4Q2qN8V8X2L0Q5LZ7lW3qQ==',
    'Test', 'Admin', 1, 1, 1, GETUTCDATE(), GETUTCDATE(), 1,
    'ar', 'UTC'
);

PRINT '✅ User created: ' + CAST(@UserId AS VARCHAR(MAX));
PRINT '   Email: testadmin@tadaol.com';
PRINT '   AiConsent: 1 (فعّال)';

-- 3. إضافة Account مع AiConsent = 1
DECLARE @AccountId UNIQUEIDENTIFIER = NEWID();
INSERT INTO Accounts (
    Id, UserId, TenantId, Name, AccountType, Balance, Currency, 
    AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions,
    RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, WinRate
)
VALUES (
    @AccountId, @UserId, @TenantId, 'Test Trading Account', 1, -- 1 = Live
    10000.00, 'USDT', 1, 1, 500.00, 5000.00, 10,
    1, GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0
);

PRINT '✅ Account created: ' + CAST(@AccountId AS VARCHAR(MAX));
PRINT '   Name: Test Trading Account';
PRINT '   Balance: 10000.00 USDT';
PRINT '   AiConsent: 1 (فعّال)';

-- 4. التحقق من البيانات المُدرجة
PRINT '';
PRINT '================================================';
PRINT '📊 Verification Results:';
PRINT '================================================';

SELECT 'Tenants' AS TableName, COUNT(*) AS Count FROM Tenants
UNION ALL
SELECT 'Users', COUNT(*) FROM Users
UNION ALL
SELECT 'Accounts', COUNT(*) FROM Accounts;

-- 5. عرض بيانات المستخدم
PRINT '';
PRINT '👤 User Details:';
SELECT 
    Id,
    Email,
    FirstName + ' ' + LastName AS FullName,
    CASE WHEN AiConsent = 1 THEN 'نعم ✅' ELSE 'لا ❌' END AS AiConsent,
    CASE WHEN IsActive = 1 THEN 'نشط' ELSE 'معطّل' END AS Status
FROM Users 
WHERE Email = 'testadmin@tadaol.com';

-- 6. عرض بيانات الحساب
PRINT '';
PRINT '💰 Account Details:';
SELECT 
    Id,
    Name,
    Balance,
    Currency,
    CASE WHEN AiConsent = 1 THEN 'نعم ✅' ELSE 'لا ❌' END AS AiConsent,
    CASE WHEN IsActive = 1 THEN 'نشط' ELSE 'معطّل' END AS Status
FROM Accounts 
WHERE Name = 'Test Trading Account';

PRINT '';
PRINT '========== ✅ بيانات الاختبار تمت إضافتها بنجاح ✅ ==========';
