using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Services
{
    /// <summary>
    /// Portfolio Manager Domain Service for managing trading portfolios
    /// </summary>
    public interface IPortfolioManager
    {
        /// <summary>
        /// Calculate total portfolio value including unrealized P&L
        /// </summary>
        Task<Money> CalculatePortfolioValueAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Get portfolio allocation by asset
        /// </summary>
        Task<Dictionary<string, decimal>> GetPortfolioAllocationAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Rebalance portfolio based on target allocation
        /// </summary>
        Task<RebalanceResult> RebalancePortfolioAsync(Guid accountId, Dictionary<string, decimal> targetAllocation, CancellationToken cancellationToken = default);
        Task RebalanceAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Check if new position exceeds portfolio limits
        /// </summary>
        Task<PositionValidationResult> ValidateNewPositionAsync(Guid accountId, string symbol, decimal quantity, decimal price, CancellationToken cancellationToken = default);

        /// <summary>
        /// Calculate portfolio risk metrics
        /// </summary>
        Task<PortfolioRiskMetrics> CalculateRiskMetricsAsync(Guid accountId, CancellationToken cancellationToken = default);

        /// <summary>
        /// Get portfolio performance metrics
        /// </summary>
        Task<PortfolioPerformance> GetPerformanceAsync(Guid accountId, DateTime? startDate = null, DateTime? endDate = null, CancellationToken cancellationToken = default);

        /// <summary>
        /// Calculate position sizing based on risk rules
        /// </summary>
        Task<PositionSizingResult> CalculatePositionSizeAsync(Guid accountId, string symbol, decimal riskPercentage, decimal stopLossPercentage, CancellationToken cancellationToken = default);

        /// <summary>
        /// Update portfolio after trade execution
        /// </summary>
        Task UpdatePortfolioAfterTradeAsync(Guid accountId, Trade trade, CancellationToken cancellationToken = default);

        /// <summary>
        /// Get portfolio summary for dashboard
        /// </summary>
        Task<PortfolioSummary> GetPortfolioSummaryAsync(Guid accountId, CancellationToken cancellationToken = default);
    }

    /// <summary>
    /// Result of portfolio rebalancing
    /// </summary>
    public class RebalanceResult
    {
        public bool Success { get; set; }
        public string? ErrorMessage { get; set; }
        public List<RebalanceAction> Actions { get; set; } = new();
        public decimal TotalValueBefore { get; set; }
        public decimal TotalValueAfter { get; set; }
        public DateTime RebalancedAt { get; set; }
    }

    /// <summary>
    /// Rebalancing action for a specific asset
    /// </summary>
    public class RebalanceAction
    {
        public string Symbol { get; set; } = string.Empty;
        public decimal CurrentAllocation { get; set; }
        public decimal TargetAllocation { get; set; }
        public decimal CurrentValue { get; set; }
        public decimal TargetValue { get; set; }
        public decimal ActionValue { get; set; } // Positive = buy, Negative = sell
        public string ActionType { get; set; } = string.Empty; // "BUY" or "SELL"
    }

    /// <summary>
    /// Result of position validation
    /// </summary>
    public class PositionValidationResult
    {
        public bool IsValid { get; set; }
        public string? ErrorMessage { get; set; }
        public decimal CurrentPositionValue { get; set; }
        public decimal ProposedPositionValue { get; set; }
        public decimal TotalPortfolioValue { get; set; }
        public decimal PositionPercentage { get; set; }
        public decimal MaxAllowedPercentage { get; set; }
        public bool WouldExceedLimit { get; set; }
    }

    /// <summary>
    /// Portfolio risk metrics
    /// </summary>
    public class PortfolioRiskMetrics
    {
        public decimal TotalValue { get; set; }
        public decimal UnrealizedPnL { get; set; }
        public decimal RealizedPnL { get; set; }
        public decimal TotalPnL { get; set; }
        public decimal MaxDrawdown { get; set; }
        public decimal CurrentDrawdown { get; set; }
        public decimal SharpeRatio { get; set; }
        public decimal SortinoRatio { get; set; }
        public decimal Volatility { get; set; }
        public decimal ValueAtRisk95 { get; set; } // VaR at 95% confidence
        public decimal Beta { get; set; }
        public int OpenPositionsCount { get; set; }
        public decimal LargestPositionPercentage { get; set; }
        public DateTime CalculatedAt { get; set; }
    }

    /// <summary>
    /// Portfolio performance metrics
    /// </summary>
    public class PortfolioPerformance
    {
        public decimal TotalReturn { get; set; }
        public decimal AnnualizedReturn { get; set; }
        public decimal TotalReturnPercentage { get; set; }
        public decimal WinRate { get; set; }
        public decimal ProfitFactor { get; set; }
        public decimal AverageWin { get; set; }
        public decimal AverageLoss { get; set; }
        public int TotalTrades { get; set; }
        public int WinningTrades { get; set; }
        public int LosingTrades { get; set; }
        public decimal MaxConsecutiveWins { get; set; }
        public decimal MaxConsecutiveLosses { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
    }

    /// <summary>
    /// Position sizing result
    /// </summary>
    public class PositionSizingResult
    {
        public bool Success { get; set; }
        public string? ErrorMessage { get; set; }
        public decimal SuggestedQuantity { get; set; }
        public decimal PositionValue { get; set; }
        public decimal RiskAmount { get; set; }
        public decimal StopLossPrice { get; set; }
        public decimal TakeProfitPrice { get; set; }
        public decimal RiskRewardRatio { get; set; }
        public decimal PositionPercentage { get; set; }
        public DateTime CalculatedAt { get; set; }
    }

    /// <summary>
    /// Portfolio summary for dashboard
    /// </summary>
    public class PortfolioSummary
    {
        public Guid AccountId { get; set; }
        public Money TotalValue { get; set; }
        public Money AvailableBalance { get; set; }
        public Money UsedBalance { get; set; }
        public decimal UnrealizedPnL { get; set; }
        public decimal UnrealizedPnLPercentage { get; set; }
        public int OpenPositionsCount { get; set; }
        public decimal TotalPositionValue { get; set; }
        public Dictionary<string, decimal> AssetAllocation { get; set; } = new();
        public PortfolioRiskMetrics? RiskMetrics { get; set; }
        public PortfolioPerformance? Performance { get; set; }
        public DateTime LastUpdated { get; set; }
        public List<string> TopPositions { get; set; } = new();
        public string RiskLevel { get; set; } = string.Empty; // "LOW", "MEDIUM", "HIGH", "CRITICAL"
    }
}
