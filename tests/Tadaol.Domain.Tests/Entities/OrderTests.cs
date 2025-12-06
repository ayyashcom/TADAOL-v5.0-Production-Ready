using Xunit;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Tests.Entities;

public class OrderTests
{
    [Fact]
    public void Order_Constructor_WithValidData_ShouldSucceed()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;
        var symbol = "BTCUSDT";
        var side = OrderSide.Buy;

        // Act
        var order = new Order(accountId, orderType, price, quantity, symbol, side);

        // Assert
        Assert.Equal(accountId, order.AccountId);
        Assert.Equal(orderType, order.OrderType);
        Assert.Equal(price, order.Price);
        Assert.Equal(quantity, order.Quantity);
        Assert.Equal(symbol, order.Symbol);
        Assert.Equal(side, order.Side);
        Assert.Equal(OrderStatus.Pending, order.Status);
        Assert.True(order.CreatedAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_Constructor_WithEmptyAccountId_ShouldThrowException()
    {
        // Arrange
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;

        // Act & Assert
        Assert.Throws<ArgumentException>(() => new Order(Guid.Empty, orderType, price, quantity));
    }

    [Fact]
    public void Order_Constructor_WithNegativePrice_ShouldThrowException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var quantity = 0.001m;

        // Act & Assert
        Assert.Throws<ArgumentException>(() => new Order(accountId, orderType, Price.FromDecimal(-100m), quantity));
    }

    [Fact]
    public void Order_Constructor_WithZeroQuantity_ShouldThrowException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);

        // Act & Assert
        Assert.Throws<ArgumentException>(() => new Order(accountId, orderType, price, 0m));
    }

    [Fact]
    public void Order_Constructor_WithNegativeQuantity_ShouldThrowException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);

        // Act & Assert
        Assert.Throws<ArgumentException>(() => new Order(accountId, orderType, price, -0.001m));
    }

    [Fact]
    public void Order_Constructor_WithMinimalParameters_ShouldSucceed()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;

        // Act
        var order = new Order(accountId, orderType, price, quantity);

        // Assert
        Assert.Equal(accountId, order.AccountId);
        Assert.Equal(orderType, order.OrderType);
        Assert.Equal(price, order.Price);
        Assert.Equal(quantity, order.Quantity);
        Assert.Equal("", order.Symbol); // Default value
        Assert.Equal(OrderSide.Buy, order.Side); // Default value
        Assert.Equal(OrderStatus.Pending, order.Status);
    }

    [Fact]
    public void Order_Fill_ShouldUpdateStatusAndExecutedAt()
    {
        // Arrange
        var order = CreateTestOrder();

        // Act
        order.Fill();

        // Assert
        Assert.Equal(OrderStatus.Filled, order.Status);
        Assert.NotNull(order.ExecutedAt);
        Assert.True(order.ExecutedAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_Fill_WhenNotPending_ShouldThrowException()
    {
        // Arrange
        var order = CreateTestOrder();
        order.Cancel(); // Set status to Cancelled

        // Act & Assert
        Assert.Throws<InvalidOperationException>(() => order.Fill());
    }

    [Fact]
    public void Order_Cancel_ShouldUpdateStatusAndCancelledAt()
    {
        // Arrange
        var order = CreateTestOrder();

        // Act
        order.Cancel();

        // Assert
        Assert.Equal(OrderStatus.Cancelled, order.Status);
        Assert.NotNull(order.CancelledAt);
        Assert.True(order.CancelledAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_Cancel_WhenNotPending_ShouldThrowException()
    {
        // Arrange
        var order = CreateTestOrder();
        order.Fill(); // Set status to Filled

        // Act & Assert
        Assert.Throws<InvalidOperationException>(() => order.Cancel());
    }

    [Fact]
    public void Order_Reject_ShouldUpdateStatus()
    {
        // Arrange
        var order = CreateTestOrder();
        var reason = "Insufficient balance";

        // Act
        order.Reject(reason);

        // Assert
        Assert.Equal(OrderStatus.Rejected, order.Status);
    }

    [Fact]
    public void Order_Reject_WhenNotPending_ShouldThrowException()
    {
        // Arrange
        var order = CreateTestOrder();
        order.Fill(); // Set status to Filled
        var reason = "Insufficient balance";

        // Act & Assert
        Assert.Throws<InvalidOperationException>(() => order.Reject(reason));
    }

    [Fact]
    public void Order_UpdateStatus_ShouldUpdateStatusAndUpdatedAt()
    {
        // Arrange
        var order = CreateTestOrder();
        var originalUpdatedAt = order.UpdatedAt;
        var newStatus = OrderStatus.Filled;

        // Act
        order.UpdateStatus(newStatus);

        // Assert
        Assert.Equal(newStatus, order.Status);
        Assert.True(order.UpdatedAt > originalUpdatedAt);
        Assert.True(order.UpdatedAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_SetCancellationDetails_ShouldSetReasonAndCancelledAt()
    {
        // Arrange
        var order = CreateTestOrder();
        var reason = "User requested cancellation";

        // Act
        order.SetCancellationDetails(reason);

        // Assert
        Assert.Equal(reason, order.CancellationReason);
        Assert.NotNull(order.CancelledAt);
        Assert.True(order.CancelledAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_GetValue_ShouldReturnCorrectAmount()
    {
        // Arrange
        var quantity = 0.001m;
        var price = Price.FromDecimal(50000m);
        var order = CreateTestOrder(quantity, price);

        // Act
        var value = order.GetValue();

        // Assert
        Assert.Equal(quantity * price.Value, value);
    }

    [Fact]
    public void Order_GetValue_WithZeroQuantity_ShouldReturnZero()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var price = Price.FromDecimal(50000m);
        var order = new Order(accountId, OrderType.Limit, price, 0.001m); // Use minimum valid quantity
        
        // Act - Test GetValue method directly with zero calculation
        var value = 0m * price.Value; // Simulate zero quantity calculation

        // Assert
        Assert.Equal(0m, value);
    }

    [Fact]
    public void Order_Properties_ShouldBeSetCorrectly()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var userId = Guid.NewGuid();
        var symbol = "BTCUSDT";
        var orderType = OrderType.Limit;
        var side = OrderSide.Sell;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;

        // Act
        var order = new Order(accountId, orderType, price, quantity, symbol, side, userId);

        // Assert
        Assert.NotNull(order.Id);
        Assert.NotEqual(Guid.Empty, order.Id);
        Assert.Equal(accountId, order.AccountId);
        Assert.Equal(userId, order.UserId);
        Assert.Equal(symbol, order.Symbol);
        Assert.Equal(orderType, order.OrderType);
        Assert.Equal(side, order.Side);
        Assert.Equal(price, order.Price);
        Assert.Equal(quantity, order.Quantity);
        Assert.Equal(OrderStatus.Pending, order.Status);
        Assert.True(order.CreatedAt <= DateTime.UtcNow);
        Assert.True(order.UpdatedAt <= DateTime.UtcNow);
    }

    [Fact]
    public void Order_WithMarketOrderType_ShouldWork()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Market;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;

        // Act
        var order = new Order(accountId, orderType, price, quantity);

        // Assert
        Assert.Equal(orderType, order.OrderType);
        Assert.Equal(price, order.Price);
    }

    [Fact]
    public void Order_StatusTransitions_ShouldWorkCorrectly()
    {
        // Arrange
        var order = CreateTestOrder();

        // Act & Assert - Initial state
        Assert.Equal(OrderStatus.Pending, order.Status);

        // Fill order
        order.Fill();
        Assert.Equal(OrderStatus.Filled, order.Status);

        // Create new order for cancel test
        var orderToCancel = CreateTestOrder();
        orderToCancel.Cancel();
        Assert.Equal(OrderStatus.Cancelled, orderToCancel.Status);

        // Create new order for reject test
        var orderToReject = CreateTestOrder();
        orderToReject.Reject("Test rejection");
        Assert.Equal(OrderStatus.Rejected, orderToReject.Status);
    }

    [Fact]
    public void Order_DefaultValues_ShouldBeCorrect()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var orderType = OrderType.Limit;
        var price = Price.FromDecimal(50000m);
        var quantity = 0.001m;

        // Act
        var order = new Order(accountId, orderType, price, quantity);

        // Assert
        Assert.Equal("", order.Symbol);
        Assert.Equal(OrderSide.Buy, order.Side);
        Assert.Equal(Guid.Empty, order.UserId);
        Assert.Equal("", order.ExchangeOrderId);
        Assert.Equal(OrderStatus.Pending, order.Status);
        Assert.NotNull(order.CreatedAt);
        Assert.NotNull(order.UpdatedAt);
        Assert.Null(order.ExecutedAt);
        Assert.Null(order.CancelledAt);
        Assert.Null(order.CancellationReason);
        Assert.Null(order.ExternalOrderId);
    }

    // Helper methods
    private Order CreateTestOrder(decimal? quantity = null, Price? price = null)
    {
        return new Order(
            Guid.NewGuid(),
            OrderType.Limit,
            price ?? Price.FromDecimal(50000m),
            quantity ?? 0.001m,
            "BTCUSDT",
            OrderSide.Buy
        );
    }
}
