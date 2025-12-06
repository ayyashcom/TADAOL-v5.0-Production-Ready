using System.Linq;
using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces;

public interface IOrderRepository
{
    Task<Order?> GetByIdAsync(Guid id);
    Task<IEnumerable<Order>> GetByAccountIdAsync(Guid accountId);
    Task<IQueryable<Order>> GetByAccountQueryAsync(Guid accountId);
    Task<IEnumerable<Order>> GetPendingOrdersAsync();
    Task AddAsync(Order order);
    Task UpdateAsync(Order order);
    Task DeleteAsync(Guid id);
    Task<bool> ExistsAsync(Guid id);
}
