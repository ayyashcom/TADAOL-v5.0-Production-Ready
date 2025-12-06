namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Pair selection and filtering configuration
    /// Defines which trading pairs to analyze and select
    /// </summary>
    public class PairSelectionSettings
    {
        public Guid Id { get; set; }
        
        /// <summary>
        /// User who owns these settings
        /// </summary>
        public string UserId { get; set; } = string.Empty;
        
        /// <summary>
        /// Account these settings apply to
        /// </summary>
        public Guid AccountId { get; set; }
        
        /// <summary>
        /// Whether pair selection is enabled
        /// </summary>
        public bool Enabled { get; set; } = true;
        
        /// <summary>
        /// Timeframe for pair analysis
        /// </summary>
        public string AnalysisTimeframe { get; set; } = "1h";
        
        /// <summary>
        /// Analysis period in data points
        /// </summary>
        public int AnalysisPeriod { get; set; } = 100;
        
        /// <summary>
        /// Number of pairs to select for trading
        /// </summary>
        public int NumPairsToSelect { get; set; } = 5;
        
        /// <summary>
        /// Minimum ATR percentage for pair selection
        /// </summary>
        public decimal MinAtrPercentage { get; set; } = 0.03m;
        
        /// <summary>
        /// Cache duration in minutes
        /// </summary>
        public int CacheDurationMinutes { get; set; } = 60;
        
        /// <summary>
        /// Forex trading pairs universe
        /// </summary>
        public List<string> ForexUniverse { get; set; } = new List<string> { "EURUSD", "GBPUSD", "USDJPY", "XAUUSD" };
        
        /// <summary>
        /// Crypto trading pairs universe
        /// </summary>
        public List<string> CryptoUniverse { get; set; } = new List<string> { "BTC/USDT", "ETH/USDT", "SOL/USDT", "DOGE/USDT" };
        
        /// <summary>
        /// Whether expert mode is enabled for these settings
        /// </summary>
        public bool IsExpertMode { get; set; } = false;
        
        /// <summary>
        /// When settings were created
        /// </summary>
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When settings were last updated
        /// </summary>
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
        
        // Navigation properties
        public virtual User User { get; set; } = null!;
        public virtual Account Account { get; set; } = null!;
        
        /// <summary>
        /// Update settings timestamp
        /// </summary>
        public void UpdateTimestamp()
        {
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Validate pair selection settings
        /// </summary>
        public bool IsValid()
        {
            return AnalysisPeriod > 0 && 
                   NumPairsToSelect > 0 && 
                   MinAtrPercentage > 0 &&
                   CacheDurationMinutes > 0 &&
                   (ForexUniverse?.Any() == true || CryptoUniverse?.Any() == true);
        }
        
        /// <summary>
        /// Get all pairs from both universes
        /// </summary>
        public List<string> GetAllPairs()
        {
            var allPairs = new List<string>();
            if (ForexUniverse != null) allPairs.AddRange(ForexUniverse);
            if (CryptoUniverse != null) allPairs.AddRange(CryptoUniverse);
            return allPairs.Distinct().ToList();
        }
        
        /// <summary>
        /// Check if pair is in forex universe
        /// </summary>
        public bool IsForexPair(string pair)
        {
            return ForexUniverse?.Contains(pair, StringComparer.OrdinalIgnoreCase) == true;
        }
        
        /// <summary>
        /// Check if pair is in crypto universe
        /// </summary>
        public bool IsCryptoPair(string pair)
        {
            return CryptoUniverse?.Contains(pair, StringComparer.OrdinalIgnoreCase) == true;
        }
    }
}
