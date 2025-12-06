using Microsoft.EntityFrameworkCore;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories;

public class AccountRepository : IAccountRepository
{
    private readonly TadaolDbContext _context;

    public AccountRepository(TadaolDbContext context)
    {
        _context = context;
    }

    public async Task<Account?> GetByIdAsync(Guid id, CancellationToken ct = default)
    {
        return await _context.Accounts
            .FirstOrDefaultAsync(a => a.Id == id, ct);
    }

    public async Task<Account> AddAsync(Account account, CancellationToken ct = default)
    {
        var entity = await _context.Accounts.AddAsync(account, ct);
        await _context.SaveChangesAsync(ct);
        return entity.Entity;
    }

    public async Task<Account> UpdateAsync(Account account, CancellationToken ct = default)
    {
        var entity = _context.Accounts.Update(account);
        await _context.SaveChangesAsync(ct);
        return entity.Entity;
    }

    public async Task DeleteAsync(Guid id, CancellationToken ct = default)
    {
        var account = await GetByIdAsync(id, ct);
        if (account != null)
        {
            _context.Accounts.Remove(account);
            await _context.SaveChangesAsync(ct);
        }
    }

    public async Task<IEnumerable<Account>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.Accounts
            .OrderBy(a => a.CreatedAt)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<Account>> GetAccountsWithAiConsentAsync(CancellationToken ct = default)
    {
        return await _context.Accounts
            .Where(a => a.AiConsent)
            .OrderBy(a => a.CreatedAt)
            .ToListAsync(ct);
    }

    public async Task<bool> ExistsAsync(Guid id, CancellationToken ct = default)
    {
        return await _context.Accounts.AnyAsync(a => a.Id == id, ct);
    }

    public async Task<Account?> GetByUserIdAsync(string userId, CancellationToken ct = default)
    {
        return await _context.Accounts
            .FirstOrDefaultAsync(a => a.UserId == userId, ct);
    }

    public async Task<IEnumerable<Account>> GetActiveAccountsAsync()
    {
        return await _context.Accounts
            .Where(a => a.AiConsent) // Using AiConsent as active indicator
            .OrderBy(a => a.CreatedAt)
            .ToListAsync();
    }

    public async Task<decimal> GetTotalBalanceAsync()
    {
        // Since Balance is ignored in DbContext, we need to use shadow property
        return await _context.Accounts
            .SumAsync(a => EF.Property<decimal>(a, "BalanceValue"));
    }
}
