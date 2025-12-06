using MediatR;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Events;

public record OrderPlacedEvent(Guid OrderId, Guid AccountId, OrderType OrderType, decimal Quantity, decimal Price, string Symbol, OrderSide Side, DateTime CreatedAt) : INotification
{
    public DateTime OccurredOn { get; } = DateTime.UtcNow;
}
