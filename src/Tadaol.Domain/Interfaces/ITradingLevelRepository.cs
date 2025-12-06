using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    public interface ITradingLevelRepository
    {
        Task<TradingLevel?> GetByIdAsync(Guid id);
        Task<TradingLevel?> GetByLevelNumberAsync(int levelNumber);
        Task<IEnumerable<TradingLevel>> GetAllAsync();
        Task<TradingLevel> CreateAsync(TradingLevel tradingLevel);
        Task<TradingLevel> UpdateAsync(TradingLevel tradingLevel);
        Task<bool> DeleteAsync(Guid id);
    }
}
