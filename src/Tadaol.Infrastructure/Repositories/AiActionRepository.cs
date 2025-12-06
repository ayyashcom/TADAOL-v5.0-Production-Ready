using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories;

public class AiActionRepository : IAiActionRepository
{
    private readonly TadaolDbContext _context;
    private readonly ILogger<AiActionRepository> _logger;

    public AiActionRepository(TadaolDbContext context, ILogger<AiActionRepository> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<AiAction?> GetByIdAsync(Guid id, CancellationToken ct = default)
    {
        return await _context.AiActions
            .FirstOrDefaultAsync(a => a.Id == id, ct);
    }

    public async Task<AiAction> CreateAsync(AiAction aiAction, CancellationToken ct = default)
    {
        var entity = await _context.AiActions.AddAsync(aiAction, ct);
        await _context.SaveChangesAsync(ct);
        _logger.LogInformation("Created AiAction {Id} for account {AccountId}", entity.Entity.Id, entity.Entity.AccountId);
        return entity.Entity;
    }

    public async Task<AiAction> UpdateAsync(AiAction aiAction, CancellationToken ct = default)
    {
        var entity = _context.AiActions.Update(aiAction);
        await _context.SaveChangesAsync(ct);
        _logger.LogInformation("Updated AiAction {Id} for account {AccountId}", entity.Entity.Id, entity.Entity.AccountId);
        return entity.Entity;
    }

    public async Task DeleteAsync(Guid id, CancellationToken ct = default)
    {
        var aiAction = await GetByIdAsync(id, ct);
        if (aiAction != null)
        {
            _context.AiActions.Remove(aiAction);
            await _context.SaveChangesAsync(ct);
            _logger.LogInformation("Deleted AiAction {Id} for account {AccountId}", id, aiAction.AccountId);
        }
    }

    public async Task<IEnumerable<AiAction>> GetAllAsync(CancellationToken ct = default)
    {
        return await _context.AiActions
            .OrderBy(a => a.CreatedAt)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<AiAction>> GetByAccountIdAsync(Guid accountId, CancellationToken ct = default)
    {
        return await _context.AiActions
            .Where(a => a.AccountId == accountId)
            .OrderBy(a => a.CreatedAt)
            .ToListAsync(ct);
    }

    public async Task<IEnumerable<AiAction>> GetPendingActionsAsync(CancellationToken ct = default)
    {
        return await _context.AiActions
            .Where(a => a.Status == "Pending")
            .OrderBy(a => a.CreatedAt)
            .ToListAsync(ct);
    }

    public async Task<bool> ExistsAsync(Guid id, CancellationToken ct = default)
    {
        return await _context.AiActions.AnyAsync(a => a.Id == id, ct);
    }
}
