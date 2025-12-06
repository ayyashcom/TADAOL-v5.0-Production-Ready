using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Interface for streaming real-time Forex and Crypto market data
    /// Performance: <50ms WebSocket response times
    /// Purpose: Provide real-time bid/ask depth for demo/paper trading accounts
    /// </summary>
    public interface IForexCryptoDataStreamer
    {
        /// <summary>
        /// Get real-time bid/ask depth for a symbol
        /// </summary>
        /// <param name="symbol">Trading symbol (e.g., "BTCUSDT", "EURUSD")</param>
        /// <param name="depth">Depth levels to retrieve (default: 10)</param>
        /// <param name="ct">Cancellation token</param>
        /// <returns>BidAskDepth with real-time market data</returns>
        Task<BidAskDepth> GetBidAskDepthAsync(string symbol, int depth = 10, CancellationToken ct = default);

        /// <summary>
        /// Get current spread information
        /// </summary>
        /// <param name="symbol">Trading symbol</param>
        /// <param name="ct">Cancellation token</param>
        /// <returns>Spread information</returns>
        Task<SpreadInfo> GetCurrentSpreadAsync(string symbol, CancellationToken ct = default);

        /// <summary>
        /// Stream real-time market data for multiple symbols
        /// </summary>
        /// <param name="symbols">List of symbols to stream</param>
        /// <param name="dataCallback">Callback for real-time data updates</param>
        /// <param name="ct">Cancellation token</param>
        /// <returns>Stream connection status</returns>
        Task<StreamConnection> StartStreamingAsync(IEnumerable<string> symbols, 
            Action<MarketDataUpdate> dataCallback, CancellationToken ct = default);

        /// <summary>
        /// Stop streaming for specific symbols
        /// </summary>
        /// <param name="symbols">Symbols to stop streaming</param>
        /// <param name="ct">Cancellation token</param>
        Task StopStreamingAsync(IEnumerable<string> symbols, CancellationToken ct = default);

        /// <summary>
        /// Get supported symbols for streaming
        /// </summary>
        /// <param name="ct">Cancellation token</param>
        /// <returns>List of supported streaming symbols</returns>
        Task<IEnumerable<string>> GetSupportedSymbolsAsync(CancellationToken ct = default);

        /// <summary>
        /// Check connection status
        /// </summary>
        /// <returns>Connection status</returns>
        ConnectionStatus GetConnectionStatus();

        /// <summary>
        /// Connect to the streaming service
        /// </summary>
        /// <param name="ct">Cancellation token</param>
        Task<bool> ConnectAsync(CancellationToken ct = default);

        /// <summary>
        /// Disconnect from the streaming service
        /// </summary>
        Task DisconnectAsync(CancellationToken ct = default);
    }

    /// <summary>
    /// Bid/Ask depth information
    /// </summary>
    public class BidAskDepth
    {
        public string Symbol { get; set; } = string.Empty;
        public List<BidAskEntry> Bids { get; set; } = new();
        public List<BidAskEntry> Asks { get; set; } = new();
        public decimal BestBid { get; set; }
        public decimal BestAsk { get; set; }
        public decimal Spread { get; set; }
        public DateTime Timestamp { get; set; } = DateTime.UtcNow;
        public string Source { get; set; } = string.Empty; // FCS or Binance
    }

    /// <summary>
    /// Individual bid/ask entry
    /// </summary>
    public class BidAskEntry
    {
        public decimal Price { get; set; }
        public decimal Quantity { get; set; }
        public DateTime Timestamp { get; set; } = DateTime.UtcNow;
    }

    /// <summary>
    /// Spread information
    /// </summary>
    public class SpreadInfo
    {
        public string Symbol { get; set; } = string.Empty;
        public decimal Bid { get; set; }
        public decimal Ask { get; set; }
        public decimal Spread { get; set; }
        public decimal SpreadPercentage { get; set; }
        public DateTime Timestamp { get; set; } = DateTime.UtcNow;
        public string Source { get; set; } = string.Empty;
    }

    /// <summary>
    /// Real-time market data update
    /// </summary>
    public class MarketDataUpdate
    {
        public string Symbol { get; set; } = string.Empty;
        public decimal LastPrice { get; set; }
        public decimal Bid { get; set; }
        public decimal Ask { get; set; }
        public decimal Volume { get; set; }
        public DateTime Timestamp { get; set; } = DateTime.UtcNow;
        public UpdateType Type { get; set; }
        public string Source { get; set; } = string.Empty;
    }

    /// <summary>
    /// Stream connection information
    /// </summary>
    public class StreamConnection
    {
        public string ConnectionId { get; set; } = string.Empty;
        public bool IsConnected { get; set; }
        public IEnumerable<string> SubscribedSymbols { get; set; } = new List<string>();
        public DateTime ConnectedAt { get; set; } = DateTime.UtcNow;
        public string Status { get; set; } = string.Empty;
    }

    /// <summary>
    /// Connection status enumeration
    /// </summary>
    public enum ConnectionStatus
    {
        Disconnected,
        Connecting,
        Connected,
        Reconnecting,
        Error
    }

    /// <summary>
    /// Market data update type
    /// </summary>
    public enum UpdateType
    {
        Tick,
        BidAsk,
        OrderBook,
        Trade
    }
}
