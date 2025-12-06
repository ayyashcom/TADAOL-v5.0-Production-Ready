namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// News detector configuration settings
    /// Defines how news events should affect trading
    /// </summary>
    public class NewsDetectorSettings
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
        /// Whether news detection is enabled
        /// </summary>
        public bool Enabled { get; set; } = false;
        
        /// <summary>
        /// Minutes to halt trading before high-impact news
        /// </summary>
        public int HaltBeforeMinutes { get; set; } = 30;
        
        /// <summary>
        /// Minutes to halt trading after high-impact news
        /// </summary>
        public int HaltAfterMinutes { get; set; } = 30;
        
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
        /// Validate news detector settings
        /// </summary>
        public bool IsValid()
        {
            return HaltBeforeMinutes >= 0 && 
                   HaltAfterMinutes >= 0;
        }
        
        /// <summary>
        /// Get total halt duration
        /// </summary>
        public TimeSpan GetTotalHaltDuration()
        {
            return TimeSpan.FromMinutes(HaltBeforeMinutes + HaltAfterMinutes);
        }
        
        /// <summary>
        /// Check if trading should be halted at given time relative to news
        /// </summary>
        public bool ShouldHaltTrading(DateTime newsTime, DateTime currentTime)
        {
            if (!Enabled) return false;
            
            var beforePeriod = TimeSpan.FromMinutes(HaltBeforeMinutes);
            var afterPeriod = TimeSpan.FromMinutes(HaltAfterMinutes);
            
            var windowStart = newsTime.Subtract(beforePeriod);
            var windowEnd = newsTime.Add(afterPeriod);
            
            return currentTime >= windowStart && currentTime <= windowEnd;
        }
    }
}
