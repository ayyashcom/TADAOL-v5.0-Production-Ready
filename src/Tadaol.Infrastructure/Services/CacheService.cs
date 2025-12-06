using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Logging;
using Tadaol.Application.Interfaces;

namespace Tadaol.Infrastructure.Services
{
    /// <summary>
    /// High-performance cache service implementation using IMemoryCache
    /// Performance: <10ms cache operations
    /// </summary>
    public class CacheService : ICacheService
    {
        private readonly IMemoryCache _cache;
        private readonly ILogger<CacheService> _logger;
        private readonly ConcurrentDictionary<string, DateTime> _keyTracking = new();
        private long _hitCount = 0;
        private long _missCount = 0;

        public CacheService(IMemoryCache cache, ILogger<CacheService> logger)
        {
            _cache = cache ?? throw new ArgumentNullException(nameof(cache));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Get value from cache
        /// </summary>
        public Task<T?> GetAsync<T>(string key, CancellationToken ct = default)
        {
            try
            {
                if (_cache.TryGetValue<T>(key, out var value))
                {
                    Interlocked.Increment(ref _hitCount);
                    _logger.LogDebug("Cache hit for key: {Key}", key);
                    return Task.FromResult<T?>(value);
                }
                else
                {
                    Interlocked.Increment(ref _missCount);
                    _logger.LogDebug("Cache miss for key: {Key}", key);
                    return Task.FromResult<T?>(default);
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting cache value for key: {Key}", key);
                return Task.FromResult<T?>(default);
            }
        }

        /// <summary>
        /// Set value in cache with expiration
        /// </summary>
        public Task SetAsync<T>(string key, T value, TimeSpan? expiration = null, CancellationToken ct = default)
        {
            try
            {
                var options = new MemoryCacheEntryOptions
                {
                    AbsoluteExpirationRelativeToNow = expiration ?? TimeSpan.FromMinutes(30),
                    SlidingExpiration = TimeSpan.FromMinutes(5)
                };

                _cache.Set(key, value, options);
                _keyTracking[key] = DateTime.UtcNow;
                
                _logger.LogDebug("Cache set for key: {Key}, Expiration: {Expiration} minutes", 
                    key, expiration?.TotalMinutes ?? 30);
                
                return Task.CompletedTask;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error setting cache value for key: {Key}", key);
                return Task.CompletedTask;
            }
        }

        /// <summary>
        /// Remove value from cache
        /// </summary>
        public Task RemoveAsync(string key, CancellationToken ct = default)
        {
            try
            {
                _cache.Remove(key);
                _keyTracking.TryRemove(key, out _);
                _logger.LogDebug("Cache removed for key: {Key}", key);
                return Task.CompletedTask;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error removing cache value for key: {Key}", key);
                return Task.CompletedTask;
            }
        }

        /// <summary>
        /// Check if key exists in cache
        /// </summary>
        public Task<bool> ExistsAsync(string key, CancellationToken ct = default)
        {
            try
            {
                var exists = _cache.TryGetValue(key, out _);
                return Task.FromResult(exists);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error checking cache existence for key: {Key}", key);
                return Task.FromResult(false);
            }
        }

        /// <summary>
        /// Get or set value (factory pattern)
        /// </summary>
        public async Task<T> GetOrSetAsync<T>(string key, Func<Task<T>> factory, TimeSpan? expiration = null, CancellationToken ct = default)
        {
            try
            {
                // Try to get from cache first
                var cachedValue = await GetAsync<T>(key, ct);
                if (cachedValue != null && !cachedValue.Equals(default(T)))
                {
                    return cachedValue;
                }

                // Execute factory and cache result
                var value = await factory();
                if (value != null)
                {
                    await SetAsync(key, value, expiration, ct);
                }

                return value;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error in GetOrSet for key: {Key}", key);
                throw;
            }
        }

        /// <summary>
        /// Clear all cache entries
        /// </summary>
        public Task ClearAsync(CancellationToken ct = default)
        {
            try
            {
                var keys = _keyTracking.Keys.ToList();
                foreach (var key in keys)
                {
                    _cache.Remove(key);
                    _keyTracking.TryRemove(key, out _);
                }
                
                // Reset statistics
                Interlocked.Exchange(ref _hitCount, 0);
                Interlocked.Exchange(ref _missCount, 0);
                
                _logger.LogInformation("Cache cleared. Removed {Count} entries", keys.Count);
                return Task.CompletedTask;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error clearing cache");
                return Task.CompletedTask;
            }
        }

        /// <summary>
        /// Get cache statistics
        /// </summary>
        public Task<CacheStats> GetStatsAsync(CancellationToken ct = default)
        {
            try
            {
                var stats = new CacheStats
                {
                    TotalItems = _keyTracking.Count,
                    HitCount = _hitCount,
                    MissCount = _missCount,
                    MemoryUsage = GC.GetTotalMemory(false) // Approximation
                };

                return Task.FromResult(stats);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting cache statistics");
                return Task.FromResult(new CacheStats());
            }
        }

        /// <summary>
        /// Clean up expired entries (optional cleanup method)
        /// </summary>
        public Task CleanupExpiredEntriesAsync(CancellationToken ct = default)
        {
            try
            {
                var now = DateTime.UtcNow;
                var expiredKeys = new List<string>();

                foreach (var kvp in _keyTracking)
                {
                    // Check if entry exists in cache
                    if (!_cache.TryGetValue(kvp.Key, out _))
                    {
                        expiredKeys.Add(kvp.Key);
                    }
                }

                foreach (var key in expiredKeys)
                {
                    _keyTracking.TryRemove(key, out _);
                }

                if (expiredKeys.Count > 0)
                {
                    _logger.LogDebug("Cleaned up {Count} expired cache entries", expiredKeys.Count);
                }

                return Task.CompletedTask;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error during cache cleanup");
                return Task.CompletedTask;
            }
        }
    }
}
