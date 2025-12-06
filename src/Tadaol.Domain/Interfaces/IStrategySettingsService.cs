using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Interface for managing strategy settings
    /// </summary>
    public interface IStrategySettingsService
    {
        /// <summary>
        /// Get strategy settings by user ID and account ID
        /// </summary>
        Task<StrategySettings?> GetByUserAndAccountAsync(string userId, Guid accountId);
        
        /// <summary>
        /// Create or update strategy settings
        /// </summary>
        Task<StrategySettings> SaveAsync(StrategySettings settings);
        
        /// <summary>
        /// Delete strategy settings
        /// </summary>
        Task<bool> DeleteAsync(Guid id);
        
        /// <summary>
        /// Validate strategy settings
        /// </summary>
        bool Validate(StrategySettings settings);
    }
}
