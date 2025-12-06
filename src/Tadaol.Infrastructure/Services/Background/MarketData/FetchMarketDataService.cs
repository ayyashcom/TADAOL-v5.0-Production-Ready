using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using Tadaol.Infrastructure.Services.Background.Base;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Infrastructure.Services.Background.MarketData
{
    /// <summary>
    /// Simplified background service for fetching market data
    /// </summary>
    public class FetchMarketDataService : BaseBackgroundService
    {
        public FetchMarketDataService(
            ILogger<FetchMarketDataService> logger,
            IConfiguration configuration) : base(logger, configuration, "FetchMarketDataService")
        {
        }

        protected override async Task InitializeAsync(CancellationToken stoppingToken)
        {
            await base.InitializeAsync(stoppingToken);
            _logger.LogInformation("FetchMarketDataService initialized");
        }

        protected override async Task ExecuteServiceAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Fetching market data...");
            await Task.Delay(1000, stoppingToken);
        }

        protected override TimeSpan GetExecutionInterval()
        {
            return TimeSpan.FromMinutes(1);
        }

        protected override double GetPerformanceThreshold()
        {
            return 500.0;
        }
    }
}
