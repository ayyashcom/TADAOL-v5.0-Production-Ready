using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Repository interface for SystemDefault entity
    /// Manages system-wide configuration settings
    /// </summary>
    public interface ISystemDefaultRepository
    {
        /// <summary>
        /// Get system default by key
        /// </summary>
        Task<SystemDefault?> GetByKeyAsync(string settingKey);
        
        /// <summary>
        /// Get system default by key with fallback
        /// </summary>
        Task<string> GetValueAsync(string settingKey, string? defaultValue = null);
        
        /// <summary>
        /// Get system default as boolean
        /// </summary>
        Task<bool> GetBooleanAsync(string settingKey, bool defaultValue = false);
        
        /// <summary>
        /// Get system default as integer
        /// </summary>
        Task<int> GetIntegerAsync(string settingKey, int defaultValue = 0);
        
        /// <summary>
        /// Get system default as decimal
        /// </summary>
        Task<decimal> GetDecimalAsync(string settingKey, decimal defaultValue = 0m);
        
        /// <summary>
        /// Get all system defaults
        /// </summary>
        Task<IEnumerable<SystemDefault>> GetAllAsync();
        
        /// <summary>
        /// Get system defaults by category
        /// </summary>
        Task<IEnumerable<SystemDefault>> GetByCategoryAsync(SettingCategory category);
        
        /// <summary>
        /// Get critical system defaults
        /// </summary>
        Task<IEnumerable<SystemDefault>> GetCriticalSettingsAsync();
        
        /// <summary>
        /// Add or update system default
        /// </summary>
        Task<SystemDefault> AddOrUpdateAsync(SystemDefault systemDefault);
        
        /// <summary>
        /// Update system default value
        /// </summary>
        Task<bool> UpdateValueAsync(string settingKey, string newValue, string? fallbackValue = null);
        
        /// <summary>
        /// Delete system default
        /// </summary>
        Task<bool> DeleteAsync(string settingKey);
        
        /// <summary>
        /// Check if setting exists
        /// </summary>
        Task<bool> ExistsAsync(string settingKey);
        
        /// <summary>
        /// Get settings summary for admin dashboard
        /// </summary>
        Task<IEnumerable<SystemDefaultSummary>> GetSummaryAsync();
        
        /// <summary>
        /// Validate all critical settings have valid values
        /// </summary>
        Task<(bool IsValid, List<string> MissingSettings)> ValidateCriticalSettingsAsync();
        
        /// <summary>
        /// Initialize default system settings
        /// </summary>
        Task InitializeDefaultsAsync();
    }
}
