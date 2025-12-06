using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories
{
    /// <summary>
    /// Trade Repository implementation
    /// </summary>
    public class TradeRepository : ITradeRepository
    {
        private readonly TadaolDbContext _context;
        private readonly DbSet<Trade> _dbSet;

        public TradeRepository(TadaolDbContext context)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _dbSet = context.Set<Trade>();
        }

        public async Task<Trade?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .FirstOrDefaultAsync(t => t.Id == id, cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetByAccountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetByOrderAsync(Guid orderId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.OrderId == orderId)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetBySymbolAsync(string symbol, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.Symbol == symbol)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetClosedTradesAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId && t.ClosedAt.HasValue)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetOpenTradesAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId && !t.ClosedAt.HasValue)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Trade>> GetByDateRangeAsync(Guid accountId, DateTime startDate, DateTime endDate, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId && t.CreatedAt >= startDate && t.CreatedAt <= endDate)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(cancellationToken);
        }

        public async Task<Trade> AddAsync(Trade trade, CancellationToken ct = default)
        {
            var entity = await _dbSet.AddAsync(trade, ct);
            await _context.SaveChangesAsync(ct);
            return entity.Entity;
        }

        public async Task<Trade> UpdateAsync(Trade trade, CancellationToken ct = default)
        {
            var entity = _dbSet.Update(trade);
            await _context.SaveChangesAsync(ct);
            return entity.Entity;
        }

        public async Task<IEnumerable<Trade>> GetByPositionAsync(Guid positionId, CancellationToken ct = default)
        {
            return await _dbSet
                .Where(t => t.PositionId == positionId)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(ct);
        }

        public async Task<IEnumerable<Trade>> GetPagedAsync(int page, int pageSize, Guid? positionId = null, CancellationToken ct = default)
        {
            var query = _dbSet.AsQueryable();
            
            if (positionId.HasValue)
            {
                query = query.Where(t => t.PositionId == positionId.Value);
            }
            
            return await query
                .OrderByDescending(t => t.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync(ct);
        }

        public async Task<int> CountAsync(Guid? positionId = null, CancellationToken ct = default)
        {
            if (!positionId.HasValue)
            {
                return await _dbSet.CountAsync(ct);
            }
            
            return await _dbSet
                .CountAsync(t => t.PositionId == positionId.Value, ct);
        }

        public async Task<IEnumerable<Trade>> GetByDateRangeAsync(DateTime from, DateTime to, CancellationToken ct = default)
        {
            return await _dbSet
                .Where(t => t.CreatedAt >= from && t.CreatedAt <= to)
                .OrderByDescending(t => t.CreatedAt)
                .ToListAsync(ct);
        }

        public async Task DeleteAsync(Guid id, CancellationToken cancellationToken = default)
        {
            var trade = await GetByIdAsync(id, cancellationToken);
            if (trade != null)
            {
                _dbSet.Remove(trade);
                await _context.SaveChangesAsync(cancellationToken);
            }
        }

        public async Task<int> CountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .CountAsync(t => t.AccountId == accountId, cancellationToken);
        }

        public async Task<decimal> GetTotalProfitLossAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId)
                .SumAsync(t => t.RealizedPnL, cancellationToken);
        }

        public async Task<decimal> GetWinningTradesPLAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId && t.RealizedPnL > 0)
                .SumAsync(t => t.RealizedPnL, cancellationToken);
        }

        public async Task<decimal> GetLosingTradesPLAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId && t.RealizedPnL < 0)
                .SumAsync(t => t.RealizedPnL, cancellationToken);
        }

        public async Task<int> GetWinningTradesCountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .CountAsync(t => t.AccountId == accountId && t.RealizedPnL > 0, cancellationToken);
        }

        public async Task<int> GetLosingTradesCountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .CountAsync(t => t.AccountId == accountId && t.RealizedPnL < 0, cancellationToken);
        }

        public async Task<bool> ExistsAsync(Guid id, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .AnyAsync(t => t.Id == id, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }

        public async Task<Trade?> GetLatestTradeAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(t => t.AccountId == accountId)
                .OrderByDescending(t => t.CreatedAt)
                .FirstOrDefaultAsync(cancellationToken);
        }
    }
}
