using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Repository interface for AI Action entities
    /// </summary>
    public interface IAiActionRepository
    {
        Task<AiAction?> GetByIdAsync(Guid id, CancellationToken ct = default);
        Task<AiAction> CreateAsync(AiAction aiAction, CancellationToken ct = default);
        Task<AiAction> UpdateAsync(AiAction aiAction, CancellationToken ct = default);
        Task DeleteAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<AiAction>> GetAllAsync(CancellationToken ct = default);
        Task<IEnumerable<AiAction>> GetByAccountIdAsync(Guid accountId, CancellationToken ct = default);
        Task<IEnumerable<AiAction>> GetPendingActionsAsync(CancellationToken ct = default);
        Task<bool> ExistsAsync(Guid id, CancellationToken ct = default);
    }
}
