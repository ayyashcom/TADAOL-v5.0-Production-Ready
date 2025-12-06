using MediatR;

namespace Tadaol.Domain.Events;

public record AiSignalGeneratedEvent(Guid AiActionId, Guid AccountId, Guid SymbolId, double Confidence, string Explanation) : INotification
{
    public DateTime OccurredOn { get; } = DateTime.UtcNow;
}
