using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using MediatR;
using Tadaol.Infrastructure.Services.Background.Base;
using Tadaol.Application.Commands;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.Enums;
using System;
using System.Threading;
using System.Threading.Tasks;
using System.Linq;

namespace Tadaol.Infrastructure.Services.Background.Trading
{
    /// <summary>
    /// Enhanced background service for processing market data with auto-trade logic
    /// </summary>
    public class ProcessMarketDataService : BaseBackgroundService
    {
        private readonly IMediator _mediator;
        private readonly IServiceScopeFactory _scopeFactory;

        public ProcessMarketDataService(
            ILogger<BaseBackgroundService> logger,
            IConfiguration configuration,
            IMediator mediator,
            IServiceScopeFactory scopeFactory) : base(logger, configuration, "ProcessMarketDataService")
        {
            _mediator = mediator;
            _scopeFactory = scopeFactory;
        }

        protected override async Task InitializeAsync(CancellationToken stoppingToken)
        {
            await base.InitializeAsync(stoppingToken);
            _logger.LogInformation("ProcessMarketDataService initialized with auto-trade capabilities");
        }

        protected override async Task ExecuteServiceAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Processing market data with auto-trade logic...");
            
            // Simulate AI signal generation - in real implementation, this would come from AI service
            var mockSignal = new AiSignal
            {
                Id = Guid.NewGuid(),
                Symbol = "BTCUSDT",
                SignalType = "BUY",
                Confidence = 0.87m, // Above 85% threshold
                Price = 45000m,
                Explanation = "Strong bullish momentum detected with RSI oversold",
                GeneratedAt = DateTime.UtcNow
            };

            await ProcessSignal(mockSignal);
            
            await Task.Delay(1000, stoppingToken);
        }

        /// <summary>
        /// Processes AI signal and executes auto-trades for consenting accounts
        /// </summary>
        public async Task ProcessSignal(AiSignal signal)
        {
            try
            {
                _logger.LogInformation("Processing AI signal: {Symbol} {SignalType} with {Confidence:P2} confidence", 
                    signal.Symbol, signal.SignalType, signal.Confidence);

                // 1. Check confidence threshold
                if (signal.Confidence < 0.85m)
                {
                    _logger.LogInformation("Signal confidence too low: {Confidence:P2}", signal.Confidence);
                    return;
                }

                // 2. Get accounts with AI consent using scoped repository
                using var scope = _scopeFactory.CreateScope();
                var accountRepository = scope.ServiceProvider.GetRequiredService<IAccountRepository>();
                var autoTradeAccounts = await accountRepository.GetAccountsWithAiConsentAsync();
                
                if (!autoTradeAccounts.Any())
                {
                    _logger.LogInformation("No accounts with AI consent found for auto-trading");
                    return;
                }

                _logger.LogInformation("Found {Count} accounts with AI consent for auto-trading", 
                    autoTradeAccounts.Count());

                foreach (var account in autoTradeAccounts)
                {
                    try
                    {
                        // 3. Build trading command using Market order type
                        var command = new CreateOrderCommand(
                            AccountId: account.Id,
                            Type: OrderType.Market, // Using Market order type instead of Buy/Sell
                            Price: signal.Price,
                            Quantity: CalculatePositionSize(account),
                            Symbol: signal.Symbol,
                            IsAiGenerated: true
                        );

                        _logger.LogInformation("Executing auto-trade for Account {AccountId}: {Symbol} {Type} {Quantity}@{Price}", 
                            account.Id, signal.Symbol, command.Type, command.Quantity, signal.Price);

                        // 4. Send command via MediatR Pipeline (passes through RiskValidationBehavior)
                        var orderResult = await _mediator.Send(command);

                        // 5. Log AI action using proper constructor
                        var aiActionRepository = scope.ServiceProvider.GetRequiredService<IAiActionRepository>();
                        var aiAction = new AiAction(
                            account.Id,
                            "BTCUSDT", // Default to BTC for testing
                            "BUY",
                            0.85m, // High confidence
                            45000m, // Default price
                            0.01m, // Small quantity for testing
                            "Strong buy signal detected",
                            "DefaultModel"
                        );

                        await aiActionRepository.CreateAsync(aiAction);

                        _logger.LogInformation("AI action logged for Account {AccountId}: {ActionId}", 
                            account.Id, aiAction.Id);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "Failed to execute auto-trade for Account {AccountId}", account.Id);
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error processing AI signal");
            }
        }

        /// <summary>
        /// Calculate position size based on account risk settings
        /// </summary>
        private static decimal CalculatePositionSize(Account account)
        {
            // Simple position sizing: 2% of account balance or max position size, whichever is smaller
            var riskPercent = 0.02m; // 2% risk per trade
            var calculatedSize = account.Balance * riskPercent;
            
            return Math.Min(calculatedSize, account.MaxPositionSize);
        }
    }

    /// <summary>
    /// AI Signal DTO for processing
    /// </summary>
    public class AiSignal
    {
        public Guid Id { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public string SignalType { get; set; } = string.Empty;
        public decimal Confidence { get; set; }
        public decimal Price { get; set; }
        public string Explanation { get; set; } = string.Empty;
        public DateTime GeneratedAt { get; set; }
    }
}
