using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Trading strategy configuration settings for users
    /// Defines how the trading strategy should behave
    /// </summary>
    public class StrategySettings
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
        /// Strategy class name (e.g., "EmaRsiCross")
        /// </summary>
        public string ClassName { get; set; } = "EmaRsiCross";
        
        /// <summary>
        /// Display name for the strategy
        /// </summary>
        public string Name { get; set; } = "متوازن";
        
        /// <summary>
        /// Number of data points required for analysis
        /// </summary>
        public int RequiredDataPoints { get; set; } = 100;
        
        /// <summary>
        /// Timeframe for analysis (e.g., "5m", "1h", "1d")
        /// </summary>
        public string Timeframe { get; set; } = "5m";
        
        /// <summary>
        /// Short EMA period for crossover strategy
        /// </summary>
        public int EmaShortPeriod { get; set; } = 8;
        
        /// <summary>
        /// Long EMA period for crossover strategy
        /// </summary>
        public int EmaLongPeriod { get; set; } = 16;
        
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
        /// Validate strategy settings
        /// </summary>
        public bool IsValid()
        {
            return EmaShortPeriod > 0 && 
                   EmaLongPeriod > EmaShortPeriod && 
                   RequiredDataPoints > 0 &&
                   !string.IsNullOrWhiteSpace(Timeframe) &&
                   !string.IsNullOrWhiteSpace(ClassName);
        }
    }
}
