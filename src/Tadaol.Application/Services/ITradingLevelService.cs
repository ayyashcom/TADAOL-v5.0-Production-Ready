using Tadaol.Domain.Entities;

namespace Tadaol.Application.Services
{
    public interface ITradingLevelService
    {
        Task<TradingLevel?> GetByIdAsync(Guid id);
        Task<TradingLevel?> GetByLevelNumberAsync(int levelNumber);
        Task<IEnumerable<TradingLevel>> GetAllAsync();
        Task<TradingLevel> CreateAsync(TradingLevel tradingLevel);
        Task<TradingLevel?> UpdateAsync(Guid id, TradingLevel tradingLevel);
        Task<bool> DeleteAsync(Guid id);
    }
}
