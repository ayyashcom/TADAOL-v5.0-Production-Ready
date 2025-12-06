-- Create stored procedure for user registration
CREATE OR ALTER PROCEDURE sp_RegisterUser
    @Email NVARCHAR(256),
    @Password NVARCHAR(256),
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Role NVARCHAR(50) = 'Trader'
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @UserId UNIQUEIDENTIFIER = NEWID();
    DECLARE @TenantId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM Tenants);
    DECLARE @AccountId UNIQUEIDENTIFIER = NEWID();
    DECLARE @NormalizedEmail NVARCHAR(256) = UPPER(@Email);
    DECLARE @PasswordHash NVARCHAR(MAX) = @Password; -- Simple for now, should be hashed in production
    DECLARE @FullName NVARCHAR(200) = @FirstName + ' ' + @LastName;
    DECLARE @Success BIT = 0;
    DECLARE @Message NVARCHAR(500) = '';
    
    BEGIN TRY
        -- Check if email already exists
        IF EXISTS (SELECT 1 FROM Users WHERE Email = @Email)
        BEGIN
            SET @Success = 0;
            SET @Message = 'Email already exists';
            
            SELECT 
                @Success as Success,
                NULL as UserId,
                NULL as TenantId,
                NULL as AccountId,
                @Email as Email,
                NULL as FullName,
                @Role as Role,
                @Message as Message;
            
            RETURN;
        END
        
        -- Insert user
        INSERT INTO Users (
            Id, TenantId, Email, NormalizedEmail, PasswordHash, FirstName, LastName,
            EmailConfirmed, PhoneNumberConfirmed, TwoFactorEnabled, AiConsent, IsActive,
            CreatedAt, UpdatedAt, IsExpertMode, AccessFailedCount, LockoutEnabled,
            UserName, NormalizedUserName
        ) VALUES (
            @UserId, @TenantId, @Email, @NormalizedEmail, @PasswordHash, @FirstName, @LastName,
            1, 0, 0, 1, 1,
            GETDATE(), GETDATE(), 0, 0, 1,
            @Email, @NormalizedEmail
        );
        
        -- Insert account with all required fields
        INSERT INTO Accounts (
            Id, UserId, TenantId, Name, AccountType, Balance, Currency, AiConsent, IsActive,
            DailyLossLimit, MaxPositionSize, MaxOpenPositions, RiskLevel,
            CreatedAt, UpdatedAt, TotalProfitLoss, TotalTrades, WinRate,
            TradingMode, UseTestnet, BinanceApiKey, BinanceApiSecret, ExchangeApiUrl, WebSocketUrl,
            AccountSettingsJson, TradingConfigJson, RiskSettingsJson, NotificationPrefsJson,
            IsSettingsOverridden, SettingsOverrideRequestedAt, SettingsOverrideApprovedAt, SettingsOverrideApprovedBy
        ) VALUES (
            @AccountId, @UserId, @TenantId, @FullName + ' Account', 0, 10000.0, 'USDT', 1, 1,
            1000.0, 5000.0, 10, 2,
            GETDATE(), GETDATE(), 0.0, 0, 0.0,
            'Demo', 1, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            0, NULL, NULL, NULL
        );
        
        -- Insert user role
        INSERT INTO UserRoles (UserId, RoleId)
        SELECT @UserId, Id FROM Roles WHERE Name = @Role;
        
        SET @Success = 1;
        SET @Message = 'User registered successfully';
        
        SELECT 
            @Success as Success,
            @UserId as UserId,
            @TenantId as TenantId,
            @AccountId as AccountId,
            @Email as Email,
            @FullName as FullName,
            @Role as Role,
            @Message as Message;
            
    END TRY
    BEGIN CATCH
        SET @Success = 0;
        SET @Message = ERROR_MESSAGE();
        
        SELECT 
            @Success as Success,
            NULL as UserId,
            NULL as TenantId,
            NULL as AccountId,
            @Email as Email,
            NULL as FullName,
            @Role as Role,
            @Message as Message;
    END CATCH
END
