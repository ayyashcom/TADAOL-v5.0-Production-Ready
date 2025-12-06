using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Services
{
    /// <summary>
    /// Position Domain Service for managing trading positions
    /// </summary>
    public interface IPositionDomainService
    {
        /// <summary>
        /// Open a new position
        /// </summary>
        Task<Position> OpenPositionAsync(Guid accountId, string symbol, OrderSide side, decimal quantity, decimal price, CancellationToken cancellationToken = default);

        /// <summary>
        /// Close an existing position
        /// </summary>
        Task<Position> ClosePositionAsync(Guid positionId, decimal closePrice, DateTime closeTime, CancellationToken cancellationToken = default);

        /// <summary>
        /// Update position with new trade
        /// </summary>
        Task<Position> UpdatePositionWithTradeAsync(Position position, Trade trade, CancellationToken cancellationToken = default);

        /// <summary>
        /// Calculate position P&L
        /// </summary>
        Task<decimal> CalculatePositionPnLAsync(Position position, decimal currentPrice, CancellationToken cancellationToken = default);

        /// <summary>
        /// Get position by account and symbol
        /// </summary>
        Task<Position> GetOpenPositionAsync(Guid accountId, string symbol, CancellationToken cancellationToken = default);

        /// <summary>
        /// Get all open positions for account
        /// </summary>
        Task<List<Position>> GetOpenPositionsAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Calculate position metrics
        /// </summary>
        Task<PositionMetrics> CalculatePositionMetricsAsync(Position position, CancellationToken cancellationToken = default);

        /// <summary>
        /// Validate position for trading
        /// </summary>
        Task<PositionValidationResult> ValidatePositionAsync(Position position, CancellationToken cancellationToken = default);

        /// <summary>
        /// Auto-close positions based on risk rules
        /// </summary>
        Task<List<PositionCloseResult>> AutoClosePositionsAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Calculate position exposure
        /// </summary>
        Task<PositionExposure> CalculatePositionExposureAsync(Position position, CancellationToken cancellationToken = default);

        /// <summary>
        /// Sync position with external data
        /// </summary>
        Task<Position> SyncPositionAsync(Position position, decimal currentPrice, decimal? currentQuantity = null, CancellationToken cancellationToken = default);
    }

    /// <summary>
    /// Position metrics
    /// </summary>
    public class PositionMetrics
    {
        public decimal UnrealizedPnL { get; set; }
        public decimal UnrealizedPnLPercentage { get; set; }
        public decimal RealizedPnL { get; set; }
        public decimal TotalPnL { get; set; }
        public decimal CurrentValue { get; set; }
        public decimal EntryValue { get; set; }
        public decimal VolumeWeightedAveragePrice { get; set; }
        public decimal PriceChange { get; set; }
        public decimal PriceChangePercentage { get; set; }
        public TimeSpan HoldDuration { get; set; }
        public int TradeCount { get; set; }
        public decimal AverageTradeSize { get; set; }
        public decimal MaxPrice { get; set; }
        public decimal MinPrice { get; set; }
        public decimal Volatility { get; set; }
        public decimal RiskRewardRatio { get; set; }
        public DateTime CalculatedAt { get; set; }
    }

    /// <summary>
    /// Position auto-close result
    /// </summary>
    public class PositionCloseResult
    {
        public bool Success { get; set; }
        public string ErrorMessage { get; set; }
        public Guid PositionId { get; set; }
        public string Symbol { get; set; }
        public decimal CloseQuantity { get; set; }
        public decimal ClosePrice { get; set; }
        public decimal FinalPnL { get; set; }
        public string CloseReason { get; set; } // "STOP_LOSS", "TAKE_PROFIT", "RISK_LIMIT", "MANUAL"
        public DateTime ClosedAt { get; set; }
    }

    /// <summary>
    /// Position exposure information
    /// </summary>
    public class PositionExposure
    {
        public decimal NotionalValue { get; set; }
        public decimal MarketValue { get; set; }
        public decimal MarginRequirement { get; set; }
        public decimal Leverage { get; set; }
        public decimal MaxLoss { get; set; }
        public decimal MaxGain { get; set; }
        public decimal BreakEvenPrice { get; set; }
        public decimal RiskPercentage { get; set; }
        public decimal PortfolioPercentage { get; set; }
        public bool IsOverLeveraged { get; set; }
        public bool IsRiskExceeded { get; set; }
        public DateTime CalculatedAt { get; set; }
    }
}
