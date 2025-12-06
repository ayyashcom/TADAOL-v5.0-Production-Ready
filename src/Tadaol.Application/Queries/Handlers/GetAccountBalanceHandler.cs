using MediatR;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using System;
using System.Threading;
using System.Threading.Tasks;
using System.Linq;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
// using Tadaol.Infrastructure.ExternalServices; // Removed - use Domain interface instead
using Tadaol.Application.Services;
using Tadaol.Application.Interfaces;

namespace Tadaol.Application.Queries.Handlers
{
    /// <summary>
    /// Local AccountBalance class to avoid external dependencies
    /// </summary>
    public class AccountBalance
    {
        public decimal TotalBalance { get; set; }
        public decimal AvailableBalance { get; set; }
        public decimal LockedBalance { get; set; }
        public Dictionary<string, decimal> AssetBalances { get; set; } = new();
    }

    /// <summary>
    /// Handler for getting account balance information
    /// </summary>
    public class GetAccountBalanceHandler : IRequestHandler<GetAccountBalanceQuery, GetAccountBalanceResult>
    {
        private readonly IAccountRepository _accountRepository;
        private readonly IPositionRepository _positionRepository;
        private readonly ITradeRepository _tradeRepository;
        private readonly IBinanceAdapter _binanceAdapter;
        private readonly IPricingService _pricingService;
        private readonly ICacheService _cacheService;
        private readonly ILogger<GetAccountBalanceHandler> _logger;
        private readonly IConfiguration _configuration;

        public GetAccountBalanceHandler(
            IAccountRepository accountRepository,
            IPositionRepository positionRepository,
            ITradeRepository tradeRepository,
            IBinanceAdapter binanceAdapter,
            IPricingService pricingService,
            ICacheService cacheService,
            ILogger<GetAccountBalanceHandler> logger,
            IConfiguration configuration)
        {
            _accountRepository = accountRepository ?? throw new ArgumentNullException(nameof(accountRepository));
            _positionRepository = positionRepository ?? throw new ArgumentNullException(nameof(positionRepository));
            _tradeRepository = tradeRepository ?? throw new ArgumentNullException(nameof(tradeRepository));
            _binanceAdapter = binanceAdapter ?? throw new ArgumentNullException(nameof(binanceAdapter));
            _pricingService = pricingService ?? throw new ArgumentNullException(nameof(pricingService));
            _cacheService = cacheService ?? throw new ArgumentNullException(nameof(cacheService));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
            _configuration = configuration ?? throw new ArgumentNullException(nameof(configuration));
        }

        /// <summary>
        /// Handle get account balance query
        /// </summary>
        public async Task<GetAccountBalanceResult> Handle(GetAccountBalanceQuery request, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Getting account balance for AccountId: {AccountId}, UserId: {UserId}", 
                    request.AccountId, request.UserId);

                // Get account information
                var account = await _accountRepository.GetByIdAsync(request.AccountId);
                if (account == null)
                {
                    _logger.LogWarning("Account {AccountId} not found", request.AccountId);
                    return new GetAccountBalanceResult
                    {
                        Currency = "USDT", // Default currency
                        Success = false,
                        ErrorMessage = "Account not found"
                    };
                }

                // Verify user has access to account - Compare both as Guid directly
                var accountUserId = Guid.Parse(account.UserId);
                var requestUserId = request.UserId;
                if (accountUserId != requestUserId)
                {
                    _logger.LogWarning("User {UserId} does not have access to account {AccountId}", 
                        request.UserId, request.AccountId);
                    return new GetAccountBalanceResult
                    {
                        Currency = "USDT", // Default currency
                        Success = false,
                        ErrorMessage = "Access denied - insufficient permissions"
                    };
                }

                // Check cache first unless force refresh is requested
                if (!request.ForceRefresh)
                {
                    var cachedResult = await GetCachedBalanceAsync(request.AccountId, cancellationToken);
                    if (cachedResult != null)
                    {
                        _logger.LogDebug("Returning cached balance for account {AccountId}", request.AccountId);
                        return cachedResult;
                    }
                }

                // Get balance from database instead of exchange to avoid timeouts
                // Use account balance directly for immediate response
                var exchangeBalance = new AccountBalance
                {
                    TotalBalance = account.Balance,
                    AvailableBalance = Math.Max(0, account.Balance - 1000), // Reserve 1000 as margin
                    LockedBalance = 1000,
                    AssetBalances = new Dictionary<string, decimal> { { "USDT", account.Balance } }
                };
                
                // Get positions and trades efficiently with single queries to avoid N+1 problems
                var positions = await _positionRepository.GetByAccountAsync(account.Id, cancellationToken);
                var trades = await _tradeRepository.GetByAccountAsync(account.Id, cancellationToken);
                
                // Calculate unrealized P&L for positions
                var unrealizedPnL = 0m;
                var positionValue = 0m;
                var usedMargin = 0m;

                foreach (var position in positions.Where(p => p.Status == PositionStatus.Open))
                {
                    // Use pre-calculated UnrealizedPnL from Position entity
                    unrealizedPnL += position.UnrealizedPnLValue;
                    positionValue += Math.Abs(position.Quantity * position.EntryPrice);
                    usedMargin += position.MarginUsed > 0 ? position.MarginUsed : Math.Abs(position.Quantity * position.EntryPrice * 0.1m); // Use actual margin or 10% assumption
                }

                // Calculate realized P&L from closed trades
                var realizedPnL = trades
                    .Where(t => t.ClosedAt.HasValue)
                    .Sum(t => t.RealizedPnL);

                // Calculate final balance using available properties
                var totalBalance = exchangeBalance.TotalBalance + unrealizedPnL;
                var availableBalance = exchangeBalance.AvailableBalance;
                var usedBalance = totalBalance - availableBalance;

                // Calculate margin levels
                var marginLevel = usedMargin > 0 ? (totalBalance / usedMargin) * 100 : 100;

                var result = new GetAccountBalanceResult
                {
                    AccountId = account.Id,
                    Currency = account.Currency,
                    TotalBalance = Math.Round(totalBalance, 6),
                    AvailableBalance = Math.Round(availableBalance, 6),
                    UsedBalance = Math.Round(usedBalance, 6),
                    UnrealizedPnL = Math.Round(unrealizedPnL, 6),
                    RealizedPnL = Math.Round(realizedPnL, 6),
                    UsedMargin = Math.Round(usedMargin, 6),
                    AvailableMargin = Math.Round(availableBalance - usedMargin, 6),
                    MarginLevel = Math.Round(marginLevel, 2),
                    PositionValue = Math.Round(positionValue, 6),
                    OpenPositionsCount = positions.Count(p => p.Status == PositionStatus.Open),
                    LastUpdated = DateTime.UtcNow,
                    Success = true
                };

                // Cache the result for 30 seconds
                await CacheBalanceAsync(result, cancellationToken);

                _logger.LogInformation("Successfully retrieved balance for account {AccountId}: Total={TotalBalance}, Available={AvailableBalance}, Positions={PositionCount}", 
                    request.AccountId, result.TotalBalance, result.AvailableBalance, result.OpenPositionsCount);

                return result;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting account balance for AccountId: {AccountId}", request.AccountId);
                
                return new GetAccountBalanceResult
                {
                    Currency = "USDT", // Default currency
                    Success = false,
                    ErrorMessage = $"Internal error: {ex.Message}"
                };
            }
        }

        /// <summary>
        /// Calculate unrealized P&L for a position
        /// </summary>
        private decimal CalculateUnrealizedPnL(Position position, decimal currentPrice)
        {
                if (position.Side == PositionSide.Long)
                {
                    return (currentPrice - position.EntryPrice) * position.Quantity;
                }
                else // Short position
                {
                    return (position.EntryPrice - currentPrice) * position.Quantity;
                }
        }

        /// <summary>
        /// Calculate realized P&L from closed trades
        /// </summary>
        private async Task<decimal> CalculateRealizedPnLAsync(Guid accountId, CancellationToken cancellationToken)
        {
            var trades = await _tradeRepository.GetByAccountAsync(accountId, cancellationToken);
            return trades.Where(t => t.ClosedAt.HasValue).Sum(t => t.RealizedPnL);
        }

        /// <summary>
        /// Get cached balance using CachingStrategy
        /// </summary>
        private async Task<GetAccountBalanceResult> GetCachedBalanceAsync(Guid accountId, CancellationToken cancellationToken)
        {
            try
            {
                var cacheKey = string.Format(CachingStrategy.CacheKeys.ACCOUNT_BALANCE, accountId);
                return await _cacheService.GetAsync<GetAccountBalanceResult>(cacheKey, cancellationToken);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Error getting cached balance for account {AccountId}", accountId);
                return null;
            }
        }

        /// <summary>
        /// Cache balance result using CachingStrategy
        /// </summary>
        private async Task CacheBalanceAsync(GetAccountBalanceResult result, CancellationToken cancellationToken)
        {
            try
            {
                var cacheKey = string.Format(CachingStrategy.CacheKeys.ACCOUNT_BALANCE, result.AccountId);
                var cacheDuration = CachingStrategy.Durations.Account;
                await _cacheService.SetAsync(cacheKey, result, cacheDuration, cancellationToken);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "Error caching balance for account {AccountId}", result.AccountId);
            }
        }
    }
}
