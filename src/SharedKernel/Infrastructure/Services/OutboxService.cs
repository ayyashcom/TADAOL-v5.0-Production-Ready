using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using SharedKernel.Domain;
using SharedKernel.Events;

namespace SharedKernel.Infrastructure.Services;

public interface IOutboxService
{
    Task ProcessPendingMessagesAsync(CancellationToken cancellationToken = default);
}

public class OutboxService : IOutboxService, BackgroundService
{
    private readonly IServiceProvider _serviceProvider;
    private readonly ILogger<OutboxService> _logger;
    private readonly TimeSpan _processingInterval = TimeSpan.FromSeconds(30);

    public OutboxService(
        IServiceProvider serviceProvider,
        ILogger<OutboxService> logger)
    {
        _serviceProvider = serviceProvider;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation("Outbox Service started");

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ProcessPendingMessagesAsync(stoppingToken);
                await Task.Delay(_processingInterval, stoppingToken);
            }
            catch (OperationCanceledException)
            {
                break;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error processing outbox messages");
                await Task.Delay(TimeSpan.FromMinutes(1), stoppingToken);
            }
        }

        _logger.LogInformation("Outbox Service stopped");
    }

    public async Task ProcessPendingMessagesAsync(CancellationToken cancellationToken = default)
    {
        using var scope = _serviceProvider.CreateScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<DbContext>();
        var mediator = scope.ServiceProvider.GetRequiredService<IMediator>();

        var pendingMessages = await dbContext.Set<OutboxMessage>()
            .Where(m => m.Status == "Pending")
            .OrderBy(m => m.OccurredOn)
            .Take(100) // Process in batches
            .ToListAsync(cancellationToken);

        if (!pendingMessages.Any())
        {
            return;
        }

        _logger.LogInformation("Processing {Count} outbox messages", pendingMessages.Count);

        foreach (var message in pendingMessages)
        {
            try
            {
                // Mark as processing
                message.Status = "Processing";
                await dbContext.SaveChangesAsync(cancellationToken);

                // Publish the event
                var eventType = Type.GetType($"SharedKernel.Events.{message.EventType}") 
                    ?? typeof(IDomainEvent).Assembly.GetTypes()
                        .FirstOrDefault(t => t.Name == message.EventType);

                if (eventType != null)
                {
                    var domainEvent = JsonSerializer.Deserialize(message.Content, eventType) as IDomainEvent;
                    if (domainEvent != null)
                    {
                        await mediator.Publish(domainEvent, cancellationToken);
                        _logger.LogDebug(
                            "Published event {EventType} with ID {EventId}",
                            message.EventType, message.Id);
                    }
                }

                // Mark as processed
                message.Status = "Processed";
                message.ProcessedOn = DateTime.UtcNow;
            }
            catch (Exception ex)
            {
                message.RetryCount++;
                message.Error = ex.Message;

                if (message.RetryCount >= 3)
                {
                    message.Status = "Failed";
                    _logger.LogError(ex,
                        "Failed to process outbox message {MessageId} after 3 retries",
                        message.Id);
                }
                else
                {
                    message.Status = "Pending"; // Retry later
                    _logger.LogWarning(ex,
                        "Failed to process outbox message {MessageId}, retry {RetryCount}",
                        message.Id, message.RetryCount);
                }
            }

            await dbContext.SaveChangesAsync(cancellationToken);
        }

        _logger.LogInformation("Completed processing outbox messages");
    }
}
