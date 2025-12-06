-- Create a simple registration endpoint for testing
-- This will add a stored procedure to handle user registration

USE tadaol_db;
GO

-- Create stored procedure for user registration
CREATE OR ALTER PROCEDURE sp_RegisterUser
    @Email NVARCHAR(255),
    @Password NVARCHAR(255),
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Role NVARCHAR(50) = 'Trader'
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TenantId UNIQUEIDENTIFIER = NEWID();
    DECLARE @UserId UNIQUEIDENTIFIER = NEWID();
    DECLARE @AccountId UNIQUEIDENTIFIER = NEWID();
    DECLARE @TenantIdentifier NVARCHAR(50) = 'TENANT-' + REPLACE(NEWID(), '-', '');
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Create tenant
        INSERT INTO Tenants (Id, Identifier, Name, Description, MaxUsers, MaxAccountsPerUser, MaxTotalBalance, IsActive, SubscriptionPlan, CreatedAt, UpdatedAt)
        VALUES (@TenantId, @TenantIdentifier, @FirstName + ' ' + @LastName + ' Tenant', 'Tenant for ' + @Email, 10, 5, 100000.00, 1, 1, GETUTCDATE(), GETUTCDATE());
        
        -- Create user
        INSERT INTO Users (
            Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName, 
            AiConsent, IsActive, CreatedAt, UpdatedAt, EmailConfirmed, 
            PreferredLanguage, Timezone, PhoneNumberConfirmed, LockoutEnabled, 
            AccessFailedCount, TwoFactorEnabled, IsExpertMode
        )
        VALUES (
            @UserId, @TenantId, @Email, UPPER(@Email), @Password, @FirstName, @LastName,
            1, 1, GETUTCDATE(), GETUTCDATE(), 1,
            'ar', 'UTC', 0, 0, 0, 0, 0
        );
        
        -- Create account
        INSERT INTO Accounts (
            Id, UserId, TenantId, Name, AccountType, Balance, Currency, 
            AiConsent, IsActive, DailyLossLimit, MaxPositionSize, MaxOpenPositions, 
            RiskLevel, CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, 
            WinRate, UseTestnet, IsSettingsOverridden
        )
        VALUES (
            @AccountId, @UserId, @TenantId, @FirstName + ' Account', 
            CASE WHEN @Role = 'Admin' THEN 0 ELSE 1 END, -- AccountType: 0=Demo, 1=Live
            CASE WHEN @Role = 'Admin' THEN 50000.00 ELSE 10000.00 END, -- Balance
            'USDT', 1, 1, 
            CASE WHEN @Role = 'Admin' THEN 5000.00 ELSE 1000.00 END, -- DailyLossLimit
            CASE WHEN @Role = 'Admin' THEN 25000.00 ELSE 5000.00 END, -- MaxPositionSize
            CASE WHEN @Role = 'Admin' THEN 20 ELSE 10 END, -- MaxOpenPositions
            CASE WHEN @Role = 'Admin' THEN 1 ELSE 2 END, -- RiskLevel
            GETUTCDATE(), GETUTCDATE(), 0.00, 0, 0.0, 
            CASE WHEN @Role = 'Admin' THEN 0 ELSE 1 END, -- UseTestnet
            0
        );
        
        COMMIT TRANSACTION;
        
        -- Return success result
        SELECT 
            1 AS Success,
            @UserId AS UserId,
            @TenantId AS TenantId,
            @AccountId AS AccountId,
            @Email AS Email,
            @FirstName + ' ' + @LastName AS FullName,
            @Role AS Role,
            'User registered successfully' AS Message;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        -- Return error result
        SELECT 
            0 AS Success,
            NULL AS UserId,
            NULL AS TenantId,
            NULL AS AccountId,
            @Email AS Email,
            NULL AS FullName,
            @Role AS Role,
            ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

PRINT '✅ Registration stored procedure created successfully';
