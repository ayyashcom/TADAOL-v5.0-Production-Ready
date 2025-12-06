using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Interfaces;

namespace Tadaol.Application.Interfaces
{
    /// <summary>
    /// Market data service interface for dual provider strategy
    /// Purpose: Provide unified interface for market data operations
    /// </summary>
    public interface IMarketDataService : IForexCryptoDataStreamer
    {
        /// <summary>
        /// Get current price using appropriate provider
        /// </summary>
        Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Get order book using appropriate provider
        /// </summary>
        Task<OrderBook> GetOrderBookAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Get trading symbols using appropriate provider
        /// </summary>
        Task<IEnumerable<string>> GetSymbolsAsync(CancellationToken ct = default);
    }
}
