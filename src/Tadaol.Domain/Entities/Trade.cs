using System.ComponentModel.DataAnnotations.Schema;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

public class Trade
{
    public Guid Id { get; private set; } = Guid.NewGuid();
    public Guid OrderId { get; private set; }
    public Guid? PositionId { get; private set; }
    public Guid AccountId { get; private set; }
    public string Symbol { get; private set; } = string.Empty;
    public OrderSide Side { get; private set; }
    public decimal Quantity { get; private set; }
    public decimal Price { get; private set; }
    public decimal ExecutedPrice { get; private set; }
    public decimal ExecutedQuantity { get; private set; }
    public decimal Fee { get; private set; }
    public decimal RealizedPnL { get; private set; }
    [NotMapped]
    public Money ProfitLoss { get; private set; } = new Money(0, "USD");
    public DateTime CreatedAt { get; private set; } = DateTime.UtcNow;
    public DateTime ExecutedAt { get; private set; } = DateTime.UtcNow;
    public DateTime? ClosedAt { get; set; }
    public string? ExternalTradeId { get; private set; }
    public TradeType Type { get; private set; }

    // Constructor
    public Trade(Guid orderId, Guid accountId, string symbol, OrderSide side, decimal quantity, decimal price, TradeType type)
    {
        OrderId = orderId;
        AccountId = accountId;
        Symbol = symbol;
        Side = side;
        Quantity = quantity;
        Price = price;
        ExecutedPrice = price;
        ExecutedQuantity = quantity;
        Type = type;
    }

    // Methods
    public void SetPosition(Guid positionId)
    {
        PositionId = positionId;
    }

    public void UpdateProfitLoss(Money profitLoss)
    {
        ProfitLoss = profitLoss;
    }

    public decimal GetValue()
    {
        return ExecutedPrice * ExecutedQuantity;
    }
}

public enum TradeType
{
    Open,
    Close,
    Partial
}
