namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Data provider configuration settings
    /// Defines how market data should be retrieved and cached
    /// </summary>
    public class DataProviderSettings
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
        /// Cache duration in seconds for market data
        /// </summary>
        public int CacheDurationSeconds { get; set; } = 30;
        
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
        /// Validate data provider settings
        /// </summary>
        public bool IsValid()
        {
            return CacheDurationSeconds > 0;
        }
        
        /// <summary>
        /// Get cache duration as TimeSpan
        /// </summary>
        public TimeSpan GetCacheDuration()
        {
            return TimeSpan.FromSeconds(CacheDurationSeconds);
        }
    }
}
