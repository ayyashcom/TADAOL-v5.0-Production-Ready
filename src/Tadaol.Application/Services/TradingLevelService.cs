using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;

namespace Tadaol.Application.Services
{
    public class TradingLevelService : ITradingLevelService
    {
        private readonly ITradingLevelRepository _repository;

        public TradingLevelService(ITradingLevelRepository repository)
        {
            _repository = repository;
        }

        public async Task<TradingLevel?> GetByIdAsync(Guid id)
        {
            return await _repository.GetByIdAsync(id);
        }

        public async Task<TradingLevel?> GetByLevelNumberAsync(int levelNumber)
        {
            return await _repository.GetByLevelNumberAsync(levelNumber);
        }

        public async Task<IEnumerable<TradingLevel>> GetAllAsync()
        {
            return await _repository.GetAllAsync();
        }

        public async Task<TradingLevel> CreateAsync(TradingLevel tradingLevel)
        {
            return await _repository.CreateAsync(tradingLevel);
        }

        public async Task<TradingLevel?> UpdateAsync(Guid id, TradingLevel tradingLevel)
        {
            var existing = await _repository.GetByIdAsync(id);
            if (existing == null) return null;

            existing.LevelName = tradingLevel.LevelName;
            existing.LevelNumber = tradingLevel.LevelNumber;
            existing.MinimumPositionSize = tradingLevel.MinimumPositionSize;
            existing.MaximumPositionSize = tradingLevel.MaximumPositionSize;
            existing.MaximumLeverage = tradingLevel.MaximumLeverage;
            existing.RiskLevel = tradingLevel.RiskLevel;

            return await _repository.UpdateAsync(existing);
        }

        public async Task<bool> DeleteAsync(Guid id)
        {
            return await _repository.DeleteAsync(id);
        }
    }
}
