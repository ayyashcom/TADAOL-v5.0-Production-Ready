using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories
{
    /// <summary>
    /// Position Repository implementation
    /// </summary>
    public class PositionRepository : IPositionRepository
    {
        private readonly TadaolDbContext _context;
        private readonly DbSet<Position> _dbSet;

        public PositionRepository(TadaolDbContext context)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _dbSet = context.Set<Position>();
        }

        public async Task<Position?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
        }

        public async Task<IEnumerable<Position>> GetByAccountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(p => p.AccountId == accountId)
                .ToListAsync(cancellationToken);
        }

        public async Task<Position?> GetByAccountAndSymbolAsync(Guid accountId, string symbol, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .FirstOrDefaultAsync(p => p.AccountId == accountId && p.Symbol == symbol, cancellationToken);
        }

        public async Task<IEnumerable<Position>> GetOpenPositionsAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(p => p.AccountId == accountId && p.Status == PositionStatus.Open)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<Position>> GetBySymbolAsync(string symbol, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(p => p.Symbol == symbol)
                .ToListAsync(cancellationToken);
        }

        public async Task<Position> AddAsync(Position position, CancellationToken ct = default)
        {
            var entity = await _dbSet.AddAsync(position, ct);
            await _context.SaveChangesAsync(ct);
            return entity.Entity;
        }

        public async Task<Position> UpdateAsync(Position position, CancellationToken ct = default)
        {
            var entity = _dbSet.Update(position);
            await _context.SaveChangesAsync(ct);
            return entity.Entity;
        }

        public async Task<IEnumerable<Position>> GetPagedAsync(int page, int pageSize, string? symbol = null, CancellationToken ct = default)
        {
            var query = _dbSet.AsQueryable();
            
            if (!string.IsNullOrEmpty(symbol))
            {
                query = query.Where(p => p.Symbol == symbol);
            }
            
            return await query
                .OrderByDescending(p => p.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync(ct);
        }

        public async Task<int> CountAsync(string? symbol = null, CancellationToken ct = default)
        {
            if (string.IsNullOrEmpty(symbol))
            {
                return await _dbSet.CountAsync(ct);
            }
            
            return await _dbSet
                .CountAsync(p => p.Symbol == symbol, ct);
        }

        public async Task DeleteAsync(Guid id, CancellationToken cancellationToken = default)
        {
            var position = await GetByIdAsync(id, cancellationToken);
            if (position != null)
            {
                _dbSet.Remove(position);
                await _context.SaveChangesAsync(cancellationToken);
            }
        }

        public async Task<int> CountAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .CountAsync(p => p.AccountId == accountId, cancellationToken);
        }

        public async Task<decimal> GetTotalValueAsync(Guid accountId, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(p => p.AccountId == accountId && p.Status == PositionStatus.Open)
                .SumAsync(p => p.Quantity * p.EntryPrice, cancellationToken);
        }

        public async Task<bool> ExistsAsync(Guid id, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .AnyAsync(p => p.Id == id, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }
    }
}
