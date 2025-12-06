using System.ComponentModel.DataAnnotations.Schema;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Entities;

public class Position
{
    public Guid Id { get; init; } = Guid.NewGuid();
    public Guid AccountId { get; init; }
    public string Symbol { get; set; } = string.Empty;
    public PositionSide Side { get; set; }
    public decimal Quantity { get; set; }
    public decimal EntryPrice { get; set; }
    public decimal? ExitPrice { get; set; }
    public DateTime? ClosedAt { get; set; }
    public PositionStatus Status { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public decimal MarginUsed { get; set; } = 0m;
    
    // Decimal properties for database storage
    public decimal UnrealizedPnLValue { get; private set; } = 0m;
    public decimal RealizedPnLValue { get; private set; } = 0m;
    
    // NotMapped Money properties for domain logic
    [NotMapped]
    public Money UnrealizedPnL => new Money(UnrealizedPnLValue, "USD");
    [NotMapped]
    public Money RealizedPnL => new Money(RealizedPnLValue, "USD");

    // Constructor
    public Position(Guid accountId, PositionSide side, decimal quantity, decimal entryPrice)
    {
        AccountId = accountId;
        Side = side;
        Quantity = quantity;
        EntryPrice = entryPrice;
        CreatedAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
        Status = PositionStatus.Open;
    }

    // Methods
    public void UpdateQuantity(decimal newQuantity)
    {
        Quantity = newQuantity;
        UpdatedAt = DateTime.UtcNow;
    }

    public void UpdateUnrealizedPnL(Money pnl)
    {
        UnrealizedPnLValue = pnl.Amount;
        UpdatedAt = DateTime.UtcNow;
    }

    public void RealizePnL(Money realizedAmount)
    {
        RealizedPnLValue += realizedAmount.Amount;
        UpdatedAt = DateTime.UtcNow;
    }

    public void Close()
    {
        if (Status == PositionStatus.Closed)
            throw new InvalidOperationException("Position is already closed");
        
        Status = PositionStatus.Closed;
        ClosedAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }

    public decimal GetValue()
    {
        return EntryPrice * Quantity;
    }
}
