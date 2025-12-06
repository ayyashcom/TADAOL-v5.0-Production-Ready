using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Interfaces;

/// <summary>
/// Repository interface for User entity operations
/// </summary>
public interface IUserRepository
{
    /// <summary>
    /// Get user by email address
    /// </summary>
    Task<User?> GetByEmailAsync(string email);
    
    /// <summary>
    /// Get user by ID
    /// </summary>
    Task<User?> GetByIdAsync(Guid id);
    
    /// <summary>
    /// Add new user
    /// </summary>
    Task AddAsync(User user);
    
    /// <summary>
    /// Update existing user
    /// </summary>
    Task UpdateAsync(User user);
    
    /// <summary>
    /// Check if user exists by ID
    /// </summary>
    Task<bool> ExistsAsync(Guid id);
    
    /// <summary>
    /// Check if email already exists
    /// </summary>
    Task<bool> EmailExistsAsync(string email);
    
    /// <summary>
    /// Get user with their accounts
    /// </summary>
    Task<User?> GetWithAccountsAsync(Guid userId);
    
    /// <summary>
    /// Get all active users
    /// </summary>
    Task<IEnumerable<User>> GetActiveUsersAsync();
    
    /// <summary>
    /// Get users by role
    /// </summary>
    Task<IEnumerable<User>> GetByRoleAsync(UserRoleType role);
    
    /// <summary>
    /// Update user's last login time
    /// </summary>
    Task UpdateLastLoginAsync(Guid userId);
    
    /// <summary>
    /// Soft delete user (deactivate)
    /// </summary>
    Task DeactivateUserAsync(Guid userId);
}
