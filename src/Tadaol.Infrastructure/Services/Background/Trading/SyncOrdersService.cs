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
    /// Simplified background service for synchronizing orders
    /// </summary>
    public class SyncOrdersService : BaseBackgroundService
    {
        public SyncOrdersService(
            ILogger<SyncOrdersService> logger,
            IConfiguration configuration) : base(logger, configuration, "SyncOrdersService")
        {
        }

        protected override async Task InitializeAsync(CancellationToken stoppingToken)
        {
            await base.InitializeAsync(stoppingToken);
            _logger.LogInformation("SyncOrdersService initialized");
        }

        protected override async Task ExecuteServiceAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Syncing orders...");
            await Task.Delay(1000, stoppingToken);
        }

        protected override TimeSpan GetExecutionInterval()
        {
            return TimeSpan.FromMinutes(5);
        }

        protected override double GetPerformanceThreshold()
        {
            return 300.0;
        }
    }
}
