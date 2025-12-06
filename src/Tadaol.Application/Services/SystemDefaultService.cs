using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;

namespace Tadaol.Application.Services
{
    public class SystemDefaultService : ISystemDefaultService
    {
        private readonly ISystemDefaultRepository _repository;

        public SystemDefaultService(ISystemDefaultRepository repository)
        {
            _repository = repository;
        }

        public async Task<SystemDefault?> GetByKeyAsync(string settingKey)
        {
            return await _repository.GetByKeyAsync(settingKey);
        }

        public async Task<string> GetValueAsync(string settingKey, string? defaultValue = null)
        {
            return await _repository.GetValueAsync(settingKey, defaultValue);
        }

        public async Task<bool> GetBooleanAsync(string settingKey, bool defaultValue = false)
        {
            return await _repository.GetBooleanAsync(settingKey, defaultValue);
        }

        public async Task<int> GetIntegerAsync(string settingKey, int defaultValue = 0)
        {
            return await _repository.GetIntegerAsync(settingKey, defaultValue);
        }

        public async Task<decimal> GetDecimalAsync(string settingKey, decimal defaultValue = 0m)
        {
            return await _repository.GetDecimalAsync(settingKey, defaultValue);
        }

        public async Task<IEnumerable<SystemDefault>> GetAllAsync()
        {
            return await _repository.GetAllAsync();
        }

        public async Task<IEnumerable<SystemDefault>> GetByCategoryAsync(SettingCategory category)
        {
            return await _repository.GetByCategoryAsync(category);
        }

        public async Task<SystemDefault> AddOrUpdateAsync(SystemDefault systemDefault)
        {
            return await _repository.AddOrUpdateAsync(systemDefault);
        }

        public async Task<bool> DeleteAsync(string settingKey)
        {
            return await _repository.DeleteAsync(settingKey);
        }

        public async Task<bool> ExistsAsync(string settingKey)
        {
            return await _repository.ExistsAsync(settingKey);
        }

        public async Task InitializeDefaultsAsync()
        {
            await _repository.InitializeDefaultsAsync();
        }
    }
}
