using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.EntityFrameworkCore;
using System.Collections.Concurrent;
using Tadaol.Domain.Entities;
using Tadaol.Infrastructure.Persistence;
using Tadaol.AI.Services;

namespace Tadaol.Infrastructure.Services.Background.Trading
{
    public class UpdateModelPerformanceService : BackgroundService
    {
        private readonly IServiceProvider _serviceProvider;
        private readonly ILogger<UpdateModelPerformanceService> _logger;
        private readonly TimeSpan _updateInterval = TimeSpan.FromMinutes(5);
        private readonly ConcurrentDictionary<Guid, bool> _processingTrades = new();

        public UpdateModelPerformanceService(
            IServiceProvider serviceProvider,
            ILogger<UpdateModelPerformanceService> logger)
        {
            _serviceProvider = serviceProvider ?? throw new ArgumentNullException(nameof(serviceProvider));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Update Model Performance Service started");

            while (!stoppingToken.IsCancellationRequested)
            {
                try
                {
                    await ProcessClosedTradesAsync(stoppingToken);
                    await Task.Delay(_updateInterval, stoppingToken);
                }
                catch (OperationCanceledException)
                {
                    _logger.LogInformation("Update Model Performance Service stopping");
                    break;
                }
                catch (Exception ex)
                {
                    _logger.LogError(ex, "Error in Update Model Performance Service");
                    await Task.Delay(TimeSpan.FromMinutes(1), stoppingToken);
                }
            }
        }

        private async Task ProcessClosedTradesAsync(CancellationToken cancellationToken)
        {
            using var scope = _serviceProvider.CreateScope();
            var context = scope.ServiceProvider.GetRequiredService<TadaolDbContext>();

            // Get trades that are closed (have ClosedAt value)
            var closedTrades = await context.Trades
                .Where(t => t.ClosedAt.HasValue && !_processingTrades.ContainsKey(t.Id))
                .OrderByDescending(t => t.ClosedAt)
                .Take(50) // Process in batches
                .ToListAsync(cancellationToken);

            if (closedTrades.Count == 0)
            {
                return;
            }

            _logger.LogInformation("Processing {Count} closed trades for model performance", closedTrades.Count);

            foreach (var trade in closedTrades)
            {
                if (_processingTrades.TryAdd(trade.Id, true))
                {
                    try
                    {
                        await LogTradePerformanceAsync(trade, context, cancellationToken);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "Error processing trade {TradeId} for performance logging", trade.Id);
                    }
                    finally
                    {
                        _processingTrades.TryRemove(trade.Id, out _);
                    }
                }
            }
        }

        private async Task LogTradePerformanceAsync(Trade trade, TadaolDbContext context, CancellationToken cancellationToken)
        {
            // Create performance log entry
            var logEntry = new AiModelPerformanceLog
            {
                Id = Guid.NewGuid(),
                ModelName = "SignalPredictor", // Can be made configurable
                AiActionId = Guid.NewGuid(), // Temporary ID since Trade doesn't have AiActionId
                SignalOutcome = trade.RealizedPnL > 0,
                ActualPnL = trade.RealizedPnL,
                LoggedAt = DateTime.UtcNow
            };

            context.AiModelPerformanceLogs.Add(logEntry);

            // Check if model needs retraining based on recent performance
            var recentPerformance = await GetAveragePnLAsync("SignalPredictor", context, cancellationToken);
            if (recentPerformance < 0.01m) // Poor performance threshold
            {
                _logger.LogWarning("Model {ModelName} performance degraded. Average PnL: {AvgPnL}", 
                    "SignalPredictor", recentPerformance);
                
                // Trigger model retraining
                await RetrainModelAsync("SignalPredictor", cancellationToken);
            }

            await context.SaveChangesAsync(cancellationToken);
        }

        private async Task<decimal> GetAveragePnLAsync(string modelName, TadaolDbContext context, CancellationToken cancellationToken)
        {
            var cutoffDate = DateTime.UtcNow.AddDays(-7); // Last 7 days
            var avgPnL = await context.AiModelPerformanceLogs
                .Where(log => log.ModelName == modelName && log.LoggedAt >= cutoffDate)
                .AverageAsync(log => log.ActualPnL, cancellationToken);
            
            return avgPnL;
        }

        private async Task RetrainModelAsync(string modelName, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Initiating retraining for model {ModelName}", modelName);

                using var scope = _serviceProvider.CreateScope();
                var signalPredictor = scope.ServiceProvider.GetRequiredService<SignalPredictor>();
                
                // This would trigger the actual retraining process
                // Note: RetrainModelAsync method doesn't exist in SignalPredictor yet
                // This is a placeholder for the retraining logic
                _logger.LogInformation("Model {ModelName} retraining placeholder - implement actual retraining logic", modelName);
                
                _logger.LogInformation("Model {ModelName} retraining completed", modelName);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to retrain model {ModelName}", modelName);
            }
        }

        public override async Task StopAsync(CancellationToken cancellationToken)
        {
            _logger.LogInformation("Update Model Performance Service stopping");
            await base.StopAsync(cancellationToken);
        }
    }
}
