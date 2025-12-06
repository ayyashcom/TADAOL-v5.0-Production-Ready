using System.ComponentModel.DataAnnotations.Schema;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Market data entity for multi-tenant trading platform
    /// Stores OHLCV data with additional metadata
    /// </summary>
    public class MarketData
    {
        public Guid Id { get; private set; } = Guid.NewGuid();
        
        /// <summary>
        /// Trading symbol (e.g., BTCUSDT, EURUSD)
        /// </summary>
        public string Symbol { get; private set; } = string.Empty;
        
        /// <summary>
        /// Timeframe for the data (1m, 5m, 1h, 1d, etc.)
        /// </summary>
        public string Timeframe { get; private set; } = "1m";
        
        /// <summary>
        /// Source of the data (Binance, MT5, etc.)
        /// </summary>
        public string Source { get; private set; } = "System";
        
        /// <summary>
        /// Timestamp of the data point
        /// </summary>
        public DateTime Timestamp { get; private set; } = DateTime.UtcNow;
        
        // OHLCV data
        public decimal Open { get; private set; }
        public decimal High { get; private set; }
        public decimal Low { get; private set; }
        public decimal Close { get; private set; }
        public decimal Volume { get; private set; }
        
        // Additional market data
        public decimal Bid { get; private set; }
        public decimal Ask { get; private set; }
        public decimal Spread => Ask - Bid;
        
        // Calculated properties
        [NotMapped]
        public decimal Change => Close - Open;
        
        [NotMapped]
        public decimal ChangePercent => Open != 0 ? (Change / Open) * 100 : 0;
        
        [NotMapped]
        public decimal Price => Close; // Alias for Close for compatibility
        
        [NotMapped]
        public decimal ClosePrice => Close; // Alias for ClosePrice for compatibility
        
        [NotMapped]
        public float VolumeFloat => (float)Volume;
        
        // Parameterless constructor for EF Core
        protected MarketData() { }
        
        // Constructor for initial data
        public MarketData(string symbol, decimal price, decimal volume, string timeframe = "1m", string source = "System")
        {
            if (string.IsNullOrWhiteSpace(symbol))
                throw new ArgumentException("Symbol cannot be empty", nameof(symbol));
                
            Symbol = symbol.ToUpperInvariant();
            Timeframe = timeframe;
            Source = source;
            Open = price;
            High = price;
            Low = price;
            Close = price;
            Volume = volume;
            Bid = price;
            Ask = price;
            Timestamp = DateTime.UtcNow;
        }
        
        // Constructor for OHLCV data
        public MarketData(string symbol, string timeframe, DateTime timestamp, 
            decimal open, decimal high, decimal low, decimal close, decimal volume, 
            string source = "System")
        {
            if (string.IsNullOrWhiteSpace(symbol))
                throw new ArgumentException("Symbol cannot be empty", nameof(symbol));
                
            if (high < low)
                throw new ArgumentException("High cannot be less than Low");
                
            if (close < low || close > high)
                throw new ArgumentException("Close must be between High and Low");
                
            if (open < low || open > high)
                throw new ArgumentException("Open must be between High and Low");
                
            Symbol = symbol.ToUpperInvariant();
            Timeframe = timeframe;
            Timestamp = timestamp;
            Open = open;
            High = high;
            Low = low;
            Close = close;
            Volume = volume;
            Source = source;
            
            // Set bid/ask based on close price
            Bid = close * 0.999m; // Small spread for initial data
            Ask = close * 1.001m;
        }
        
        /// <summary>
        /// Update price data with new tick
        /// </summary>
        public void UpdatePrice(decimal newPrice, decimal newVolume, decimal bid, decimal ask)
        {
            if (newPrice <= 0)
                throw new ArgumentException("Price must be positive", nameof(newPrice));
                
            if (ask < bid)
                throw new ArgumentException("Ask must be greater than or equal to Bid");
            
            Close = newPrice;
            Volume += newVolume;
            Bid = bid;
            Ask = ask;
            
            // Update OHLC
            if (newPrice > High) High = newPrice;
            if (newPrice < Low) Low = newPrice;
        }
        
        /// <summary>
        /// Update bid/ask spread
        /// </summary>
        public void UpdateSpread(decimal bid, decimal ask)
        {
            if (ask < bid)
                throw new ArgumentException("Ask must be greater than or equal to Bid");
                
            Bid = bid;
            Ask = ask;
        }
        
        /// <summary>
        /// Check if this is a bullish candle
        /// </summary>
        public bool IsBullish() => Close > Open;
        
        /// <summary>
        /// Check if this is a bearish candle
        /// </summary>
        public bool IsBearish() => Close < Open;
        
        /// <summary>
        /// Get the candle body size
        /// </summary>
        public decimal GetBodySize() => Math.Abs(Close - Open);
        
        /// <summary>
        /// Get the upper shadow size
        /// </summary>
        public decimal GetUpperShadow() => High - Math.Max(Open, Close);
        
        /// <summary>
        /// Get the lower shadow size
        /// </summary>
        public decimal GetLowerShadow() => Math.Min(Open, Close) - Low;
        
        /// <summary>
        /// Get the total range
        /// </summary>
        public decimal GetRange() => High - Low;
        
        /// <summary>
        /// Check if the data is recent (within specified minutes)
        /// </summary>
        public bool IsRecent(int minutes = 5)
        {
            return DateTime.UtcNow.Subtract(Timestamp).TotalMinutes <= minutes;
        }
        
        /// <summary>
        /// Create a copy of this market data with updated timestamp
        /// </summary>
        public MarketData WithTimestamp(DateTime newTimestamp)
        {
            return new MarketData(Symbol, Timeframe, newTimestamp, Open, High, Low, Close, Volume, Source)
            {
                Bid = Bid,
                Ask = Ask
            };
        }
        
        /// <summary>
        /// Get summary for display
        /// </summary>
        public MarketDataSummary GetSummary()
        {
            return new MarketDataSummary
            {
                Symbol = Symbol,
                Timeframe = Timeframe,
                Timestamp = Timestamp,
                Price = Close,
                Change = Change,
                ChangePercent = ChangePercent,
                Volume = Volume,
                IsBullish = IsBullish(),
                Spread = Spread
            };
        }
    }
    
    /// <summary>
    /// Summary of market data for display
    /// </summary>
    public class MarketDataSummary
    {
        public string Symbol { get; set; } = string.Empty;
        public string Timeframe { get; set; } = string.Empty;
        public DateTime Timestamp { get; set; }
        public decimal Price { get; set; }
        public decimal Change { get; set; }
        public decimal ChangePercent { get; set; }
        public decimal Volume { get; set; }
        public bool IsBullish { get; set; }
        public decimal Spread { get; set; }
    }
    
    /// <summary>
    /// Common timeframes for market data
    /// </summary>
    public static class Timeframes
    {
        public const string OneMinute = "1m";
        public const string FiveMinutes = "5m";
        public const string FifteenMinutes = "15m";
        public const string ThirtyMinutes = "30m";
        public const string OneHour = "1h";
        public const string FourHours = "4h";
        public const string OneDay = "1d";
        public const string OneWeek = "1w";
        public const string OneMonth = "1M";
    }
    
    /// <summary>
    /// Common data sources
    /// </summary>
    public static class DataSources
    {
        public const string Binance = "Binance";
        public const string MT5 = "MT5";
        public const string System = "System";
        public const string Manual = "Manual";
    }
}
