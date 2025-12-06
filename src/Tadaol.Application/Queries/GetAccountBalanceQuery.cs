using MediatR;
using System;
using System.ComponentModel.DataAnnotations;

namespace Tadaol.Application.Queries
{
    /// <summary>
    /// Query to get account balance information
    /// </summary>
    public class GetAccountBalanceQuery : IRequest<GetAccountBalanceResult>
    {
        /// <summary>
        /// Account ID to get balance for
        /// </summary>
        [Required(ErrorMessage = "Account ID is required")]
        public Guid AccountId { get; set; }

        /// <summary>
        /// User ID requesting the balance
        /// </summary>
        [Required(ErrorMessage = "User ID is required")]
        public Guid UserId { get; set; }

        /// <summary>
        /// Include unrealized P&L in calculation
        /// </summary>
        public bool IncludeUnrealizedPnL { get; set; } = true;

        /// <summary>
        /// Force refresh from exchange instead of using cached values
        /// </summary>
        public bool ForceRefresh { get; set; } = false;
    }

    /// <summary>
    /// Result of account balance query
    /// </summary>
    public class GetAccountBalanceResult
    {
        /// <summary>
        /// Account ID
        /// </summary>
        public Guid AccountId { get; set; }

        /// <summary>
        /// Currency (e.g., USDT, BTC)
        /// </summary>
        public required string Currency { get; set; }

        /// <summary>
        /// Total balance (including unrealized P&L)
        /// </summary>
        public decimal TotalBalance { get; set; }

        /// <summary>
        /// Total equity (balance + unrealized P&L) - alias for TotalBalance
        /// </summary>
        public decimal TotalEquity => TotalBalance;

        /// <summary>
        /// Available balance for trading
        /// </summary>
        public decimal AvailableBalance { get; set; }

        /// <summary>
        /// Used balance (margin + positions)
        /// </summary>
        public decimal UsedBalance { get; set; }

        /// <summary>
        /// Unrealized profit and loss
        /// </summary>
        public decimal UnrealizedPnL { get; set; }

        /// <summary>
        /// Realized profit and loss
        /// </summary>
        public decimal RealizedPnL { get; set; }

        /// <summary>
        /// Total margin used
        /// </summary>
        public decimal UsedMargin { get; set; }

        /// <summary>
        /// Available margin for new positions
        /// </summary>
        public decimal AvailableMargin { get; set; }

        /// <summary>
        /// Margin level percentage
        /// </summary>
        public decimal MarginLevel { get; set; }

        /// <summary>
        /// Total value of open positions
        /// </summary>
        public decimal PositionValue { get; set; }

        /// <summary>
        /// Number of open positions
        /// </summary>
        public int OpenPositionsCount { get; set; }

        /// <summary>
        /// Last updated timestamp
        /// </summary>
        public DateTime LastUpdated { get; set; }

        /// <summary>
        /// Exchange specific data
        /// </summary>
        public ExchangeBalanceData ExchangeData { get; set; } = null!;

        /// <summary>
        /// Success flag
        /// </summary>
        public bool Success { get; set; }

        /// <summary>
        /// Error message if query failed
        /// </summary>
        public string ErrorMessage { get; set; } = string.Empty;
    }

    /// <summary>
    /// Exchange specific balance data
    /// </summary>
    public class ExchangeBalanceData
    {
        /// <summary>
        /// Wallet balance from exchange
        /// </summary>
        public decimal WalletBalance { get; set; }

        /// <summary>
        /// Unlocked balance
        /// </summary>
        public decimal UnlockedBalance { get; set; }

        /// <summary>
        /// Locked balance
        /// </summary>
        public decimal LockedBalance { get; set; }

        /// <summary>
        /// Cross wallet balance (futures)
        /// </summary>
        public decimal CrossWalletBalance { get; set; }

        /// <summary>
        /// Unrealized P&L from exchange
        /// </summary>
        public decimal ExchangeUnrealizedPnL { get; set; }

        /// <summary>
        /// Maintenance margin required
        /// </summary>
        public decimal MaintenanceMargin { get; set; }

        /// <summary>
        /// Initial margin required
        /// </summary>
        public decimal InitialMargin { get; set; }

        /// <summary>
        /// Position margin used
        /// </summary>
        public decimal PositionMargin { get; set; }

        /// <summary>
        /// Order margin used
        /// </summary>
        public decimal OrderMargin { get; set; }
    }
}
