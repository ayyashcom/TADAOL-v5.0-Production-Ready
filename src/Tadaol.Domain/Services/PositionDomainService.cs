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
    /// Position Domain Service implementation
    /// </summary>
    public class PositionDomainService : IPositionDomainService
    {
        private readonly IPositionRepository _positionRepository;
        private readonly ITradeRepository _tradeRepository;
        private readonly IMarketDataRepository _marketDataRepository;
        private readonly IAccountRepository _accountRepository;
        private readonly IMediator _mediator;
        private readonly ILogger<PositionDomainService> _logger;

        public PositionDomainService(
            IPositionRepository positionRepository,
            ITradeRepository tradeRepository,
            IMarketDataRepository marketDataRepository,
            IAccountRepository accountRepository,
            IMediator mediator,
            ILogger<PositionDomainService> logger)
        {
            _positionRepository = positionRepository ?? throw new ArgumentNullException(nameof(positionRepository));
            _tradeRepository = tradeRepository ?? throw new ArgumentNullException(nameof(tradeRepository));
            _marketDataRepository = marketDataRepository ?? throw new ArgumentNullException(nameof(marketDataRepository));
            _accountRepository = accountRepository ?? throw new ArgumentNullException(nameof(accountRepository));
            _mediator = mediator ?? throw new ArgumentNullException(nameof(mediator));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Open a new position
        /// </summary>
        public async Task<Position> OpenPositionAsync(Guid accountId, string symbol, OrderSide side, decimal quantity, decimal price, CancellationToken cancellationToken = default)
        {
            try
            {
                _logger.LogDebug("Opening new position for account {AccountId}, symbol {Symbol}, side {Side}", accountId, symbol, side);

                // Check if there's already an open position for this symbol
                var existingPosition = await GetOpenPositionAsync(accountId, symbol, cancellationToken);
                
                if (existingPosition != null)
                {
                    // Update existing position
                    return await UpdateExistingPositionAsync(existingPosition, side, quantity, price, cancellationToken);
                }

                // Create new position
                var position = new Position(accountId, (PositionSide)side, quantity, price)
                {
                    Symbol = symbol,
                    Status = PositionStatus.Open,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                await _positionRepository.AddAsync(position, cancellationToken);

                // Publish position opened event
                await _mediator.Publish(new PositionOpenedEvent
                {
                    PositionId = position.Id,
                    AccountId = accountId,
                    Symbol = symbol,
                    Side = side,
                    Quantity = quantity,
                    Price = price,
                    OpenedAt = DateTime.UtcNow
                }, cancellationToken);

                _logger.LogInformation("New position opened: {PositionId} for account {AccountId}, symbol {Symbol}", position.Id, accountId, symbol);

                return position;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error opening position for account {AccountId}, symbol {Symbol}", accountId, symbol);
                throw;
            }
        }

        /// <summary>
        /// Close an existing position
        /// </summary>
        public async Task<Position> ClosePositionAsync(Guid positionId, decimal closePrice, DateTime closeTime, CancellationToken cancellationToken = default)
        {
            try
            {
                var position = await _positionRepository.GetByIdAsync(positionId, cancellationToken);
                if (position == null)
                {
                    throw new InvalidOperationException($"Position {positionId} not found");
                }

                if (position.Status != PositionStatus.Open)
                {
                    throw new InvalidOperationException($"Position {positionId} is not open");
                }

                // Calculate final P&L
                var finalPnL = await CalculatePositionPnLAsync(position, closePrice, cancellationToken);

                // Update position
                position.Status = PositionStatus.Closed;
                position.ClosedAt = closeTime;
                position.ExitPrice = closePrice;
                position.UpdatedAt = DateTime.UtcNow;

                await _positionRepository.UpdateAsync(position, cancellationToken);

                // Publish position closed event
                await _mediator.Publish(new PositionClosedEvent
                {
                    PositionId = position.Id,
                    AccountId = position.AccountId,
                    Symbol = position.Symbol,
                    Side = (OrderSide)position.Side,
                    FinalPnL = finalPnL,
                    ClosePrice = closePrice,
                    ClosedAt = closeTime
                }, cancellationToken);

                _logger.LogInformation("Position closed: {PositionId} with P&L: {PnL}", position.Id, finalPnL);

                return position;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error closing position {PositionId}", positionId);
                throw;
            }
        }

        /// <summary>
        /// Update position with new trade
        /// </summary>
        public async Task<Position> UpdatePositionWithTradeAsync(Position position, Trade trade, CancellationToken cancellationToken = default)
        {
            try
            {
                // Calculate new volume-weighted average price
                var totalVolume = position.Quantity + trade.Quantity;
                var weightedPrice = ((position.Quantity * position.EntryPrice) + (trade.Quantity * trade.Price)) / totalVolume;

                position.Quantity = totalVolume;
                position.EntryPrice = weightedPrice;
                position.UpdatedAt = DateTime.UtcNow;

                await _positionRepository.UpdateAsync(position, cancellationToken);

                _logger.LogDebug("Position {PositionId} updated with trade {TradeId}, new quantity: {Quantity}", 
                    position.Id, trade.Id, position.Quantity);

                return position;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error updating position {PositionId} with trade {TradeId}", position.Id, trade.Id);
                throw;
            }
        }

        /// <summary>
        /// Calculate position P&L
        /// </summary>
        public async Task<decimal> CalculatePositionPnLAsync(Position position, decimal currentPrice, CancellationToken cancellationToken = default)
        {
            try
            {
                if (position.Side == PositionSide.Long)
                {
                    return (currentPrice - position.EntryPrice) * position.Quantity;
                }
                else // Short
                {
                    return (position.EntryPrice - currentPrice) * position.Quantity;
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating P&L for position {PositionId}", position.Id);
                throw;
            }
        }

        /// <summary>
        /// Get position by account and symbol
        /// </summary>
        public async Task<Position> GetOpenPositionAsync(Guid accountId, string symbol, CancellationToken cancellationToken = default)
        {
            try
            {
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                return positions.FirstOrDefault(p => p.Symbol == symbol && p.Status == PositionStatus.Open);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting open position for account {AccountId}, symbol {Symbol}", accountId, symbol);
                throw;
            }
        }

        /// <summary>
        /// Get all open positions for account
        /// </summary>
        public async Task<List<Position>> GetOpenPositionsAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
                return positions.Where(p => p.Status == PositionStatus.Open).ToList();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting open positions for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Calculate position metrics
        /// </summary>
        public async Task<PositionMetrics> CalculatePositionMetricsAsync(Position position, CancellationToken cancellationToken = default)
        {
            try
            {
                var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                var unrealizedPnL = await CalculatePositionPnLAsync(position, currentPrice, cancellationToken);
                var currentValue = position.Quantity * currentPrice;
                var entryValue = position.Quantity * position.EntryPrice;
                
                var trades = await _tradeRepository.GetByPositionAsync(position.Id, cancellationToken);
                var realizedPnL = trades.Where(t => t.ClosedAt.HasValue).Sum(t => t.RealizedPnL);

                var priceChange = currentPrice - position.EntryPrice;
                var priceChangePercentage = (priceChange / position.EntryPrice) * 100;
                var holdDuration = position.CreatedAt != default ? DateTime.UtcNow - position.CreatedAt : TimeSpan.Zero;
                
                // Calculate volume-weighted average price
                var volumeWeightedAveragePrice = CalculateVolumeWeightedAveragePrice(position, trades);
                
                // Calculate volatility (simplified)
                var volatility = await CalculatePositionVolatilityAsync(position.Symbol, cancellationToken);

                // Calculate risk/reward ratio
                var riskRewardRatio = CalculateRiskRewardRatio(position, currentPrice);

                return new PositionMetrics
                {
                    UnrealizedPnL = unrealizedPnL,
                    UnrealizedPnLPercentage = entryValue > 0 ? (unrealizedPnL / entryValue) * 100 : 0,
                    RealizedPnL = realizedPnL,
                    TotalPnL = unrealizedPnL + realizedPnL,
                    CurrentValue = currentValue,
                    EntryValue = entryValue,
                    VolumeWeightedAveragePrice = volumeWeightedAveragePrice,
                    PriceChange = priceChange,
                    PriceChangePercentage = priceChangePercentage,
                    HoldDuration = holdDuration,
                    TradeCount = trades.Count(),
                    AverageTradeSize = trades.Any() ? trades.Average(t => t.Quantity) : 0,
                    MaxPrice = trades.Any() ? trades.Max(t => t.Price) : position.EntryPrice,
                    MinPrice = trades.Any() ? trades.Min(t => t.Price) : position.EntryPrice,
                    Volatility = volatility,
                    RiskRewardRatio = riskRewardRatio,
                    CalculatedAt = DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating metrics for position {PositionId}", position.Id);
                throw;
            }
        }

        /// <summary>
        /// Validate position for trading
        /// </summary>
        public async Task<PositionValidationResult> ValidatePositionAsync(Position position, CancellationToken cancellationToken = default)
        {
            try
            {
                var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                var currentValue = position.Quantity * currentPrice;
                var portfolioValue = await GetAccountPortfolioValueAsync(position.AccountId, cancellationToken);
                
                var positionPercentage = (currentValue / portfolioValue) * 100;
                var maxAllowedPercentage = 10.0m; // Default max 10% per position

                var isValid = positionPercentage <= maxAllowedPercentage;

                return new PositionValidationResult
                {
                    IsValid = isValid,
                    CurrentPositionValue = currentValue,
                    ProposedPositionValue = currentValue,
                    TotalPortfolioValue = portfolioValue,
                    PositionPercentage = positionPercentage,
                    MaxAllowedPercentage = maxAllowedPercentage,
                    WouldExceedLimit = !isValid,
                    ErrorMessage = !isValid ? $"Position exceeds maximum allowed percentage of {maxAllowedPercentage}%" : null
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error validating position {PositionId}", position.Id);
                return new PositionValidationResult
                {
                    IsValid = false,
                    ErrorMessage = ex.Message
                };
            }
        }

        /// <summary>
        /// Auto-close positions based on risk rules
        /// </summary>
        public async Task<List<PositionCloseResult>> AutoClosePositionsAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            try
            {
                var results = new List<PositionCloseResult>();
                var openPositions = await GetOpenPositionsAsync(accountId, cancellationToken);

                foreach (var position in openPositions)
                {
                    var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                    var pnl = await CalculatePositionPnLAsync(position, currentPrice, cancellationToken);
                    
                    var closeResult = await EvaluatePositionForAutoCloseAsync(position, currentPrice, pnl, cancellationToken);
                    if (closeResult != null)
                    {
                        results.Add(closeResult);
                    }
                }

                return results;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error auto-closing positions for account {AccountId}", accountId);
                throw;
            }
        }

        /// <summary>
        /// Calculate position exposure
        /// </summary>
        public async Task<PositionExposure> CalculatePositionExposureAsync(Position position, CancellationToken cancellationToken = default)
        {
            try
            {
                var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                var marketValue = position.Quantity * currentPrice;
                var portfolioValue = await GetAccountPortfolioValueAsync(position.AccountId, cancellationToken);
                
                var marginRequirement = marketValue * 0.1m; // Simplified 10% margin
                var leverage = marketValue / marginRequirement;
                var notionalValue = position.Quantity * position.EntryPrice;
                
                var maxLoss = position.Side == PositionSide.Long 
                    ? marketValue // Can lose entire market value for long
                    : marketValue * 2; // Theoretically unlimited loss for short, but cap at 2x value
                    
                var maxGain = position.Side == PositionSide.Long 
                    ? marketValue * 2 // Theoretically unlimited gain for long, but cap at 2x
                    : marketValue; // Max gain for short is market value (price goes to 0)
                    
                var breakEvenPrice = position.EntryPrice;
                var riskPercentage = portfolioValue > 0 ? (maxLoss / portfolioValue) * 100 : 0;
                var portfolioPercentage = portfolioValue > 0 ? (marketValue / portfolioValue) * 100 : 0;

                return new PositionExposure
                {
                    NotionalValue = notionalValue,
                    MarketValue = marketValue,
                    MarginRequirement = marginRequirement,
                    Leverage = leverage,
                    MaxLoss = maxLoss,
                    MaxGain = maxGain,
                    BreakEvenPrice = breakEvenPrice,
                    RiskPercentage = riskPercentage,
                    PortfolioPercentage = portfolioPercentage,
                    IsOverLeveraged = leverage > 10m, // Max 10x leverage
                    IsRiskExceeded = riskPercentage > 20m, // Max 20% portfolio risk
                    CalculatedAt = DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating exposure for position {PositionId}", position.Id);
                throw;
            }
        }

        /// <summary>
        /// Sync position with external data
        /// </summary>
        public async Task<Position> SyncPositionAsync(Position position, decimal currentPrice, decimal? currentQuantity = null, CancellationToken cancellationToken = default)
        {
            try
            {
                if (currentQuantity.HasValue && currentQuantity.Value != position.Quantity)
                {
                    _logger.LogWarning("Position quantity mismatch detected for {PositionId}: local={LocalQty}, external={ExternalQty}", 
                        position.Id, position.Quantity, currentQuantity.Value);
                    
                    // Update quantity from external source
                    position.Quantity = currentQuantity.Value;
                }

                position.EntryPrice = currentPrice; // Update with latest price
                position.UpdatedAt = DateTime.UtcNow;

                await _positionRepository.UpdateAsync(position, cancellationToken);

                _logger.LogDebug("Position {PositionId} synced with external data", position.Id);

                return position;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error syncing position {PositionId}", position.Id);
                throw;
            }
        }

        #region Private Helper Methods

        private async Task<Position> UpdateExistingPositionAsync(Position existingPosition, OrderSide side, decimal quantity, decimal price, CancellationToken cancellationToken)
        {
            if (existingPosition.Side != (PositionSide)side)
            {
                // Opposite side - reduce or close position
                if (quantity >= existingPosition.Quantity)
                {
                    // Close position completely
                    return await ClosePositionAsync(existingPosition.Id, price, DateTime.UtcNow, cancellationToken);
                }
                else
                {
                    // Reduce position
                    existingPosition.Quantity -= quantity;
                    existingPosition.UpdatedAt = DateTime.UtcNow;
                    await _positionRepository.UpdateAsync(existingPosition, cancellationToken);
                }
            }
            else
            {
                // Same side - increase position
                var totalVolume = existingPosition.Quantity + quantity;
                var weightedPrice = ((existingPosition.Quantity * existingPosition.EntryPrice) + (quantity * price)) / totalVolume;

                existingPosition.Quantity = totalVolume;
                existingPosition.EntryPrice = weightedPrice;
                existingPosition.UpdatedAt = DateTime.UtcNow;

                await _positionRepository.UpdateAsync(existingPosition, cancellationToken);
            }

            return existingPosition;
        }

        private async Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken cancellationToken)
        {
            var marketData = await _marketDataRepository.GetLatestAsync(symbol, cancellationToken);
            if (marketData != null)
            {
                return marketData.ClosePrice;
            }

            throw new InvalidOperationException($"No price data available for symbol {symbol}");
        }

        private async Task<decimal> GetAccountPortfolioValueAsync(Guid accountId, CancellationToken cancellationToken)
        {
            var account = await _accountRepository.GetByIdAsync(accountId, cancellationToken);
            if (account == null)
                throw new InvalidOperationException($"Account {accountId} not found");

            var positions = await _positionRepository.GetByAccountAsync(accountId, cancellationToken);
            var totalValue = account.Balance;

            foreach (var position in positions.Where(p => p.Status == PositionStatus.Open))
            {
                var currentPrice = await GetCurrentPriceAsync(position.Symbol, cancellationToken);
                totalValue += position.Quantity * currentPrice;
            }

            return totalValue;
        }

        private decimal CalculateVolumeWeightedAveragePrice(Position position, IEnumerable<Trade> trades)
        {
            if (!trades.Any()) return position.EntryPrice;

            var totalVolume = trades.Sum(t => t.Quantity);
            var weightedSum = trades.Sum(t => t.Quantity * t.Price);
            
            return totalVolume > 0 ? weightedSum / totalVolume : position.EntryPrice;
        }

        private async Task<decimal> CalculatePositionVolatilityAsync(string symbol, CancellationToken cancellationToken)
        {
            try
            {
                // Get last 30 days of data for volatility calculation
                var marketData = await _marketDataRepository.GetHistoryAsync(symbol, DateTime.UtcNow.AddDays(-30), DateTime.UtcNow, cancellationToken);
                if (!marketData.Any()) return 0;

                var prices = marketData.Select(d => d.ClosePrice).ToList();
                var returns = new List<decimal>();

                for (int i = 1; i < prices.Count; i++)
                {
                    var dailyReturn = (prices[i] - prices[i - 1]) / prices[i - 1];
                    returns.Add(dailyReturn);
                }

                if (!returns.Any()) return 0;

                var avgReturn = returns.Average();
                var variance = returns.Average(r => Math.Pow((double)(r - avgReturn), 2));
                var dailyVolatility = (decimal)Math.Sqrt(variance);
                
                // Annualize volatility
                return dailyVolatility * (decimal)Math.Sqrt(252);
            }
            catch
            {
                return 0; // Return 0 if volatility calculation fails
            }
        }

        private decimal CalculateRiskRewardRatio(Position position, decimal currentPrice)
        {
            var unrealizedPnL = position.Side == PositionSide.Long 
                ? (currentPrice - position.EntryPrice) * position.Quantity
                : (position.EntryPrice - currentPrice) * position.Quantity;

            // Simplified risk/reward: use 2:1 ratio as default
            var potentialLoss = position.Quantity * Math.Abs(currentPrice - position.EntryPrice);
            var potentialGain = potentialLoss * 2;

            return potentialLoss > 0 ? potentialGain / potentialLoss : 0;
        }

        private async Task<PositionCloseResult> EvaluatePositionForAutoCloseAsync(Position position, decimal currentPrice, decimal pnl, CancellationToken cancellationToken)
        {
            var pnlPercentage = (pnl / (position.EntryPrice * position.Quantity)) * 100;
            var maxLossPercentage = -5.0m; // Auto-close at 5% loss
            var maxGainPercentage = 10.0m; // Auto-close at 10% gain

            if (pnlPercentage <= maxLossPercentage)
            {
                return new PositionCloseResult
                {
                    Success = true,
                    PositionId = position.Id,
                    Symbol = position.Symbol,
                    CloseQuantity = position.Quantity,
                    ClosePrice = currentPrice,
                    FinalPnL = pnl,
                    CloseReason = "STOP_LOSS",
                    ClosedAt = DateTime.UtcNow
                };
            }

            if (pnlPercentage >= maxGainPercentage)
            {
                return new PositionCloseResult
                {
                    Success = true,
                    PositionId = position.Id,
                    Symbol = position.Symbol,
                    CloseQuantity = position.Quantity,
                    ClosePrice = currentPrice,
                    FinalPnL = pnl,
                    CloseReason = "TAKE_PROFIT",
                    ClosedAt = DateTime.UtcNow
                };
            }

            return null; // No auto-close needed
        }

        #endregion
    }

    /// <summary>
    /// Event for position opened
    /// </summary>
    public class PositionOpenedEvent : INotification
    {
        public Guid PositionId { get; set; }
        public Guid AccountId { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public OrderSide Side { get; set; }
        public decimal Quantity { get; set; }
        public decimal Price { get; set; }
        public DateTime OpenedAt { get; set; }
    }

    /// <summary>
    /// Event for position closed
    /// </summary>
    public class PositionClosedEvent : INotification
    {
        public Guid PositionId { get; set; }
        public Guid AccountId { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public OrderSide Side { get; set; }
        public decimal FinalPnL { get; set; }
        public decimal ClosePrice { get; set; }
        public DateTime ClosedAt { get; set; }
    }
}
