using Xunit;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Tests.ValueObjects;

public class MoneyTests
{
    [Fact]
    public void Money_Constructor_WithValidData_ShouldSucceed()
    {
        // Arrange
        var amount = 1000m;
        var currency = "USD";

        // Act
        var money = new Money(amount, currency);

        // Assert
        Assert.Equal(amount, money.Amount);
        Assert.Equal(currency, money.Currency);
    }

    [Fact]
    public void Money_Constructor_WithDefaultCurrency_ShouldUseUSD()
    {
        // Arrange
        var amount = 1000m;

        // Act
        var money = new Money(amount);

        // Assert
        Assert.Equal(amount, money.Amount);
        Assert.Equal("USD", money.Currency);
    }

    [Fact]
    public void Money_Addition_ShouldReturnCorrectSum()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(500m, "USD");

        // Act
        var result = money1 + money2;

        // Assert
        Assert.Equal(1500m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }

    [Fact]
    public void Money_Subtraction_ShouldReturnCorrectDifference()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(300m, "USD");

        // Act
        var result = money1 - money2;

        // Assert
        Assert.Equal(700m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }

    [Fact]
    public void Money_Multiplication_ShouldReturnCorrectProduct()
    {
        // Arrange
        var money = new Money(1000m, "USD");
        var multiplier = 2.5m;

        // Act
        var result = money * multiplier;

        // Assert
        Assert.Equal(2500m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }

    [Fact]
    public void Money_Division_ShouldReturnCorrectQuotient()
    {
        // Arrange
        var money = new Money(1000m, "USD");
        var divisor = 4m;

        // Act
        var result = money / divisor;

        // Assert
        Assert.Equal(250m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }

    [Fact]
    public void Money_Equality_WithSameAmountAndCurrency_ShouldReturnTrue()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(1000m, "USD");

        // Act
        var result = money1 == money2;

        // Assert
        Assert.True(result);
    }

    [Fact]
    public void Money_Equality_WithDifferentAmount_ShouldReturnFalse()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(500m, "USD");

        // Act
        var result = money1 == money2;

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Money_Equality_WithDifferentCurrency_ShouldReturnFalse()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(1000m, "EUR");

        // Act
        var result = money1 == money2;

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Money_Inequality_WithSameAmountAndCurrency_ShouldReturnFalse()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(1000m, "USD");

        // Act
        var result = money1 != money2;

        // Assert
        Assert.False(result);
    }

    [Fact]
    public void Money_RecordEquality_ShouldWorkCorrectly()
    {
        // Arrange
        var money1 = new Money(1000m, "USD");
        var money2 = new Money(1000m, "USD");
        var money3 = new Money(1000m, "EUR");

        // Act & Assert
        Assert.Equal(money1, money2); // Same amount and currency
        Assert.NotEqual(money1, money3); // Same amount, different currency
    }

    [Fact]
    public void Money_ToString_ShouldReturnFormattedString()
    {
        // Arrange
        var money = new Money(1000.50m, "USD");

        // Act
        var result = money.ToString();

        // Assert
        Assert.Equal("Money { Amount = 1000.50, Currency = USD }", result);
    }

    [Fact]
    public void Money_Deconstruction_ShouldWork()
    {
        // Arrange
        var money = new Money(1000m, "USD");

        // Act
        var (amount, currency) = money;

        // Assert
        Assert.Equal(1000m, amount);
        Assert.Equal("USD", currency);
    }

    [Fact]
    public void Money_WithPatternMatching_ShouldWork()
    {
        // Arrange
        var money = new Money(1000m, "USD");

        // Act & Assert
        var result = money switch
        {
            Money(var amount, "USD") => amount,
            _ => 0m
        };

        Assert.Equal(1000m, result);
    }

    [Fact]
    public void Money_WithNegativeAmount_ShouldWork()
    {
        // Arrange & Act
        var money = new Money(-1000m, "USD");

        // Assert
        Assert.Equal(-1000m, money.Amount);
        Assert.Equal("USD", money.Currency);
    }

    [Fact]
    public void Money_WithZeroAmount_ShouldWork()
    {
        // Arrange & Act
        var money = new Money(0m, "USD");

        // Assert
        Assert.Equal(0m, money.Amount);
        Assert.Equal("USD", money.Currency);
    }

    [Fact]
    public void Money_DifferentCurrencies_ShouldNotBeEqual()
    {
        // Arrange
        var usdMoney = new Money(1000m, "USD");
        var eurMoney = new Money(1000m, "EUR");

        // Act & Assert
        Assert.False(usdMoney == eurMoney);
        Assert.True(usdMoney != eurMoney);
    }

    [Fact]
    public void Money_ComplexOperations_ShouldWork()
    {
        // Arrange
        var initialMoney = new Money(1000m, "USD");
        var addition = new Money(500m, "USD");
        var subtraction = new Money(200m, "USD");

        // Act
        var result = initialMoney + addition - subtraction;

        // Assert
        Assert.Equal(1300m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }

    [Fact]
    public void Money_ChainedOperations_ShouldWork()
    {
        // Arrange
        var money = new Money(1000m, "USD");

        // Act
        var result = ((money + new Money(500m, "USD")) * 0.9m) / 2m;

        // Assert
        Assert.Equal(675m, result.Amount);
        Assert.Equal("USD", result.Currency);
    }
}
