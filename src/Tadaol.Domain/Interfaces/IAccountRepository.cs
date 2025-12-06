using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces;

public interface IAccountRepository
{
    Task<Account?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<Account?> GetByUserIdAsync(string userId, CancellationToken ct = default);
    Task<IEnumerable<Account>> GetAllAsync(CancellationToken ct = default);
    Task<IEnumerable<Account>> GetAccountsWithAiConsentAsync(CancellationToken ct = default);
    Task<Account> AddAsync(Account account, CancellationToken ct = default);
    Task<Account> UpdateAsync(Account account, CancellationToken ct = default);
    Task DeleteAsync(Guid id, CancellationToken ct = default);
    Task<bool> ExistsAsync(Guid id, CancellationToken ct = default);
}
