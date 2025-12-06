using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Repository interface for Position entity
    /// </summary>
    public interface IPositionRepository
    {
        Task<Position?> GetByIdAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<Position>> GetByAccountAsync(Guid accountId, CancellationToken ct = default);
        Task<IEnumerable<Position>> GetOpenPositionsAsync(Guid accountId, CancellationToken ct = default);
        Task<Position> AddAsync(Position position, CancellationToken ct = default);
        Task<Position> UpdateAsync(Position position, CancellationToken ct = default);
        Task DeleteAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<Position>> GetPagedAsync(int page, int pageSize, string? symbol = null, CancellationToken ct = default);
        Task<int> CountAsync(string? symbol = null, CancellationToken ct = default);
    }
}
