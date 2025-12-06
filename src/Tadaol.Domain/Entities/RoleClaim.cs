using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a claim associated with a role
    /// </summary>
    public class RoleClaim
    {
        /// <summary>
        /// The primary key for role claim
        /// </summary>
        public int Id { get; set; }

        /// <summary>
        /// The role ID for this claim
        /// </summary>
        public string RoleId { get; set; } = string.Empty;

        /// <summary>
        /// The claim type
        /// </summary>
        public string? ClaimType { get; set; }

        /// <summary>
        /// The claim value
        /// </summary>
        public string? ClaimValue { get; set; }

        /// <summary>
        /// Navigation property to role
        /// </summary>
        public virtual Role Role { get; set; } = null!;
    }
}
