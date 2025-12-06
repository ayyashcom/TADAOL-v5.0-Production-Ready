using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using Tadaol.Infrastructure.Services.Background.Base;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Infrastructure.Services.Background.Trading
{
    /// <summary>
    /// Simplified background service for reconciling trades
    /// </summary>
    public class ReconcileTradesService : BaseBackgroundService
    {
        public ReconcileTradesService(
            ILogger<ReconcileTradesService> logger,
            IConfiguration configuration) : base(logger, configuration, "ReconcileTradesService")
        {
        }

        protected override async Task InitializeAsync(CancellationToken stoppingToken)
        {
            await base.InitializeAsync(stoppingToken);
            _logger.LogInformation("ReconcileTradesService initialized");
        }

        protected override async Task ExecuteServiceAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Reconciling trades...");
            await Task.Delay(1000, stoppingToken);
        }

        protected override TimeSpan GetExecutionInterval()
        {
            return TimeSpan.FromHours(1);
        }

        protected override double GetPerformanceThreshold()
        {
            return 1000.0;
        }
    }
}
