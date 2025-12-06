using Microsoft.Extensions.Logging;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.ValueObjects;
using MediatR;

namespace Tadaol.Domain.Services
{
    /// <summary>
    /// Portfolio Manager Domain Service implementation
    /// </summary>
    public class PortfolioManager : IPortfolioManager
    {
        private readonly IAccountRepository _accountRepository;
        private readonly IPositionRepository _positionRepository;
        private readonly ITradeRepository _tradeRepository;
        private readonly IOrderRepository _orderRepository;
        private readonly IMarketDataRepository _marketDataRepository;
        private readonly IMediator _mediator;
        private readonly ILogger<PortfolioManager> _logger;

        public PortfolioManager(
            IAccountRepository accountRepository,
            IPositionRepository positionRepository,
            ITradeRepository tradeRepository,
            IOrderRepository orderRepository,
            IMarketDataRepository marketDataRepository,
            IMediator mediator,
            ILogger<PortfolioManager> logger)
        {
            _accountRepository = accountRepository ?? throw new ArgumentNullException(nameof(accountRepository));
            _positionRepository = positionRepository ?? throw new ArgumentNullException(nameof(positionRepository));
            _tradeRepository = tradeRepository ?? throw new ArgumentNullException(nameof(tradeRepository));
            _orderRepository = orderRepository ?? throw new ArgumentNullException(nameof(orderRepository));
            _marketDataRepository = marketDataRepository ?? throw new ArgumentNullException(nameof(marketDataRepository));
            _mediator = mediator ?? throw new ArgumentNullException(nameof(mediator));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Calculate total portfolio value including unrealized P&L
        /// </summary>
        public async Task<Money> CalculatePortfolioValueAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogDebug("Calculating portfolio value for account {AccountId}", accountId);

                var account = await _accountRepository.GetByIdAsync(accountId);
                if (account == null)
                {
                    throw new InvalidOperationException($"Account {accountId} not found");
                }

                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                var totalValue = account.Balance;

                foreach (var position in positions.Where(p => p.Status == PositionStatus.Open))
                {
                    var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    var positionValue = position.Quantity * currentPrice;
                    totalValue += positionValue;
                }

                var portfolioValue = new Money(totalValue, account.Currency);
                
                _logger.LogDebug("Portfolio value calculated: {Value} for account {AccountId}", 
                    portfolioValue.Amount, accountId);

                return portfolioValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating portfolio value for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Get portfolio allocation by asset
        /// </summary>
        public async Task<Dictionary<string, decimal>> GetPortfolioAllocationAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                var allocation = new Dictionary<string, decimal>();

                foreach (var position in positions.Where(p => p.Status == PositionStatus.Open))
                {
                    var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    var positionValue = position.Quantity * currentPrice;
                    var percentage = (positionValue / portfolioValue.Amount) * 100;
                    
                    if (allocation.ContainsKey(position.Symbol))
                    {
                        allocation[position.Symbol] += percentage;
                    }
                    else
                    {
                        allocation[position.Symbol] = percentage;
                    }
                }

                return allocation;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating portfolio allocation for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Rebalance portfolio based on target allocation
        /// </summary>
        public async Task<RebalanceResult> RebalancePortfolioAsync(Guid accountId, Dictionary<string, decimal> targetAllocation, CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogInformation("Starting portfolio rebalancing for account {AccountId}", accountId);

                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var currentAllocation = await GetPortfolioAllocationAsync(accountId, cancellationToken);
                var actions = new List<RebalanceAction>();

                foreach (var target in targetAllocation)
                {
                    var currentPercentage = currentAllocation.GetValueOrDefault(target.Key, 0);
                    var targetValue = (target.Value / 100) * portfolioValue.Amount;
                    var currentValue = (currentPercentage / 100) * portfolioValue.Amount;
                    var actionValue = targetValue - currentValue;

                    if (Math.Abs(actionValue) < portfolioValue.Amount * 0.01m) // Less than 1% difference
                        continue;

                    actions.Add(new RebalanceAction
                    {
                        Symbol = target.Key,
                        CurrentAllocation = currentPercentage,
                        TargetAllocation = target.Value,
                        CurrentValue = currentValue,
                        TargetValue = targetValue,
                        ActionValue = Math.Abs(actionValue),
                        ActionType = actionValue > 0 ? "BUY" : "SELL"
                    });
                }

                var result = new RebalanceResult
                {
                    Success = true,
                    Actions = actions,
                    TotalValueBefore = portfolioValue.Amount,
                    RebalancedAt = DateTime.UtcNow
                };

                _logger.LogInformation("Portfolio rebalancing completed for account {AccountId} with {ActionCount} actions", 
                    accountId, actions.Count);

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error rebalancing portfolio for account {AccountId}", accountId);
                return new RebalanceResult
                {
                    Success = false,
                    ErrorMessage = ex.Message,
                    RebalancedAt = DateTime.UtcNow
                };
            }
        }

        /// <summary>
        /// Check if new position exceeds portfolio limits
        /// </summary>
        public async Task<PositionValidationResult> ValidateNewPositionAsync(Guid accountId, string symbol, decimal quantity, decimal price, CancellationToken cancellationToken = default)
        {
            try
            {
                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                
                var currentPositionValue = await Task.Run(async () =>
                {
                    decimal total = 0;
                    foreach (var position in positions.Where(p => p.Status == PositionStatus.Open && p.Symbol == symbol))
                    {
                        total += position.Quantity * await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    }
                    return total;
                }, cancellationToken);

                var proposedPositionValue = quantity * price;
                var totalPositionValue = currentPositionValue + proposedPositionValue;
                var positionPercentage = (totalPositionValue / portfolioValue.Amount) * 100;
                var maxAllowedPercentage = 10.0m; // Default max 10% per position

                var isValid = positionPercentage <= maxAllowedPercentage;

                return new PositionValidationResult
                {
                    IsValid = isValid,
                    CurrentPositionValue = currentPositionValue,
                    ProposedPositionValue = proposedPositionValue,
                    TotalPortfolioValue = portfolioValue.Amount,
                    PositionPercentage = positionPercentage,
                    MaxAllowedPercentage = maxAllowedPercentage,
                    WouldExceedLimit = !isValid,
                    ErrorMessage = !isValid ? $"Position would exceed maximum allowed percentage of {maxAllowedPercentage}%" : null!
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error validating new position for account {AccountId}", accountId);
                return new PositionValidationResult
                {
                    IsValid = false,
                    ErrorMessage = ex.Message
                };
            }
        }

        /// <summary>
        /// Calculate portfolio risk metrics
        /// </summary>
        public async Task<PortfolioRiskMetrics> CalculateRiskMetricsAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                var trades = await _tradeRepository.GetByAccountAsync(accountId, cancellationToken);

                var openPositions = positions.Where(p => p.Status == PositionStatus.Open).ToList();
                var unrealizedPnL = 0m;
                var totalPositionValue = 0m;

                foreach (var position in openPositions)
                {
                    var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    var positionValue = position.Quantity * currentPrice;
                    var pnl = position.Side == PositionSide.Long 
                        ? (currentPrice - position.EntryPrice) * position.Quantity
                        : (position.EntryPrice - currentPrice) * position.Quantity;
                    
                    unrealizedPnL += pnl;
                    totalPositionValue += positionValue;
                }

                var realizedPnL = trades.Where(t => t.ClosedAt.HasValue).Sum(t => t.RealizedPnL);
                var totalPnL = unrealizedPnL + realizedPnL;

                // Calculate drawdown (simplified)
                var maxDrawdown = CalculateMaxDrawdown(trades);
                var currentDrawdown = CalculateCurrentDrawdown(trades, totalPnL);

                // Calculate Sharpe ratio (simplified - assuming 2% risk-free rate)
                var returns = CalculateDailyReturns(trades);
                var sharpeRatio = CalculateSharpeRatio(returns, 0.02m);

                // Calculate volatility
                var volatility = CalculateVolatility(returns);

                // Calculate VaR at 95% confidence (simplified)
                var valueAtRisk95 = CalculateVaR(returns, portfolioValue.Amount, 0.95m);

                return new PortfolioRiskMetrics
                {
                    TotalValue = portfolioValue.Amount,
                    UnrealizedPnL = unrealizedPnL,
                    RealizedPnL = realizedPnL,
                    TotalPnL = totalPnL,
                    MaxDrawdown = maxDrawdown,
                    CurrentDrawdown = currentDrawdown,
                    SharpeRatio = sharpeRatio,
                    SortinoRatio = CalculateSortinoRatio(returns),
                    Volatility = volatility,
                    ValueAtRisk95 = valueAtRisk95,
                    Beta = 1.0m, // Would need market data for proper calculation
                    OpenPositionsCount = openPositions.Count,
                    LargestPositionPercentage = openPositions.Any() 
                        ? (totalPositionValue / portfolioValue.Amount) * 100 
                        : 0,
                    CalculatedAt = DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating risk metrics for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Get portfolio performance metrics
        /// </summary>
        public async Task<PortfolioPerformance> GetPerformanceAsync(Guid accountId, DateTime? startDate = null, DateTime? endDate = null, CancellationToken cancellationToken = default)
        {
            try
            {
                var trades = await _tradeRepository.GetByAccountAsync(accountId, cancellationToken);
                var filteredTrades = trades.AsEnumerable();

                if (startDate.HasValue)
                    filteredTrades = filteredTrades.Where(t => t.CreatedAt >= startDate.Value);
                
                if (endDate.HasValue)
                    filteredTrades = filteredTrades.Where(t => t.CreatedAt <= endDate.Value);

                var tradeList = filteredTrades.ToList();
                var winningTrades = tradeList.Where(t => t.RealizedPnL > 0).ToList();
                var losingTrades = tradeList.Where(t => t.RealizedPnL < 0).ToList();

                var totalReturn = tradeList.Sum(t => t.RealizedPnL);
                var totalTrades = tradeList.Count;
                var winRate = totalTrades > 0 ? winningTrades.Count / totalTrades * 100 : 0;

                return new PortfolioPerformance
                {
                    TotalReturn = totalReturn,
                    AnnualizedReturn = CalculateAnnualizedReturn(totalReturn, startDate ?? DateTime.UtcNow.AddDays(-365)),
                    TotalReturnPercentage = tradeList.Any() ? (totalReturn / 10000m) * 100 : 0, // Assuming 10k starting capital
                    WinRate = winRate,
                    ProfitFactor = winningTrades.Sum(t => t.RealizedPnL) / Math.Abs(losingTrades.Sum(t => t.RealizedPnL)),
                    AverageWin = winningTrades.Any() ? winningTrades.Average(t => t.RealizedPnL) : 0,
                    AverageLoss = losingTrades.Any() ? losingTrades.Average(t => t.RealizedPnL) : 0,
                    TotalTrades = totalTrades,
                    WinningTrades = winningTrades.Count,
                    LosingTrades = losingTrades.Count,
                    MaxConsecutiveWins = CalculateMaxConsecutive(tradeList, true),
                    MaxConsecutiveLosses = CalculateMaxConsecutive(tradeList, false),
                    StartDate = startDate ?? DateTime.UtcNow.AddDays(-365),
                    EndDate = endDate ?? DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating performance for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Calculate position sizing based on risk rules
        /// </summary>
        public async Task<PositionSizingResult> CalculatePositionSizeAsync(Guid accountId, string symbol, decimal riskPercentage, decimal stopLossPercentage, CancellationToken cancellationToken = default)
        {
            try
            {
                var account = await _accountRepository.GetByIdAsync(accountId, cancellationToken);
                if (account == null)
                {
                    return new PositionSizingResult
                    {
                        Success = false,
                        ErrorMessage = "Account not found",
                        CalculatedAt = DateTime.UtcNow
                    };
                }

                var currentPrice = await GetCurrentPriceAsync(symbol, cancellationToken);
                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var riskAmount = portfolioValue.Amount * (riskPercentage / 100);
                
                var stopLossPrice = currentPrice * (1 - stopLossPercentage / 100);
                var takeProfitPrice = currentPrice * (1 + stopLossPercentage / 100); // 1:1 risk/reward
                
                var suggestedQuantity = riskAmount / (currentPrice - stopLossPrice);
                var positionValue = suggestedQuantity * currentPrice;
                var positionPercentage = (positionValue / portfolioValue.Amount) * 100;
                var riskRewardRatio = Math.Abs((takeProfitPrice - currentPrice) / (currentPrice - stopLossPrice));

                return new PositionSizingResult
                {
                    Success = true,
                    SuggestedQuantity = Math.Round(suggestedQuantity, 6),
                    PositionValue = positionValue,
                    RiskAmount = riskAmount,
                    StopLossPrice = stopLossPrice,
                    TakeProfitPrice = takeProfitPrice,
                    RiskRewardRatio = riskRewardRatio,
                    PositionPercentage = positionPercentage,
                    CalculatedAt = DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating position size for account {AccountId}", accountId);
                return new PositionSizingResult
                {
                    Success = false,
                    ErrorMessage = ex.Message,
                    CalculatedAt = DateTime.UtcNow
                };
            }
        }

        /// <summary>
        /// Update portfolio after trade execution
        /// </summary>
        public async Task UpdatePortfolioAfterTradeAsync(Guid accountId, Trade trade, CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogDebug("Updating portfolio after trade {TradeId} for account {AccountId}", trade.Id, accountId);

                // Publish portfolio updated event
                await _mediator.Publish(new PortfolioUpdatedEvent
                {
                    AccountId = accountId,
                    TradeId = trade.Id,
                    Symbol = trade.Symbol,
                    Side = trade.Side,
                    Quantity = trade.Quantity,
                    Price = trade.Price,
                    RealizedPnL = trade.RealizedPnL,
                    UpdatedAt = DateTime.UtcNow
                }, cancellationToken);

                _logger.LogDebug("Portfolio updated successfully after trade {TradeId}", trade.Id);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error updating portfolio after trade {TradeId}", trade.Id);
                throw;
            }
        }

        /// <summary>
        /// Get portfolio summary for dashboard
        /// </summary>
        public async Task<PortfolioSummary> GetPortfolioSummaryAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                var riskMetrics = await CalculateRiskMetricsAsync(accountId, cancellationToken);
                var performance = await GetPerformanceAsync(accountId, null, null, cancellationToken);
                var allocation = await GetPortfolioAllocationAsync(accountId, cancellationToken);
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);

                var openPositions = positions.Where(p => p.Status == PositionStatus.Open).ToList();
                
                // Create list of positions with their values for sorting
                var positionValues = new List<(string Symbol, decimal Value)>();
                var totalPositionValue = 0m;
                foreach (var position in openPositions)
                {
                    var price = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    var value = position.Quantity * price;
                    positionValues.Add((position.Symbol, value));
                    totalPositionValue += value;
                }
                
                var topPositions = positionValues
                    .OrderByDescending(p => p.Value)
                    .Take(5)
                    .Select(p => p.Symbol)
                    .ToList();

                var riskLevel = DetermineRiskLevel(riskMetrics.CurrentDrawdown, riskMetrics.ValueAtRisk95);

                return new PortfolioSummary
                {
                    AccountId = accountId,
                    TotalValue = portfolioValue,
                    AvailableBalance = new Money(portfolioValue.Amount - totalPositionValue, portfolioValue.Currency),
                    UsedBalance = new Money(totalPositionValue, portfolioValue.Currency),
                    UnrealizedPnL = riskMetrics.UnrealizedPnL,
                    UnrealizedPnLPercentage = portfolioValue.Amount > 0 ? (riskMetrics.UnrealizedPnL / portfolioValue.Amount) * 100 : 0,
                    OpenPositionsCount = openPositions.Count,
                    TotalPositionValue = totalPositionValue,
                    AssetAllocation = allocation,
                    RiskMetrics = riskMetrics,
                    Performance = performance,
                    LastUpdated = DateTime.UtcNow,
                    TopPositions = topPositions,
                    RiskLevel = riskLevel
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting portfolio summary for account {AccountId}", accountId);
                throw;
            }
        }

        #region Private Helper Methods

        private async Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken cancellationToken)
        {
            // Try to get from market data repository first
            var marketData = await _marketDataRepository.GetLatestAsync(symbol, cancellationToken);
            if (marketData != null)
            {
                return marketData.ClosePrice;
            }

            // Fallback to external service (would be injected)
            throw new InvalidOperationException($"No price data available for symbol {symbol}");
        }

        private decimal CalculateMaxDrawdown(IEnumerable<Trade> trades)
        {
            if (!trades.Any()) return 0;

            var runningPnL = 0m;
            var peak = 0m;
            var maxDrawdown = 0m;

            foreach (var trade in trades.OrderBy(t => t.CreatedAt))
            {
                runningPnL += trade.RealizedPnL;
                if (runningPnL > peak)
                    peak = runningPnL;
                
                var drawdown = peak > 0 ? (peak - runningPnL) / peak * 100 : 0;
                if (drawdown > maxDrawdown)
                    maxDrawdown = drawdown;
            }

            return maxDrawdown;
        }

        private decimal CalculateCurrentDrawdown(IEnumerable<Trade> trades, decimal currentPnL)
        {
            if (!trades.Any()) return 0;

            var runningPnL = 0m;
            var peak = 0m;

            foreach (var trade in trades.OrderBy(t => t.CreatedAt))
            {
                runningPnL += trade.RealizedPnL;
                if (runningPnL > peak)
                    peak = runningPnL;
            }

            return peak > 0 ? Math.Max(0, (peak - currentPnL) / peak * 100) : 0;
        }

        private List<decimal> CalculateDailyReturns(IEnumerable<Trade> trades)
        {
            var returns = new List<decimal>();
            var dailyPnL = trades.GroupBy(t => t.CreatedAt.Date)
                              .Select(g => g.Sum(t => t.RealizedPnL))
                              .ToList();

            for (int i = 1; i < dailyPnL.Count; i++)
            {
                var previousDayValue = 10000 + dailyPnL.Take(i).Sum();
                var currentDayValue = previousDayValue + dailyPnL[i];
                var dailyReturn = (currentDayValue - previousDayValue) / previousDayValue;
                returns.Add(dailyReturn);
            }

            return returns;
        }

        private decimal CalculateSharpeRatio(List<decimal> returns, decimal riskFreeRate)
        {
            if (!returns.Any() || returns.Count < 2) return 0;

            var avgReturn = returns.Average();
            var returnStdDev = CalculateStandardDeviation(returns);
            var excessReturn = avgReturn - (riskFreeRate / 252m); // Daily risk-free rate

            return returnStdDev > 0 ? (excessReturn * (decimal)Math.Sqrt(252)) / returnStdDev : 0;
        }

        private decimal CalculateSortinoRatio(List<decimal> returns)
        {
            if (!returns.Any()) return 0;

            var avgReturn = returns.Average();
            var negativeReturns = returns.Where(r => r < 0).ToList();
            var downsideDeviation = negativeReturns.Any() ? CalculateStandardDeviation(negativeReturns) : 0;

            return downsideDeviation > 0 ? (avgReturn * (decimal)Math.Sqrt(252)) / downsideDeviation : 0;
        }

        private decimal CalculateVolatility(List<decimal> returns)
        {
            if (!returns.Any()) return 0;
            return CalculateStandardDeviation(returns) * (decimal)Math.Sqrt(252);
        }

        private decimal CalculateVaR(List<decimal> returns, decimal portfolioValue, decimal confidenceLevel)
        {
            if (!returns.Any()) return 0;

            var sortedReturns = returns.OrderBy(r => r).ToList();
            var varIndex = (int)Math.Floor((1 - confidenceLevel) * sortedReturns.Count);
            var varReturn = varIndex < sortedReturns.Count ? sortedReturns[varIndex] : sortedReturns.Last();

            return Math.Abs(varReturn * portfolioValue);
        }

        private decimal CalculateAnnualizedReturn(decimal totalReturn, DateTime startDate)
        {
            var days = (DateTime.UtcNow - startDate).TotalDays;
            if (days <= 0) return 0;

                var totalReturnRatio = (double)(totalReturn / 10000m);
            var daysDouble = days;
                var baseReturn = 1.0 + totalReturnRatio;
                var exponent = 365.0 / daysDouble;
                return (decimal)(Math.Pow(baseReturn, exponent) - 1.0);
        }

        private decimal CalculateMaxConsecutive(List<Trade> trades, bool wins)
        {
            var maxConsecutive = 0;
            var currentConsecutive = 0;

            foreach (var trade in trades.OrderBy(t => t.CreatedAt))
            {
                if ((wins && trade.RealizedPnL > 0) || (!wins && trade.RealizedPnL < 0))
                {
                    currentConsecutive++;
                    maxConsecutive = Math.Max(maxConsecutive, currentConsecutive);
                }
                else
                {
                    currentConsecutive = 0;
                }
            }

            return maxConsecutive;
        }

        private decimal CalculateStandardDeviation(List<decimal> values)
        {
            if (!values.Any()) return 0;

            var avg = values.Average();
            decimal sumOfSquares = 0;
            foreach (var x in values)
            {
                var diff = x - avg;
                sumOfSquares += diff * diff;  // No double/float involved!
            }

            var variance = sumOfSquares / values.Count;
            return (decimal)Math.Sqrt((double)variance);  // Convert to double for Math.Sqrt
        }

        private string DetermineRiskLevel(decimal drawdown, decimal valueAtRisk)
        {
            if (drawdown > 20 || valueAtRisk > 0.15m) return "CRITICAL";
            if (drawdown > 10 || valueAtRisk > 0.10m) return "HIGH";
            if (drawdown > 5 || valueAtRisk > 0.05m) return "MEDIUM";
            return "LOW";
        }

        /// <summary>
        /// Rebalance portfolio based on active strategies
        /// </summary>
        public async Task RebalanceAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogInformation("Starting strategy-based rebalancing for account {AccountId}", accountId);

                var account = await _accountRepository.GetByIdAsync(accountId, cancellationToken);
                if (account == null)
                {
                    _logger.LogWarning("Account {AccountId} not found for rebalancing", accountId);
                    return;
                }

                // Get portfolio strategies - would need repository in real implementation
                var strategies = new List<(Guid StrategyId, decimal Weight, bool IsActive)>
                {
                    // Mock data - in real implementation, fetch from PortfolioStrategy repository
                    (Guid.NewGuid(), 0.6m, true), // 60% Technical strategy
                    (Guid.NewGuid(), 0.4m, true)  // 40% AI strategy
                };

                foreach (var strategy in strategies.Where(s => s.IsActive && s.Weight > 0.5m))
                {
                    _logger.LogDebug("Processing strategy {StrategyId} with weight {Weight}", 
                        strategy.StrategyId, strategy.Weight);

                    // Adjust positions based on strategy weight
                    await AdjustPositionsAsync(strategy.StrategyId, accountId, cancellationToken);
                }

                _logger.LogInformation("Strategy-based rebalancing completed for account {AccountId}", accountId);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during strategy-based rebalancing for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Adjust positions for a specific strategy
        /// </summary>
        private async Task AdjustPositionsAsync(Guid strategyId, Guid accountId, CancellationToken cancellationToken)
        {
            try
            {
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                var openPositions = positions.Where(p => p.Status == PositionStatus.Open).ToList();

                foreach (var position in openPositions)
                {
                    // Calculate target position size based on strategy weight
                    var portfolioValue = await CalculatePortfolioValueAsync(accountId, cancellationToken);
                    var targetValue = portfolioValue.Amount * 0.1m; // 10% per position as example
                    var currentValue = position.Quantity * await GetCurrentPriceAsync(position.Symbol, cancellationToken);

                    if (Math.Abs(currentValue - targetValue) > portfolioValue.Amount * 0.05m) // 5% threshold
                    {
                        var adjustmentNeeded = targetValue - currentValue;
                        var action = adjustmentNeeded > 0 ? "INCREASE" : "DECREASE";

                        _logger.LogDebug("Position {Symbol} needs {Action} of {Amount}", 
                            position.Symbol, action, Math.Abs(adjustmentNeeded));

                        // In real implementation, this would create orders to adjust positions
                        await _mediator.Publish(new PositionAdjustmentEvent
                        {
                            AccountId = accountId,
                            StrategyId = strategyId,
                            Symbol = position.Symbol,
                            CurrentValue = currentValue,
                            TargetValue = targetValue,
                            AdjustmentAmount = adjustmentNeeded,
                            Action = action,
                            AdjustedAt = DateTime.UtcNow
                        }, cancellationToken);
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error adjusting positions for strategy {StrategyId}", strategyId);
                throw;
            }
        }

        #endregion
    }

    /// <summary>
    /// Event for portfolio updates
    /// </summary>
    public class PortfolioUpdatedEvent : INotification
    {
        public Guid AccountId { get; set; }
        public Guid TradeId { get; set; }
        public required string Symbol { get; set; }
        public OrderSide Side { get; set; }
        public decimal Quantity { get; set; }
        public decimal Price { get; set; }
        public decimal RealizedPnL { get; set; }
        public DateTime UpdatedAt { get; set; }
    }

    /// <summary>
    /// Event for position adjustments during rebalancing
    /// </summary>
    public class PositionAdjustmentEvent : INotification
    {
        public Guid AccountId { get; set; }
        public Guid StrategyId { get; set; }
        public required string Symbol { get; set; }
        public decimal CurrentValue { get; set; }
        public decimal TargetValue { get; set; }
        public decimal AdjustmentAmount { get; set; }
        public required string Action { get; set; } // "INCREASE" or "DECREASE"
        public DateTime AdjustedAt { get; set; }
    }
}
