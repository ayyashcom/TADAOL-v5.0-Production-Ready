using System;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Application.Interfaces
{
    /// <summary>
    /// Pricing service interface for real-time price calculations
    /// Performance: <50ms price calculations
    /// </summary>
    public interface IPricingService
    {
        /// <summary>
        /// Get current market price for a symbol
        /// </summary>
        Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Calculate position value
        /// </summary>
        Task<decimal> CalculatePositionValueAsync(string symbol, decimal quantity, CancellationToken ct = default);

        /// <summary>
        /// Get bid/ask spread
        /// </summary>
        Task<(decimal Bid, decimal Ask)> GetBidAskAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Calculate portfolio value
        /// </summary>
        Task<decimal> CalculatePortfolioValueAsync(Guid accountId, CancellationToken ct = default);
    }
}
