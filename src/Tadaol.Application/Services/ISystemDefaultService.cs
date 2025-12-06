using Tadaol.Domain.Entities;

namespace Tadaol.Application.Services
{
    /// <summary>
    /// Service interface for system default settings management
    /// </summary>
    public interface ISystemDefaultService
    {
        Task<SystemDefault?> GetByKeyAsync(string settingKey);
        Task<string> GetValueAsync(string settingKey, string? defaultValue = null);
        Task<bool> GetBooleanAsync(string settingKey, bool defaultValue = false);
        Task<int> GetIntegerAsync(string settingKey, int defaultValue = 0);
        Task<decimal> GetDecimalAsync(string settingKey, decimal defaultValue = 0m);
        Task<IEnumerable<SystemDefault>> GetAllAsync();
        Task<IEnumerable<SystemDefault>> GetByCategoryAsync(SettingCategory category);
        Task<SystemDefault> AddOrUpdateAsync(SystemDefault systemDefault);
        Task<bool> DeleteAsync(string settingKey);
        Task<bool> ExistsAsync(string settingKey);
        Task InitializeDefaultsAsync();
    }
}
