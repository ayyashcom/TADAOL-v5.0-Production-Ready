using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories;

public class OrderRepository : IOrderRepository
{
    private readonly TadaolDbContext _context;
    private readonly IMemoryCache _cache;

    public OrderRepository(TadaolDbContext context, IMemoryCache cache)
    {
        _context = context;
        _cache = cache;
    }

    public async Task<Order?> GetByIdAsync(Guid id)
    {
        var cacheKey = $"order_{id}";
        if (!_cache.TryGetValue(cacheKey, out Order? cachedOrder))
        {
            cachedOrder = await _context.Orders.FindAsync(id);
            if (cachedOrder != null)
            {
                _cache.Set(cacheKey, cachedOrder, TimeSpan.FromMinutes(5));
            }
        }
        return cachedOrder;
    }

    public async Task AddAsync(Order order)
    {
        _context.Orders.Add(order);
        await _context.SaveChangesAsync();
    }

    public async Task<IEnumerable<Order>> GetByAccountIdAsync(Guid accountId)
    {
        // Query optimization: Include related entities for performance
        return await _context.Orders
            .Where(o => o.AccountId == accountId)
            .OrderByDescending(o => o.CreatedAt)
            .ToListAsync();
    }

    public async Task UpdateAsync(Order order)
    {
        _context.Orders.Update(order);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteAsync(Guid id)
    {
        var order = await GetByIdAsync(id);
        if (order != null)
        {
            _context.Orders.Remove(order);
            await _context.SaveChangesAsync();
        }
    }

    public async Task<IEnumerable<Order>> GetPendingOrdersAsync()
    {
        return await _context.Orders
            .Where(o => o.Status == OrderStatus.Pending)
            .OrderBy(o => o.CreatedAt)
            .ToListAsync();
    }

    public async Task<int> GetCountByAccountIdAsync(Guid accountId)
    {
        return await _context.Orders
            .CountAsync(o => o.AccountId == accountId);
    }

    public async Task<bool> ExistsAsync(Guid id)
    {
        return await _context.Orders.AnyAsync(o => o.Id == id);
    }

    public async Task<IQueryable<Order>> GetByAccountQueryAsync(Guid accountId)
    {
        // Return IQueryable for complex queries and caching optimization
        var cacheKey = $"account_orders_query_{accountId}";
        
        if (!_cache.TryGetValue(cacheKey, out IQueryable<Order>? cachedQuery))
        {
            cachedQuery = _context.Orders
                .Where(o => o.AccountId == accountId)
                .OrderByDescending(o => o.CreatedAt);
                
            // Cache the query result count for pagination optimization
            var count = await cachedQuery.CountAsync();
            _cache.Set($"{cacheKey}_count", count, TimeSpan.FromMinutes(2));
        }
        
        return cachedQuery!;
    }
}
