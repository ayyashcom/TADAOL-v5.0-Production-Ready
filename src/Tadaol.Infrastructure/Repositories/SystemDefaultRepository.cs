using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories
{
    /// <summary>
    /// Repository implementation for SystemDefault entity
    /// Manages system-wide configuration settings
    /// </summary>
    public class SystemDefaultRepository : ISystemDefaultRepository
    {
        private readonly TadaolDbContext _context;
        private readonly ILogger<SystemDefaultRepository> _logger;

        public SystemDefaultRepository(
            TadaolDbContext context,
            ILogger<SystemDefaultRepository> logger)
        {
            _context = context;
            _logger = logger;
        }

        public async Task<SystemDefault?> GetByKeyAsync(string settingKey)
        {
            try
            {
                return await _context.SystemDefaults
                    .FirstOrDefaultAsync(s => s.SettingKey == settingKey);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system default by key: {SettingKey}", settingKey);
                throw;
            }
        }

        public async Task<string> GetValueAsync(string settingKey, string? defaultValue = null)
        {
            try
            {
                var setting = await GetByKeyAsync(settingKey);
                return setting?.SettingValue ?? defaultValue ?? string.Empty;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system default value: {SettingKey}", settingKey);
                return defaultValue ?? string.Empty;
            }
        }

        public async Task<bool> GetBooleanAsync(string settingKey, bool defaultValue = false)
        {
            try
            {
                var value = await GetValueAsync(settingKey, defaultValue.ToString());
                return bool.TryParse(value, out var result) ? result : defaultValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system default as boolean: {SettingKey}", settingKey);
                return defaultValue;
            }
        }

        public async Task<int> GetIntegerAsync(string settingKey, int defaultValue = 0)
        {
            try
            {
                var value = await GetValueAsync(settingKey, defaultValue.ToString());
                return int.TryParse(value, out var result) ? result : defaultValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system default as integer: {SettingKey}", settingKey);
                return defaultValue;
            }
        }

        public async Task<decimal> GetDecimalAsync(string settingKey, decimal defaultValue = 0m)
        {
            try
            {
                var value = await GetValueAsync(settingKey, defaultValue.ToString());
                return decimal.TryParse(value, out var result) ? result : defaultValue;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system default as decimal: {SettingKey}", settingKey);
                return defaultValue;
            }
        }

        public async Task<IEnumerable<SystemDefault>> GetAllAsync()
        {
            try
            {
                return await _context.SystemDefaults
                    .OrderBy(s => s.Category)
                    .ThenBy(s => s.SettingKey)
                    .ToListAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting all system defaults");
                throw;
            }
        }

        public async Task<IEnumerable<SystemDefault>> GetByCategoryAsync(SettingCategory category)
        {
            try
            {
                return await _context.SystemDefaults
                    .Where(s => s.Category == category)
                    .OrderBy(s => s.SettingKey)
                    .ToListAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system defaults by category: {Category}", category);
                throw;
            }
        }

        public async Task<IEnumerable<SystemDefault>> GetCriticalSettingsAsync()
        {
            try
            {
                return await _context.SystemDefaults
                    .Where(s => s.IsCritical)
                    .OrderBy(s => s.Category)
                    .ThenBy(s => s.SettingKey)
                    .ToListAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting critical system defaults");
                throw;
            }
        }

        public async Task<SystemDefault> AddOrUpdateAsync(SystemDefault systemDefault)
        {
            try
            {
                var existing = await GetByKeyAsync(systemDefault.SettingKey);
                
                if (existing != null)
                {
                    existing.SettingValue = systemDefault.SettingValue;
                    existing.FallbackValue = systemDefault.FallbackValue;
                    existing.Description = systemDefault.Description;
                    existing.SettingType = systemDefault.SettingType;
                    existing.Category = systemDefault.Category;
                    existing.IsCritical = systemDefault.IsCritical;
                    existing.UpdatedAt = DateTime.UtcNow;
                    
                    await _context.SaveChangesAsync();
                    return existing;
                }
                else
                {
                    systemDefault.Id = Guid.NewGuid();
                    systemDefault.CreatedAt = DateTime.UtcNow;
                    systemDefault.UpdatedAt = DateTime.UtcNow;
                    
                    _context.SystemDefaults.Add(systemDefault);
                    await _context.SaveChangesAsync();
                    return systemDefault;
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error adding/updating system default: {SettingKey}", systemDefault.SettingKey);
                throw;
            }
        }

        public async Task<bool> UpdateValueAsync(string settingKey, string newValue, string? fallbackValue = null)
        {
            try
            {
                var setting = await GetByKeyAsync(settingKey);
                if (setting == null)
                    return false;

                setting.SettingValue = newValue;
                if (fallbackValue != null)
                    setting.FallbackValue = fallbackValue;
                setting.UpdatedAt = DateTime.UtcNow;

                await _context.SaveChangesAsync();
                return true;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error updating system default value: {SettingKey}", settingKey);
                throw;
            }
        }

        public async Task<bool> DeleteAsync(string settingKey)
        {
            try
            {
                var setting = await GetByKeyAsync(settingKey);
                if (setting == null)
                    return false;

                _context.SystemDefaults.Remove(setting);
                await _context.SaveChangesAsync();
                return true;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error deleting system default: {SettingKey}", settingKey);
                throw;
            }
        }

        public async Task<bool> ExistsAsync(string settingKey)
        {
            try
            {
                return await _context.SystemDefaults
                    .AnyAsync(s => s.SettingKey == settingKey);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error checking if system default exists: {SettingKey}", settingKey);
                throw;
            }
        }

        public async Task<IEnumerable<SystemDefaultSummary>> GetSummaryAsync()
        {
            try
            {
                return await _context.SystemDefaults
                    .GroupBy(s => s.Category)
                    .Select(g => new SystemDefaultSummary
                    {
                        Category = g.Key.ToString(),
                        TotalSettings = g.Count(),
                        CriticalSettings = g.Count(s => s.IsCritical),
                        LastUpdated = g.Max(s => s.UpdatedAt)
                    })
                    .ToListAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting system defaults summary");
                throw;
            }
        }

        public async Task<(bool IsValid, List<string> MissingSettings)> ValidateCriticalSettingsAsync()
        {
            try
            {
                var criticalSettings = await GetCriticalSettingsAsync();
                var missingSettings = new List<string>();

                // Define required critical settings
                var requiredCriticalSettings = new[]
                {
                    "MAX_DAILY_LOSS",
                    "MAX_POSITION_SIZE",
                    "TRADING_ENABLED",
                    "AI_ENABLED",
                    "RISK_LEVEL_DEFAULT"
                };

                foreach (var required in requiredCriticalSettings)
                {
                    var setting = criticalSettings.FirstOrDefault(s => s.SettingKey == required);
                    if (setting == null || string.IsNullOrWhiteSpace(setting.SettingValue))
                    {
                        missingSettings.Add(required);
                    }
                }

                return (missingSettings.Count == 0, missingSettings);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error validating critical system defaults");
                throw;
            }
        }

        public async Task InitializeDefaultsAsync()
        {
            try
            {
                var defaultSettings = new List<SystemDefault>
                {
                    // Trading settings - CORRECT CONSTRUCTOR ORDER: (key, value, type, category, description, fallback, isCritical)
                    new SystemDefault("MAX_DAILY_LOSS", "1000", SettingType.Decimal, SettingCategory.Trading, "Maximum daily loss limit", "500", true),
                    new SystemDefault("MAX_POSITION_SIZE", "10000", SettingType.Decimal, SettingCategory.Trading, "Maximum position size", "5000", true),
                    new SystemDefault("MAX_OPEN_POSITIONS", "10", SettingType.Integer, SettingCategory.Trading, "Maximum open positions", "5", true),
                    new SystemDefault("TRADING_ENABLED", "true", SettingType.Boolean, SettingCategory.Trading, "Enable trading", "false", true),
                    new SystemDefault("DEFAULT_CURRENCY", "USD", SettingType.String, SettingCategory.Trading, "Default trading currency", null, false),

                    // AI settings
                    new SystemDefault("AI_ENABLED", "true", SettingType.Boolean, SettingCategory.AI, "Enable AI trading", "false", true),
                    new SystemDefault("AI_CONFIDENCE_THRESHOLD", "0.75", SettingType.Decimal, SettingCategory.AI, "AI confidence threshold", "0.7", true),
                    new SystemDefault("AI_MAX_TRADES_PER_DAY", "50", SettingType.Integer, SettingCategory.AI, "Maximum AI trades per day", "25", false),
                    new SystemDefault("AI_MIN_ACCURACY", "0.85", SettingType.Decimal, SettingCategory.AI, "Minimum AI accuracy", "0.8", true),

                    // Risk settings
                    new SystemDefault("RISK_LEVEL_DEFAULT", "Moderate", SettingType.String, SettingCategory.Risk, "Default risk level", "Conservative", true),
                    new SystemDefault("STOP_LOSS_PERCENTAGE", "2.0", SettingType.Decimal, SettingCategory.Risk, "Default stop loss percentage", "1.5", true),
                    new SystemDefault("TAKE_PROFIT_PERCENTAGE", "3.0", SettingType.Decimal, SettingCategory.Risk, "Default take profit percentage", "2.0", true),

                    // Notification settings
                    new SystemDefault("NOTIFICATION_TELEGRAM_ENABLED", "true", SettingType.Boolean, SettingCategory.Notifications, "Enable Telegram notifications", "false", false),
                    new SystemDefault("NOTIFICATION_EMAIL_ENABLED", "true", SettingType.Boolean, SettingCategory.Notifications, "Enable email notifications", "false", false),
                    new SystemDefault("NOTIFICATION_TRADE_EXECUTED", "true", SettingType.Boolean, SettingCategory.Notifications, "Notify on trade executed", "false", false),

                    // System settings
                    new SystemDefault("SYSTEM_MAINTENANCE_MODE", "false", SettingType.Boolean, SettingCategory.System, "System maintenance mode", "false", true),
                    new SystemDefault("SYSTEM_VERSION", "5.0.0", SettingType.String, SettingCategory.System, "Current system version", "5.0.0", false),
                    new SystemDefault("SESSION_TIMEOUT_MINUTES", "30", SettingType.Integer, SettingCategory.Security, "Session timeout in minutes", "15", true)
                };

                foreach (var setting in defaultSettings)
                {
                    if (!await ExistsAsync(setting.SettingKey))
                    {
                        setting.Id = Guid.NewGuid();
                        setting.CreatedAt = DateTime.UtcNow;
                        setting.UpdatedAt = DateTime.UtcNow;
                        _context.SystemDefaults.Add(setting);
                    }
                }

                await _context.SaveChangesAsync();
                _logger.LogInformation("System defaults initialized successfully");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error initializing system defaults");
                throw;
            }
        }
    }
}
