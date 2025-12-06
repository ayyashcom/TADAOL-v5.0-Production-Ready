using Microsoft.EntityFrameworkCore;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories
{
    public class TradingLevelRepository : ITradingLevelRepository
    {
        private readonly TadaolDbContext _context;

        public TradingLevelRepository(TadaolDbContext context)
        {
            _context = context;
        }

        public async Task<TradingLevel?> GetByIdAsync(Guid id)
        {
            return await _context.TradingLevels.FindAsync(id);
        }

        public async Task<TradingLevel?> GetByLevelNumberAsync(int levelNumber)
        {
            return await _context.TradingLevels
                .FirstOrDefaultAsync(tl => tl.LevelNumber == levelNumber);
        }

        public async Task<IEnumerable<TradingLevel>> GetAllAsync()
        {
            return await _context.TradingLevels.ToListAsync();
        }

        public async Task<TradingLevel> CreateAsync(TradingLevel tradingLevel)
        {
            await _context.TradingLevels.AddAsync(tradingLevel);
            await _context.SaveChangesAsync();
            return tradingLevel;
        }

        public async Task<TradingLevel> UpdateAsync(TradingLevel tradingLevel)
        {
            _context.TradingLevels.Update(tradingLevel);
            await _context.SaveChangesAsync();
            return tradingLevel;
        }

        public async Task<bool> DeleteAsync(Guid id)
        {
            var tradingLevel = await GetByIdAsync(id);
            if (tradingLevel == null) return false;

            _context.TradingLevels.Remove(tradingLevel);
            await _context.SaveChangesAsync();
            return true;
        }
    }
}
