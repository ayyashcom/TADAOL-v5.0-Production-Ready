namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Technical indicator configuration settings
    /// Defines how technical indicators should calculate
    /// </summary>
    public class IndicatorSettings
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
        /// ATR calculation period
        /// </summary>
        public int AtrPeriod { get; set; } = 14;
        
        /// <summary>
        /// RSI calculation period
        /// </summary>
        public int RsiPeriod { get; set; } = 14;
        
        /// <summary>
        /// RSI overbought level
        /// </summary>
        public int RsiOverbought { get; set; } = 70;
        
        /// <summary>
        /// RSI oversold level
        /// </summary>
        public int RsiOversold { get; set; } = 30;
        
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
        /// Validate indicator settings
        /// </summary>
        public bool IsValid()
        {
            return AtrPeriod > 0 && 
                   RsiPeriod > 0 && 
                   RsiOversold < RsiOverbought &&
                   RsiOverbought <= 100 &&
                   RsiOversold >= 0;
        }
        
        /// <summary>
        /// Get RSI range as tuple
        /// </summary>
        public (int Oversold, int Overbought) GetRsiRange()
        {
            return (RsiOversold, RsiOverbought);
        }
    }
}
