using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SharedKernel.Domain;
using SharedKernel.Events;

namespace SharedKernel.Application.Behaviors;

public class OutboxBehavior<TRequest, TResponse> : IPipelineBehavior<TRequest, TResponse>
    where TRequest : notnull
{
    private readonly DbContext _dbContext;
    private readonly ILogger<OutboxBehavior<TRequest, TResponse>> _logger;

    public OutboxBehavior(
        DbContext dbContext,
        ILogger<OutboxBehavior<TRequest, TResponse>> logger)
    {
        _dbContext = dbContext;
        _logger = logger;
    }

    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerDelegate<TResponse> next,
        CancellationToken cancellationToken)
    {
        var response = await next(cancellationToken);

        // Check if any domain events were raised
        var domainEvents = _dbContext.ChangeTracker
            .Entries<Entity>()
            .Where(e => e.Entity is IEventSource && ((IEventSource)e.Entity).DomainEvents.Any())
            .SelectMany(e => ((IEventSource)e.Entity).DomainEvents)
            .ToList();

        if (domainEvents.Any())
        {
            _logger.LogInformation("Found {Count} domain events to process", domainEvents.Count);

            foreach (var domainEvent in domainEvents)
            {
                var outboxMessage = OutboxMessage.FromDomainEvent(domainEvent);
                _dbContext.Set<OutboxMessage>().Add(outboxMessage);
                
                _logger.LogDebug(
                    "Added outbox message {MessageId} for event {EventType}",
                    outboxMessage.Id,
                    domainEvent.EventType);
            }

            await _dbContext.SaveChangesAsync(cancellationToken);
        }

        return response;
    }
}

public interface IEventSource
{
    List<IDomainEvent> DomainEvents { get; }
}

public abstract class Entity : IEventSource
{
    private List<IDomainEvent> _domainEvents = new();

    public List<IDomainEvent> DomainEvents => _domainEvents;

    protected void AddDomainEvent(IDomainEvent domainEvent)
    {
        _domainEvents.Add(domainEvent);
    }

    protected void RemoveDomainEvent(IDomainEvent domainEvent)
    {
        _domainEvents.Remove(domainEvent);
    }

    public void ClearDomainEvents()
    {
        _domainEvents.Clear();
    }
}
