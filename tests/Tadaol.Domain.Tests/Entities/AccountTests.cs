using Xunit;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Tests.Entities;

public class AccountTests
{
    [Fact]
    public void Account_Constructor_WithValidData_ShouldSucceed()
    {
        // Arrange
        var userId = Guid.NewGuid().ToString();
        var tenantId = Guid.NewGuid();
        var accountName = "Test Account";

        // Act
        var account = new Account(userId, tenantId, accountName);

        // Assert
        Assert.NotNull(account);
        Assert.Equal(userId, account.UserId);
        Assert.Equal(tenantId, account.TenantId);
        Assert.Equal(accountName, account.Name);
        Assert.Equal(0m, account.Balance);
        Assert.True(account.IsActive);
        Assert.True(account.CreatedAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Account_Constructor_WithEmptyName_ShouldNotThrow()
    {
        // Arrange
        var userId = Guid.NewGuid().ToString();
        var tenantId = Guid.NewGuid();

        // Act & Assert - Account entity allows empty name
        var account = new Account(userId, tenantId, "");
        Assert.NotNull(account);
    }

    [Fact]
    public void Account_CanWithdraw_WithSufficientFunds_ShouldReturnTrue()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);

        // Act
        var result = account.CanWithdraw(500m);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void Account_CanWithdraw_WithInsufficientFunds_ShouldReturnFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);

        // Act
        var result = account.CanWithdraw(1500m);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Account_CanPlaceOrder_WithSufficientBalance_ShouldReturnTrue()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);

        // Act
        var result = account.CanPlaceOrder(500m);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void Account_CanPlaceOrder_WithInsufficientBalance_ShouldReturnFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);

        // Act
        var result = account.CanPlaceOrder(1500m);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Account_CanOpenPosition_WithinLimits_ShouldReturnTrue()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act
        var result = account.CanOpenPosition(5000m, 5);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void Account_CanOpenPosition_ExceedingPositionLimit_ShouldReturnFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act
        var result = account.CanOpenPosition(5000m, 15);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Account_CanOpenPosition_ExceedingSizeLimit_ShouldReturnFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act
        var result = account.CanOpenPosition(15000m, 5);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Account_Deposit_WithValidAmount_ShouldIncreaseBalance()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        var depositAmount = 500m;
        var originalBalance = account.Balance;

        // Act
        account.Deposit(depositAmount, "Test deposit");

        // Assert
        Assert.Equal(originalBalance + depositAmount, account.Balance);
    }

    [Fact]
    public void Account_Deposit_WithNegativeAmount_ShouldThrowException()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act & Assert
        Assert.Throws<ArgumentException>(() => account.Deposit(-100m));
    }

    [Fact]
    public void Account_Withdraw_WithValidAmount_ShouldDecreaseBalance()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);
        var withdrawAmount = 300m;
        var originalBalance = account.Balance;

        // Act
        account.Withdraw(withdrawAmount, "Test withdrawal");

        // Assert
        Assert.Equal(originalBalance - withdrawAmount, account.Balance);
    }

    [Fact]
    public void Account_Withdraw_WithInsufficientFunds_ShouldThrowException()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);

        // Act & Assert
        Assert.Throws<InvalidOperationException>(() => account.Withdraw(1500m));
    }

    [Fact]
    public void Account_Activate_ShouldSetIsActiveToTrue()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deactivate("Test deactivation");

        // Act
        account.Activate();

        // Assert
        Assert.True(account.IsActive);
        Assert.Equal("Account activated", account.Notes);
    }

    [Fact]
    public void Account_Deactivate_ShouldSetIsActiveToFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act
        account.Deactivate("Test deactivation");

        // Assert
        Assert.False(account.IsActive);
        Assert.Contains("Account deactivated: Test deactivation", account.Notes);
    }

    [Fact]
    public void Account_GrantAiConsent_ShouldSetAiConsentToTrue()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");

        // Act
        account.GrantAiConsent();

        // Assert
        Assert.True(account.AiConsent);
    }

    [Fact]
    public void Account_RevokeAiConsent_ShouldSetAiConsentToFalse()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.GrantAiConsent();

        // Act
        account.RevokeAiConsent();

        // Assert
        Assert.False(account.AiConsent);
    }

    [Fact]
    public void Account_UpdateTradeStats_ShouldUpdateStatistics()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        var profitLoss = 100m;

        // Act
        account.UpdateTradeStats(profitLoss);

        // Assert
        Assert.Equal(profitLoss, account.TotalProfitLoss);
        Assert.Equal(1, account.TotalTrades);
        Assert.NotNull(account.LastTradeAt);
    }

    [Fact]
    public void Account_GetSummary_ShouldReturnCorrectSummary()
    {
        // Arrange
        var account = new Account(Guid.NewGuid().ToString(), Guid.NewGuid(), "Test Account");
        account.Deposit(1000m);
        account.UpdateTradeStats(100m);

        // Act
        var summary = account.GetSummary();

        // Assert
        Assert.Equal(account.Id, summary.Id);
        Assert.Equal(account.Name, summary.Name);
        Assert.Equal(account.Balance, summary.Balance);
        Assert.Equal(account.Currency, summary.Currency);
        Assert.Equal(account.AccountType, summary.AccountType);
        Assert.Equal(account.IsActive, summary.IsActive);
        Assert.Equal(account.TotalProfitLoss, summary.TotalProfitLoss);
        Assert.Equal(account.TotalTrades, summary.TotalTrades);
    }
}
