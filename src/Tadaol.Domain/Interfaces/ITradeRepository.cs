using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Repository interface for Trade entity
    /// </summary>
    public interface ITradeRepository
    {
        Task<Trade?> GetByIdAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<Trade>> GetByPositionAsync(Guid positionId, CancellationToken ct = default);
        Task<IEnumerable<Trade>> GetByAccountAsync(Guid accountId, CancellationToken ct = default);
        Task<Trade> AddAsync(Trade trade, CancellationToken ct = default);
        Task<Trade> UpdateAsync(Trade trade, CancellationToken ct = default);
        Task DeleteAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<Trade>> GetPagedAsync(int page, int pageSize, Guid? accountId = null, CancellationToken ct = default);
        Task<int> CountAsync(Guid? accountId = null, CancellationToken ct = default);
        Task<IEnumerable<Trade>> GetByDateRangeAsync(DateTime startDate, DateTime endDate, CancellationToken ct = default);
    }
}
