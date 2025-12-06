using MediatR;
using System.Text.Json.Serialization;

namespace SharedKernel.Events;

public interface IDomainEvent : INotification
{
    Guid Id { get; }
    DateTime OccurredOn { get; }
    string EventType { get; }
}

public abstract class DomainEvent : IDomainEvent
{
    public Guid Id { get; } = Guid.NewGuid();
    public DateTime OccurredOn { get; } = DateTime.UtcNow;
    public abstract string EventType { get; }
}

[JsonDerivedType]
public record OrderPlacedEvent(
    Guid OrderId,
    string Symbol,
    OrderSide Side,
    decimal Quantity,
    decimal? Price
) : DomainEvent
{
    public override string EventType => nameof(OrderPlacedEvent);
}

[JsonDerivedType]
public record OrderCancelledEvent(
    Guid OrderId,
    string Reason
) : DomainEvent
{
    public override string EventType => nameof(OrderCancelledEvent);
}

[JsonDerivedType]
public record RiskAlertEvent(
    Guid OrderId,
    string RiskType,
    decimal RiskValue,
    string Description
) : DomainEvent
{
    public override string EventType => nameof(RiskAlertEvent);
}

[JsonDerivedType]
public record AccountBalanceChangedEvent(
    Guid AccountId,
    decimal OldBalance,
    decimal NewBalance,
    string Currency
) : DomainEvent
{
    public override string EventType => nameof(AccountBalanceChangedEvent);
}
