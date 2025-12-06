using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.Enums;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Repositories;

/// <summary>
/// Repository implementation for User entity operations
/// </summary>
public class UserRepository : IUserRepository
{
    private readonly TadaolDbContext _context;
    private readonly ILogger<UserRepository> _logger;

    public UserRepository(TadaolDbContext context, ILogger<UserRepository> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<User?> GetByEmailAsync(string email)
    {
        try
        {
            return await _context.Users
                .FirstOrDefaultAsync(u => u.Email.ToLower() == email.ToLower());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting user by email: {Email}", email);
            return null;
        }
    }

    public async Task<User?> GetByIdAsync(Guid id)
    {
        try
        {
            return await _context.Users
                .FirstOrDefaultAsync(u => u.Id == id.ToString());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting user by ID: {UserId}", id);
            return null;
        }
    }

    public async Task AddAsync(User user)
    {
        try
        {
            await _context.Users.AddAsync(user);
            await _context.SaveChangesAsync();
            _logger.LogInformation("User created successfully: {UserId} - {Email}", user.Id, user.Email);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error adding user: {Email}", user.Email);
            throw;
        }
    }

    public async Task UpdateAsync(User user)
    {
        try
        {
            _context.Users.Update(user);
            await _context.SaveChangesAsync();
            _logger.LogInformation("User updated successfully: {UserId} - {Email}", user.Id, user.Email);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating user: {UserId}", user.Id);
            throw;
        }
    }

    public async Task<bool> ExistsAsync(Guid id)
    {
        try
        {
            return await _context.Users.AnyAsync(u => u.Id == id.ToString());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking if user exists: {UserId}", id);
            return false;
        }
    }

    public async Task<bool> EmailExistsAsync(string email)
    {
        try
        {
            return await _context.Users
                .AnyAsync(u => u.Email.ToLower() == email.ToLower());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking if email exists: {Email}", email);
            return false;
        }
    }

    public async Task<User?> GetWithAccountsAsync(Guid userId)
    {
        try
        {
            return await _context.Users
                .Include(u => u.Accounts)
                .FirstOrDefaultAsync(u => u.Id == userId.ToString());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting user with accounts: {UserId}", userId);
            return null;
        }
    }

    public async Task<IEnumerable<User>> GetActiveUsersAsync()
    {
        try
        {
            return await _context.Users
                .Where(u => u.IsActive)
                .OrderBy(u => u.CreatedAt)
                .ToListAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting active users");
            return Enumerable.Empty<User>();
        }
    }

    public async Task<IEnumerable<User>> GetByRoleAsync(UserRoleType role)
    {
        try
        {
            var roleName = role.ToString();
            return await _context.Users
                .Where(u => u.IsActive && 
                    u.UserRoles.Any(ur => ur.Role.Name.Contains(roleName)))
                .OrderBy(u => u.CreatedAt)
                .ToListAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting users by role: {Role}", role);
            return Enumerable.Empty<User>();
        }
    }

    public async Task UpdateLastLoginAsync(Guid userId)
    {
        try
        {
            var user = await GetByIdAsync(userId);
            if (user != null)
            {
                user.UpdateLastLogin();
                await UpdateAsync(user);
                _logger.LogInformation("Last login updated for user: {UserId}", userId);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating last login for user: {UserId}", userId);
        }
    }

    public async Task DeactivateUserAsync(Guid userId)
    {
        try
        {
            var user = await GetByIdAsync(userId);
            if (user != null)
            {
                user.IsActive = false;
                user.UpdatedAt = DateTime.UtcNow;
                await UpdateAsync(user);
                _logger.LogInformation("User deactivated: {UserId} - {Email}", user.Id, user.Email);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deactivating user: {UserId}", userId);
        }
    }

    /// <summary>
    /// Get user with audit trail
    /// </summary>
    public async Task<User?> GetWithAuditTrailAsync(Guid userId)
    {
        try
        {
            return await _context.Users
                .Include(u => u.TradeAudits)
                .FirstOrDefaultAsync(u => u.Id == userId.ToString());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting user with audit trail: {UserId}", userId);
            return null;
        }
    }

    /// <summary>
    /// Get users created within date range
    /// </summary>
    public async Task<IEnumerable<User>> GetUsersByDateRangeAsync(DateTime startDate, DateTime endDate)
    {
        try
        {
            return await _context.Users
                .Where(u => u.CreatedAt >= startDate && u.CreatedAt <= endDate)
                .OrderBy(u => u.CreatedAt)
                .ToListAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting users by date range: {StartDate} - {EndDate}", startDate, endDate);
            return Enumerable.Empty<User>();
        }
    }

    /// <summary>
    /// Search users by name or email
    /// </summary>
    public async Task<IEnumerable<User>> SearchUsersAsync(string searchTerm)
    {
        try
        {
            var term = searchTerm.ToLower();
            return await _context.Users
                .Where(u => u.IsActive && 
                    (u.Email.ToLower().Contains(term) ||
                     u.FirstName.ToLower().Contains(term) ||
                     u.LastName.ToLower().Contains(term)))
                .OrderBy(u => u.FirstName)
                .ThenBy(u => u.LastName)
                .ToListAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error searching users: {SearchTerm}", searchTerm);
            return Enumerable.Empty<User>();
        }
    }
}
