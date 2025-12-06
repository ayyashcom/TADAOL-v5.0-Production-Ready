using System.Text.Json;
using SharedKernel.Events;

namespace SharedKernel.Domain;

public class OutboxMessage
{
    public Guid Id { get; set; }
    public string EventType { get; set; } = string.Empty;
    public string Content { get; set; } = string.Empty;
    public DateTime OccurredOn { get; set; }
    public DateTime? ProcessedOn { get; set; }
    public string? Error { get; set; }
    public int RetryCount { get; set; } = 0;
    public string Status { get; set; } = "Pending"; // Pending, Processing, Processed, Failed

    public static OutboxMessage FromDomainEvent(IDomainEvent domainEvent)
    {
        return new OutboxMessage
        {
            Id = domainEvent.Id,
            EventType = domainEvent.EventType,
            Content = JsonSerializer.Serialize(domainEvent, domainEvent.GetType()),
            OccurredOn = domainEvent.OccurredOn
        };
    }

    public T? GetEvent<T>() where T : class
    {
        try
        {
            return JsonSerializer.Deserialize<T>(Content);
        }
        catch
        {
            return null;
        }
    }
}
