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
    /// Market Data Repository implementation
    /// </summary>
    public class MarketDataRepository : IMarketDataRepository
    {
        private readonly TadaolDbContext _context;
        private readonly DbSet<MarketData> _dbSet;

        public MarketDataRepository(TadaolDbContext context)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _dbSet = context.Set<MarketData>();
        }

        public async Task<MarketData?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .FirstOrDefaultAsync(m => m.Id == id, cancellationToken);
        }

        public async Task<MarketData?> GetLatestAsync(string symbol, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(m => m.Symbol == symbol)
                .OrderByDescending(m => m.Timestamp)
                .FirstOrDefaultAsync(cancellationToken);
        }

        public async Task<IEnumerable<MarketData>> GetBySymbolAsync(string symbol, CancellationToken ct = default)
        {
            return await _dbSet
                .Where(m => m.Symbol == symbol)
                .OrderByDescending(m => m.Timestamp)
                .ToListAsync(ct);
        }

        public async Task<IEnumerable<MarketData>> GetHistoryAsync(string symbol, DateTime from, DateTime to, CancellationToken ct = default)
        {
            return await _dbSet
                .Where(m => m.Symbol == symbol && m.Timestamp >= from && m.Timestamp <= to)
                .OrderBy(m => m.Timestamp)
                .ToListAsync(ct);
        }

        public async Task<IEnumerable<MarketData>> GetPagedAsync(int page, int pageSize, string? symbol = null, CancellationToken ct = default)
        {
            var query = _dbSet.AsQueryable();
            
            if (!string.IsNullOrEmpty(symbol))
            {
                query = query.Where(m => m.Symbol == symbol);
            }
            
            return await query
                .OrderByDescending(m => m.Timestamp)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .ToListAsync(ct);
        }

        public async Task<IEnumerable<MarketData>> GetByDateRangeAsync(DateTime from, DateTime to, CancellationToken ct = default)
        {
            return await _dbSet
                .Where(m => m.Timestamp >= from && m.Timestamp <= to)
                .OrderBy(m => m.Timestamp)
                .ToListAsync(ct);
        }

        public async Task<int> CountAsync(string? symbol = null, CancellationToken ct = default)
        {
            if (string.IsNullOrEmpty(symbol))
            {
                return await _dbSet.CountAsync(ct);
            }
            
            return await _dbSet
                .CountAsync(m => m.Symbol == symbol, ct);
        }

        public async Task<IEnumerable<MarketData>> GetByDateRangeAsync(string symbol, DateTime startDate, DateTime endDate, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Where(m => m.Symbol == symbol && m.Timestamp >= startDate && m.Timestamp <= endDate)
                .OrderBy(m => m.Timestamp)
                .ToListAsync(cancellationToken);
        }

        public async Task<IEnumerable<MarketData>> GetLatestMultipleAsync(IEnumerable<string> symbols, CancellationToken cancellationToken = default)
        {
            var symbolList = symbols.ToList();
            var latestData = new List<MarketData>();

            foreach (var symbol in symbolList)
            {
                var latest = await GetLatestAsync(symbol, cancellationToken);
                if (latest != null)
                {
                    latestData.Add(latest);
                }
            }

            return latestData;
        }

        public async Task<IEnumerable<MarketData>> GetByTimeframeAsync(string symbol, string timeframe, int limit = 500, CancellationToken cancellationToken = default)
        {
            // Calculate start date based on timeframe
            var startDate = CalculateStartDateFromTimeframe(timeframe);
            
            return await _dbSet
                .Where(m => m.Symbol == symbol && m.Timestamp >= startDate)
                .OrderByDescending(m => m.Timestamp)
                .Take(limit)
                .ToListAsync(cancellationToken);
        }

    public async Task<MarketData> AddAsync(MarketData marketData, CancellationToken ct = default)
    {
        var entity = await _context.MarketData.AddAsync(marketData, ct);
        await _context.SaveChangesAsync(ct);
        return entity.Entity;
    }

        public async Task<MarketData> UpdateAsync(MarketData marketData, CancellationToken ct = default)
        {
            var entity = _context.MarketData.Update(marketData);
            await _context.SaveChangesAsync(ct);
            return entity.Entity;
        }

        public async Task DeleteAsync(Guid id, CancellationToken cancellationToken = default)
        {
            var marketData = await GetByIdAsync(id, cancellationToken);
            if (marketData != null)
            {
                _dbSet.Remove(marketData);
                await _context.SaveChangesAsync(cancellationToken);
            }
        }

        public async Task DeleteOldDataAsync(string symbol, DateTime cutoffDate, CancellationToken cancellationToken = default)
        {
            var oldData = await _dbSet
                .Where(m => m.Symbol == symbol && m.Timestamp < cutoffDate)
                .ToListAsync(cancellationToken);

            if (oldData.Any())
            {
                _dbSet.RemoveRange(oldData);
                await _context.SaveChangesAsync(cancellationToken);
            }
        }


        public async Task<decimal> GetLatestPriceAsync(string symbol, CancellationToken cancellationToken = default)
        {
            var latest = await GetLatestAsync(symbol, cancellationToken);
            return latest?.ClosePrice ?? 0;
        }

        public async Task<DateTime?> GetLatestTimestampAsync(string symbol, CancellationToken cancellationToken = default)
        {
            var latest = await GetLatestAsync(symbol, cancellationToken);
            return latest?.Timestamp;
        }

        public async Task<bool> ExistsAsync(string symbol, DateTime timestamp, CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .AnyAsync(m => m.Symbol == symbol && m.Timestamp == timestamp, cancellationToken);
        }

        public async Task SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            await _context.SaveChangesAsync(cancellationToken);
        }

        public async Task<IEnumerable<string>> GetAvailableSymbolsAsync(CancellationToken cancellationToken = default)
        {
            return await _dbSet
                .Select(m => m.Symbol)
                .Distinct()
                .ToListAsync(cancellationToken);
        }

        public async Task<Dictionary<string, decimal>> GetAllLatestPricesAsync(CancellationToken cancellationToken = default)
        {
            var symbols = await GetAvailableSymbolsAsync(cancellationToken);
            var prices = new Dictionary<string, decimal>();

            foreach (var symbol in symbols)
            {
                var price = await GetLatestPriceAsync(symbol, cancellationToken);
                prices[symbol] = price;
            }

            return prices;
        }

        private DateTime CalculateStartDateFromTimeframe(string timeframe)
        {
            var now = DateTime.UtcNow;
            
            return timeframe.ToLower() switch
            {
                "1m" => now.AddMinutes(-100),
                "5m" => now.AddMinutes(-500),
                "15m" => now.AddMinutes(-150),
                "1h" => now.AddHours(-500),
                "4h" => now.AddHours(-2000),
                "1d" => now.AddDays(-500),
                "1w" => now.AddDays(-3500),
                _ => now.AddHours(-24) // Default to last 24 hours
            };
        }
    }
}
