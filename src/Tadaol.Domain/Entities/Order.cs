using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Entities;

public class Order
{
    public Guid Id { get; private set; } = Guid.NewGuid();
    public Guid AccountId { get; private set; }
    public Guid UserId { get; private set; }
    public string Symbol { get; private set; } = string.Empty;
    public OrderType OrderType { get; private set; }
    public OrderSide Side { get; private set; }
    public OrderStatus Status { get; private set; } = OrderStatus.Pending;
    public Price Price { get; private set; }
    public decimal Quantity { get; private set; }
    public DateTime CreatedAt { get; private set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; private set; } = DateTime.UtcNow;
    public DateTime? ExecutedAt { get; private set; }
    public DateTime? CancelledAt { get; private set; }
    public string? CancellationReason { get; private set; }
    public string? ExternalOrderId { get; private set; }
    public string ExchangeOrderId { get; private set; } = string.Empty;

    // Constructor
    public Order(Guid accountId, OrderType orderType, Price price, decimal quantity, string symbol = "", OrderSide side = OrderSide.Buy, Guid userId = default)
    {
        if (accountId == Guid.Empty)
            throw new ArgumentException("Account ID cannot be empty", nameof(accountId));
        
        if (price.Value <= 0)
            throw new ArgumentException("Price must be positive", nameof(price));
        
        if (quantity <= 0)
            throw new ArgumentException("Quantity must be positive", nameof(quantity));

        AccountId = accountId;
        UserId = userId == default ? Guid.Empty : userId;
        OrderType = orderType;
        Price = price;
        Quantity = quantity;
        Symbol = symbol;
        Side = side;
    }

    // Methods
    public void Fill()
    {
        if (Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be filled");
        
        Status = OrderStatus.Filled;
        ExecutedAt = DateTime.UtcNow;
    }

    public void Cancel()
    {
        if (Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be cancelled");
        
        Status = OrderStatus.Cancelled;
        CancelledAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }

    public void Reject(string reason)
    {
        if (Status != OrderStatus.Pending)
            throw new InvalidOperationException("Only pending orders can be rejected");
        
        Status = OrderStatus.Rejected;
        // In a real implementation, we might store the rejection reason
    }

    // Public methods for Application layer
    public void UpdateStatus(OrderStatus newStatus)
    {
        Status = newStatus;
        UpdatedAt = DateTime.UtcNow;
    }

    public void SetCancellationDetails(string reason)
    {
        CancellationReason = reason;
        CancelledAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }

    public decimal GetValue()
    {
        return Price.Value * Quantity;
    }
}
