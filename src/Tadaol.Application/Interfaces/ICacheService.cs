using System;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Application.Interfaces
{
    /// <summary>
    /// Cache service interface for performance optimization
    /// Performance: <10ms cache operations
    /// </summary>
    public interface ICacheService
    {
        /// <summary>
        /// Get value from cache
        /// </summary>
        Task<T?> GetAsync<T>(string key, CancellationToken ct = default);

        /// <summary>
        /// Set value in cache with expiration
        /// </summary>
        Task SetAsync<T>(string key, T value, TimeSpan? expiration = null, CancellationToken ct = default);

        /// <summary>
        /// Remove value from cache
        /// </summary>
        Task RemoveAsync(string key, CancellationToken ct = default);

        /// <summary>
        /// Check if key exists in cache
        /// </summary>
        Task<bool> ExistsAsync(string key, CancellationToken ct = default);

        /// <summary>
        /// Get or set value (factory pattern)
        /// </summary>
        Task<T> GetOrSetAsync<T>(string key, Func<Task<T>> factory, TimeSpan? expiration = null, CancellationToken ct = default);

        /// <summary>
        /// Clear all cache entries
        /// </summary>
        Task ClearAsync(CancellationToken ct = default);

        /// <summary>
        /// Get cache statistics
        /// </summary>
        Task<CacheStats> GetStatsAsync(CancellationToken ct = default);
    }

    /// <summary>
    /// Cache statistics for monitoring
    /// </summary>
    public class CacheStats
    {
        public long TotalItems { get; set; }
        public long HitCount { get; set; }
        public long MissCount { get; set; }
        public double HitRate => HitCount + MissCount > 0 ? (double)HitCount / (HitCount + MissCount) : 0.0;
        public long MemoryUsage { get; set; }
    }
}
