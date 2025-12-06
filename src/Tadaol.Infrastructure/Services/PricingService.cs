using System;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging;
using Tadaol.Application.Interfaces;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.ExternalServices;

namespace Tadaol.Infrastructure.Services
{
    /// <summary>
    /// Pricing service implementation for real-time price calculations
    /// Performance: <50ms price calculations with caching
    /// </summary>
    public class PricingService : IPricingService
    {
        private readonly IBinanceAdapter _binanceAdapter;
        private readonly IMemoryCache _cache;
        private readonly ILogger<PricingService> _logger;
        private readonly IAccountRepository _accountRepository;
        private readonly IPositionRepository _positionRepository;

        // Cache configuration
        private static readonly TimeSpan PriceCacheDuration = TimeSpan.FromSeconds(30);
        private const string PriceCacheKeyPrefix = "price_";

        public PricingService(
            IBinanceAdapter binanceAdapter,
            IMemoryCache cache,
            ILogger<PricingService> logger,
            IAccountRepository accountRepository,
            IPositionRepository positionRepository)
        {
            _binanceAdapter = binanceAdapter ?? throw new ArgumentNullException(nameof(binanceAdapter));
            _cache = cache ?? throw new ArgumentNullException(nameof(cache));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
            _accountRepository = accountRepository ?? throw new ArgumentNullException(nameof(accountRepository));
            _positionRepository = positionRepository ?? throw new ArgumentNullException(nameof(positionRepository));
        }

        /// <summary>
        /// Get current market price for a symbol with caching
        /// </summary>
        public async Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default)
        {
            if (string.IsNullOrWhiteSpace(symbol))
                throw new ArgumentException("Symbol cannot be null or empty", nameof(symbol));

            var cacheKey = $"{PriceCacheKeyPrefix}{symbol.ToUpper()}";
            
            // Try to get from cache first
            if (_cache.TryGetValue(cacheKey, out decimal cachedPrice))
            {
                _logger.LogDebug("Price for {Symbol} retrieved from cache: {Price}", symbol, cachedPrice);
                return cachedPrice;
            }

            // Fetch from Binance API
            try
            {
                var currentPrice = await _binanceAdapter.GetCurrentPriceAsync(symbol, ct);

                // Cache the price
                _cache.Set(cacheKey, currentPrice, PriceCacheDuration);
                
                _logger.LogDebug("Price for {Symbol} fetched and cached: {Price}", symbol, currentPrice);
                return currentPrice;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to get current price for symbol {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Calculate position value based on current market price
        /// </summary>
        public async Task<decimal> CalculatePositionValueAsync(string symbol, decimal quantity, CancellationToken ct = default)
        {
            if (quantity <= 0)
                throw new ArgumentException("Quantity must be positive", nameof(quantity));

            var currentPrice = await GetCurrentPriceAsync(symbol, ct);
            var positionValue = quantity * currentPrice;

            _logger.LogDebug("Calculated position value for {Symbol}: Quantity={Quantity}, Price={Price}, Value={Value}", 
                symbol, quantity, currentPrice, positionValue);

            return positionValue;
        }

        /// <summary>
        /// Get bid/ask spread for a symbol
        /// </summary>
        public async Task<(decimal Bid, decimal Ask)> GetBidAskAsync(string symbol, CancellationToken ct = default)
        {
            if (string.IsNullOrWhiteSpace(symbol))
                throw new ArgumentException("Symbol cannot be null or empty", nameof(symbol));

            try
            {
                var orderBook = await _binanceAdapter.GetOrderBookAsync(symbol, ct);
                
                if (orderBook.Bids.Count == 0 || orderBook.Asks.Count == 0)
                {
                    throw new InvalidOperationException($"Order book is empty for symbol {symbol}");
                }

                var bid = orderBook.Bids[0].Price; // Highest bid
                var ask = orderBook.Asks[0].Price;  // Lowest ask

                _logger.LogDebug("Bid/Ask for {Symbol}: Bid={Bid}, Ask={Ask}, Spread={Spread}", 
                    symbol, bid, ask, ask - bid);

                return (bid, ask);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to get bid/ask for symbol {Symbol}", symbol);
                throw;
            }
        }

        /// <summary>
        /// Calculate total portfolio value for an account
        /// </summary>
        public async Task<decimal> CalculatePortfolioValueAsync(Guid accountId, CancellationToken ct = default)
        {
            if (accountId == Guid.Empty)
                throw new ArgumentException("Account ID cannot be empty", nameof(accountId));

            try
            {
                // Get account
                var account = await _accountRepository.GetByIdAsync(accountId, ct);
                if (account == null)
                {
                    throw new InvalidOperationException($"Account {accountId} not found");
                }

                // Get all positions for the account
                var positions = await _positionRepository.GetByAccountAsync(accountId, ct);
                
                decimal totalValue = 0;

                foreach (var position in positions)
                {
                    if (position.Status == Domain.Enums.PositionStatus.Open)
                    {
                        var positionValue = await CalculatePositionValueAsync(position.Symbol, position.Quantity, ct);
                        totalValue += positionValue;
                    }
                }

                // Add cash balance
                totalValue += account.Balance;

                _logger.LogInformation("Calculated portfolio value for account {AccountId}: Total={Total}, Positions={PositionCount}, Cash={Cash}", 
                    accountId, totalValue, positions.Count(p => p.Status == Domain.Enums.PositionStatus.Open), account.Balance);

                return totalValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to calculate portfolio value for account {AccountId}", accountId);
                throw;
            }
        }
    }
}
