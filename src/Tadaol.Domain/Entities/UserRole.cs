using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents the association between a user and a role
    /// </summary>
    public class UserRole
    {
        /// <summary>
        /// The user ID for this user role
        /// </summary>
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// The role ID for this user role
        /// </summary>
        public string RoleId { get; set; } = string.Empty;

        /// <summary>
        /// Navigation property to the user
        /// </summary>
        public virtual User User { get; set; } = null!;

        /// <summary>
        /// Navigation property to the role
        /// </summary>
        public virtual Role Role { get; set; } = null!;
    }
}
