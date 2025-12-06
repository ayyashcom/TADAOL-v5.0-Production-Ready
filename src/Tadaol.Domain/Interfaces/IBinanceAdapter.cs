using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Binance exchange adapter interface for trading operations
    /// Performance: <100ms API calls
    /// </summary>
    public interface IBinanceAdapter
    {
        /// <summary>
        /// Place a new order
        /// </summary>
        Task<OrderResult> PlaceOrderAsync(OrderRequest request, CancellationToken ct = default);

        /// <summary>
        /// Cancel an existing order
        /// </summary>
        Task<bool> CancelOrderAsync(string orderId, CancellationToken ct = default);

        /// <summary>
        /// Get account balance
        /// </summary>
        Task<AccountBalance> GetAccountBalanceAsync(CancellationToken ct = default);

        /// <summary>
        /// Get current market price
        /// </summary>
        Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Get order book
        /// </summary>
        Task<OrderBook> GetOrderBookAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Get trading symbols
        /// </summary>
        Task<IEnumerable<string>> GetSymbolsAsync(CancellationToken ct = default);
    }

    /// <summary>
    /// Order request for Binance
    /// </summary>
    public class OrderRequest
    {
        public string Symbol { get; set; } = string.Empty;
        public string Side { get; set; } = string.Empty;
        public decimal Quantity { get; set; }
        public decimal Price { get; set; }
        public string Type { get; set; } = string.Empty;
    }

    /// <summary>
    /// Order result from Binance
    /// </summary>
    public class OrderResult
    {
        public string OrderId { get; set; } = string.Empty;
        public bool Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    }

    /// <summary>
    /// Account balance information
    /// </summary>
    public class AccountBalance
    {
        public decimal TotalBalance { get; set; }
        public decimal AvailableBalance { get; set; }
        public decimal LockedBalance { get; set; }
        public Dictionary<string, decimal> AssetBalances { get; set; } = new();
    }

    /// <summary>
    /// Order book information
    /// </summary>
    public class OrderBook
    {
        public string Symbol { get; set; } = string.Empty;
        public List<BookEntry> Bids { get; set; } = new();
        public List<BookEntry> Asks { get; set; } = new();
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }

    /// <summary>
    /// Order book entry
    /// </summary>
    public class BookEntry
    {
        public decimal Price { get; set; }
        public decimal Quantity { get; set; }
    }
}
