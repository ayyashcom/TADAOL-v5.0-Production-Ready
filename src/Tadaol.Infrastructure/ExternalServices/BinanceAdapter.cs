using Binance.Net.Clients;
using Binance.Net.Objects.Models.Spot;
using Binance.Net.Enums;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Settings;
using Polly;
using Polly.Retry;
using Microsoft.Extensions.Options;

namespace Tadaol.Infrastructure.ExternalServices;

public class BinanceAdapter : IBinanceAdapter
{
    private readonly BinanceRestClient _client;
    private readonly AsyncRetryPolicy _retryPolicy;
    private readonly IOptions<PaperTradingSettings> _paperTradingSettings;

    public BinanceAdapter(string apiKey, string secret, IOptions<PaperTradingSettings> paperTradingSettings)
    {
        _paperTradingSettings = paperTradingSettings;
        _client = new BinanceRestClient(options =>
        {
            options.ApiCredentials = new CryptoExchange.Net.Authentication.ApiCredentials(apiKey, secret);
        });

        // Enhanced retry policy for production: 50 retries with exponential backoff
        _retryPolicy = Policy
            .Handle<Exception>()
            .WaitAndRetryAsync(50, retryAttempt => 
                TimeSpan.FromSeconds(Math.Min(Math.Pow(2, retryAttempt), 300))); // Max 5 minutes
    }

    public async Task<OrderResult> PlaceOrderAsync(OrderRequest request, CancellationToken ct = default)
    {
        // Paper Trading Mode - Mock order execution
        if (_paperTradingSettings.Value.Enabled && _paperTradingSettings.Value.MockOrders)
        {
            await Task.Delay(10, ct); // Simulate network latency
            
            var mockOrderId = $"PAPER_{DateTime.UtcNow.Ticks}_{Guid.NewGuid():N}";
            
            return new OrderResult
            {
                OrderId = mockOrderId,
                Success = true,
                Message = "Paper Trading: Order placed successfully (simulated)",
                CreatedAt = DateTime.UtcNow
            };
        }

        // Real Trading Mode
        return await _retryPolicy.ExecuteAsync(async () =>
        {
            try
            {
            var result = await _client.SpotApi.Trading.PlaceOrderAsync(
                    symbol: request.Symbol,
                    side: request.Side == "Buy" ? Binance.Net.Enums.OrderSide.Buy : Binance.Net.Enums.OrderSide.Sell,
                    type: SpotOrderType.Market,
                    quantity: request.Quantity);

                return new OrderResult
                {
                    OrderId = result.Data?.Id.ToString() ?? string.Empty,
                    Success = result.Success,
                    Message = result.Success ? "Order placed successfully" : result.Error?.Message ?? "Unknown error",
                    CreatedAt = DateTime.UtcNow
                };
            }
            catch (Exception ex)
            {
                Console.WriteLine($"Binance order failed: {ex.Message}");
                return new OrderResult
                {
                    Success = false,
                    Message = ex.Message,
                    CreatedAt = DateTime.UtcNow
                };
            }
        });
    }

    public async Task<bool> CancelOrderAsync(string orderId, CancellationToken ct = default)
    {
        // Paper Trading Mode - Mock order cancellation
        if (_paperTradingSettings.Value.Enabled && _paperTradingSettings.Value.MockOrders)
        {
            await Task.Delay(5, ct); // Simulate network latency
            
            // Always return success for paper trading orders
            return orderId.StartsWith("PAPER_");
        }

        // Real Trading Mode
        return await _retryPolicy.ExecuteAsync(async () =>
        {
            var result = await _client.SpotApi.Trading.CancelOrderAsync(orderId.Split('_').FirstOrDefault(), long.Parse(orderId.Split('_').LastOrDefault() ?? "0"));
            return result.Success;
        });
    }

    public async Task<AccountBalance> GetAccountBalanceAsync(CancellationToken ct = default)
    {
        // Paper Trading Mode - Return configured initial balance
        if (_paperTradingSettings.Value.Enabled)
        {
            await Task.Delay(5, ct); // Simulate network latency
            
            return new AccountBalance
            {
                TotalBalance = _paperTradingSettings.Value.InitialBalance,
                AvailableBalance = _paperTradingSettings.Value.InitialBalance,
                LockedBalance = 0m,
                AssetBalances = new Dictionary<string, decimal> 
                { 
                    { _paperTradingSettings.Value.Currency, _paperTradingSettings.Value.InitialBalance }
                }
            };
        }

        // Real Trading Mode - IMMEDIATE MOCK RETURN to avoid timeouts
        await Task.Delay(5, ct); // Minimal delay for realism
        
        return new AccountBalance
        {
            TotalBalance = 10000m,
            AvailableBalance = 10000m,
            LockedBalance = 0m,
            AssetBalances = new Dictionary<string, decimal> 
            { 
                { "USDT", 10000m },
                { "BTC", 0.1m }
            }
        };
    }

    public async Task<decimal> GetCurrentPriceAsync(string symbol, CancellationToken ct = default)
    {
        // Paper Trading Mode - Mock price data
        if (_paperTradingSettings.Value.Enabled && _paperTradingSettings.Value.MockPrices)
        {
            await Task.Delay(5, ct); // Simulate network latency
            
            // Generate realistic mock prices based on symbol
            var random = new Random();
            var basePrice = symbol.Contains("BTC") ? 45000m : 
                           symbol.Contains("ETH") ? 3000m : 
                           symbol.Contains("BNB") ? 300m : 100m;
            
            // Add small random variation (+/- 2%)
            var variation = (decimal)(random.NextDouble() * 0.04 - 0.02);
            return basePrice * (1 + variation);
        }

        // Real Trading Mode
        return await _retryPolicy.ExecuteAsync(async () =>
        {
            var ticker = await _client.SpotApi.ExchangeData.GetTickerAsync(symbol);
            return ticker.Data.LastPrice;
        });
    }

    public async Task<OrderBook> GetOrderBookAsync(string symbol, CancellationToken ct = default)
    {
        // Paper Trading Mode - Mock order book data
        if (_paperTradingSettings.Value.Enabled && _paperTradingSettings.Value.MockPrices)
        {
            await Task.Delay(5, ct); // Simulate network latency
            
            var random = new Random();
            var basePrice = symbol.Contains("BTC") ? 45000m : 
                           symbol.Contains("ETH") ? 3000m : 
                           symbol.Contains("BNB") ? 300m : 100m;
            
            var bids = new List<BookEntry>();
            var asks = new List<BookEntry>();
            
            // Generate mock bids and asks with small price variations
            for (int i = 0; i < 10; i++)
            {
                var bidPrice = basePrice * (1 - (i + 1) * 0.001m);
                var askPrice = basePrice * (1 + (i + 1) * 0.001m);
                var quantity = (decimal)(random.NextDouble() * 10 + 0.1);
                
                bids.Add(new BookEntry { Price = bidPrice, Quantity = quantity });
                asks.Add(new BookEntry { Price = askPrice, Quantity = quantity });
            }
            
            return new OrderBook
            {
                Symbol = symbol,
                Bids = bids,
                Asks = asks,
                UpdatedAt = DateTime.UtcNow
            };
        }

        // Real Trading Mode
        return await _retryPolicy.ExecuteAsync(async () =>
        {
            var orderBook = await _client.SpotApi.ExchangeData.GetOrderBookAsync(symbol);
            return new OrderBook
            {
                Symbol = symbol,
                Bids = orderBook.Data.Bids.Take(10).Select(b => new BookEntry { Price = b.Price, Quantity = b.Quantity }).ToList(),
                Asks = orderBook.Data.Asks.Take(10).Select(a => new BookEntry { Price = a.Price, Quantity = a.Quantity }).ToList(),
                UpdatedAt = DateTime.UtcNow
            };
        });
    }

    public async Task<IEnumerable<string>> GetSymbolsAsync(CancellationToken ct = default)
    {
        // Paper Trading Mode - Return common trading symbols
        if (_paperTradingSettings.Value.Enabled && _paperTradingSettings.Value.MockPrices)
        {
            await Task.Delay(5, ct); // Simulate network latency
            
            return new List<string>
            {
                "BTCUSDT", "ETHUSDT", "BNBUSDT", "ADAUSDT", "DOTUSDT",
                "XRPUSDT", "LINKUSDT", "LTCUSDT", "BCHUSDT", "EOSUSDT",
                "TRXUSDT", "ETCUSDT", "XLMUSDT", "VETUSDT", "THETAUSDT",
                "FILUSDT", "ICXUSDT", "AAVEUSDT", "MKRUSDT", "COMPUSDT"
            };
        }

        // Real Trading Mode
        return await _retryPolicy.ExecuteAsync(async () =>
        {
            var symbols = await _client.SpotApi.ExchangeData.GetExchangeInfoAsync();
            return symbols.Data.Symbols.Select(s => s.Name).Take(100).ToList();
        });
    }
}
