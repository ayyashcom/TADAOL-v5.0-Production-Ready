using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Settings;

namespace Tadaol.Infrastructure.Services
{
    /// <summary>
    /// Market data service with dual provider strategy
    /// Purpose: Route data requests to appropriate provider based on account type
    /// Strategy: Demo accounts use FCS API, Live accounts use Binance
    /// </summary>
    public class MarketDataService : IForexCryptoDataStreamer
    {
        private readonly IForexCryptoDataStreamer _fcsStreamer;
        private readonly IForexCryptoDataStreamer _binanceStreamer;
        private readonly IBinanceAdapter _binanceAdapter;
        private readonly PaperTradingSettings _paperTradingSettings;
        private readonly ILogger<MarketDataService> _logger;

        public MarketDataService(
            IForexCryptoDataStreamer fcsStreamer,
            IForexCryptoDataStreamer binanceStreamer,
            IBinanceAdapter binanceAdapter,
            IOptions<PaperTradingSettings> paperTradingSettings,
            ILogger<MarketDataService> logger)
        {
            _fcsStreamer = fcsStreamer ?? throw new ArgumentNullException(nameof(fcsStreamer));
            _binanceStreamer = binanceStreamer ?? throw new ArgumentNullException(nameof(binanceStreamer));
            _binanceAdapter = binanceAdapter ?? throw new ArgumentNullException(nameof(binanceAdapter));
            _paperTradingSettings = paperTradingSettings?.Value ?? throw new ArgumentNullException(nameof(paperTradingSettings));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));

            _logger.LogInformation("MarketDataService initialized with dual provider strategy");
        }

        /// <summary>
        /// Get bid/ask depth using appropriate provider based on account type
        /// </summary>
        public async Task<BidAskDepth> GetBidAskDepthAsync(string symbol, int depth = 10, CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                _logger.LogDebug("Getting bid/ask depth for symbol: {Symbol} from provider: {Provider}", symbol, provider);

                var result = await provider.GetBidAskDepthAsync(symbol, depth, ct);
                
                _logger.LogDebug("Retrieved bid/ask depth for symbol: {Symbol}, best bid: {BestBid}, best ask: {BestAsk}, source: {Source}", 
                    symbol, result.BestBid, result.BestAsk, result.Source);

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting bid/ask depth for symbol: {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Get current spread using appropriate provider based on account type
        /// </summary>
        public async Task<SpreadInfo> GetCurrentSpreadAsync(string symbol, CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                _logger.LogDebug("Getting current spread for symbol: {Symbol} from provider: {Provider}", symbol, provider.GetType().Name);

                var result = await provider.GetCurrentSpreadAsync(symbol, ct);
                
                _logger.LogDebug("Retrieved spread for symbol: {Symbol}, spread: {Spread}, spread%: {SpreadPct}, source: {Source}", 
                    symbol, result.Spread, result.SpreadPercentage, result.Source);

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting current spread for symbol: {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Start streaming using appropriate provider based on account type
        /// </summary>
        public async Task<StreamConnection> StartStreamingAsync(IEnumerable<string> symbols, 
            Action<MarketDataUpdate> dataCallback, CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                var providerName = provider.GetType().Name;
                _logger.LogInformation("Starting stream for symbols: {Symbols} from provider: {Provider}", 
                    string.Join(", ", symbols), providerName);

                var result = await provider.StartStreamingAsync(symbols, dataCallback, ct);
                
                _logger.LogInformation("Stream started successfully with connection ID: {ConnectionId}, provider: {Provider}", 
                    result.ConnectionId, providerName);

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error starting stream for symbols: {Symbols}", string.Join(", ", symbols));
                throw;
            }
        }

        /// <summary>
        /// Stop streaming using appropriate provider based on account type
        /// </summary>
        public async Task StopStreamingAsync(IEnumerable<string> symbols, CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                var providerName = provider.GetType().Name;
                _logger.LogInformation("Stopping stream for symbols: {Symbols} from provider: {Provider}", 
                    string.Join(", ", symbols), providerName);

                await provider.StopStreamingAsync(symbols, ct);
                
                _logger.LogInformation("Stream stopped successfully for symbols: {Symbols}, provider: {Provider}", 
                    string.Join(", ", symbols), providerName);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error stopping stream for symbols: {Symbols}", string.Join(", ", symbols));
                throw;
            }
        }

        /// <summary>
        /// Get supported symbols from primary provider
        /// </summary>
        public async Task<IEnumerable<string>> GetSupportedSymbolsAsync(CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                _logger.LogDebug("Getting supported symbols from provider: {Provider}", provider.GetType().Name);

                var result = await provider.GetSupportedSymbolsAsync(ct);
                
                _logger.LogDebug("Retrieved {Count} supported symbols from provider: {Provider}", 
                    result?.Count() ?? 0, provider.GetType().Name);

                return result ?? new List<string>();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting supported symbols");
                throw;
            }
        }

        /// <summary>
        /// Get connection status from primary provider
        /// </summary>
        public ConnectionStatus GetConnectionStatus()
        {
            try
            {
                var provider = GetDataProvider();
                var status = provider.GetConnectionStatus();
                
                _logger.LogDebug("Connection status from provider {Provider}: {Status}", 
                    provider.GetType().Name, status);

                return status;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting connection status");
                return ConnectionStatus.Error;
            }
        }

        /// <summary>
        /// Connect to primary provider
        /// </summary>
        public async Task<bool> ConnectAsync(CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                var providerName = provider.GetType().Name;
                _logger.LogInformation("Connecting to provider: {Provider}", providerName);

                var result = await provider.ConnectAsync(ct);
                
                _logger.LogInformation("Connection to provider {Provider} {Status}", 
                    providerName, result ? "successful" : "failed");

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error connecting to provider");
                return false;
            }
        }

        /// <summary>
        /// Disconnect from primary provider
        /// </summary>
        public async Task DisconnectAsync(CancellationToken ct = default)
        {
            try
            {
                var provider = GetDataProvider();
                var providerName = provider.GetType().Name;
                _logger.LogInformation("Disconnecting from provider: {Provider}", providerName);

                await provider.DisconnectAsync(ct);
                
                _logger.LogInformation("Successfully disconnected from provider: {Provider}", providerName);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error disconnecting from provider");
            }
        }

        /// <summary>
        /// Get current price using appropriate provider (for compatibility)
        /// </summary>
        public async Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default)
        {
            try
            {
                if (IsPaperTradingMode())
                {
                    _logger.LogDebug("Getting current price from FCS provider for symbol: {Symbol}", symbol);
                    var bidAskDepth = await _fcsStreamer.GetBidAskDepthAsync(symbol, 1, ct);
                    return (bidAskDepth.BestBid + bidAskDepth.BestAsk) / 2;
                }
                else
                {
                    _logger.LogDebug("Getting current price from Binance for symbol: {Symbol}", symbol);
                    return await _binanceAdapter.GetCurrentPriceAsync(symbol, ct);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting current price for symbol: {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Get order book using appropriate provider (for compatibility)
        /// </summary>
        public async Task<OrderBook> GetOrderBookAsync(string symbol, CancellationToken ct = default)
        {
            try
            {
                if (IsPaperTradingMode())
                {
                    _logger.LogDebug("Getting order book from FCS provider for symbol: {Symbol}", symbol);
                    var bidAskDepth = await _fcsStreamer.GetBidAskDepthAsync(symbol, 10, ct);
                    
                    return new OrderBook
                    {
                        Symbol = symbol,
                        Bids = bidAskDepth.Bids.Select(b => new BookEntry
                        {
                            Price = b.Price,
                            Quantity = b.Quantity
                        }).ToList(),
                        Asks = bidAskDepth.Asks.Select(a => new BookEntry
                        {
                            Price = a.Price,
                            Quantity = a.Quantity
                        }).ToList(),
                        UpdatedAt = bidAskDepth.Timestamp
                    };
                }
                else
                {
                    _logger.LogDebug("Getting order book from Binance for symbol: {Symbol}", symbol);
                    return await _binanceAdapter.GetOrderBookAsync(symbol, ct);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting order book for symbol: {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Get trading symbols using appropriate provider (for compatibility)
        /// </summary>
        public async Task<IEnumerable<string>> GetSymbolsAsync(CancellationToken ct = default)
        {
            try
            {
                if (IsPaperTradingMode())
                {
                    _logger.LogDebug("Getting symbols from FCS provider");
                    return await _fcsStreamer.GetSupportedSymbolsAsync(ct);
                }
                else
                {
                    _logger.LogDebug("Getting symbols from Binance");
                    return await _binanceAdapter.GetSymbolsAsync(ct);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting trading symbols");
                throw;
            }
        }

        /// <summary>
        /// Determine which data provider to use based on current trading mode
        /// </summary>
        private IForexCryptoDataStreamer GetDataProvider()
        {
            if (IsPaperTradingMode())
            {
                _logger.LogDebug("Using FCS API provider for paper trading mode");
                return _fcsStreamer;
            }
            else
            {
                _logger.LogDebug("Using Binance provider for live trading mode");
                return _binanceStreamer;
            }
        }

        /// <summary>
        /// Check if system is in paper trading mode
        /// </summary>
        private bool IsPaperTradingMode()
        {
            var isPaperMode = _paperTradingSettings.Enabled;
            _logger.LogDebug("Paper trading mode: {IsPaperMode}", isPaperMode);
            return isPaperMode;
        }
    }
}
