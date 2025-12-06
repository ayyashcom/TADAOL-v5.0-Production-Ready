using System;
using System.Collections.Generic;
using Microsoft.AspNetCore.Identity;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a role in system
    /// </summary>
    public class Role : IdentityRole<string>
    {
        /// <summary>
        /// The primary key for role
        /// </summary>
        public new string Id { get; set; } = string.Empty;

        /// <summary>
        /// The name of role
        /// </summary>
        public new string Name { get; set; } = string.Empty;

        /// <summary>
        /// The normalized name of role (for case-insensitive lookups)
        /// </summary>
        public new string NormalizedName { get; set; } = string.Empty;

        /// <summary>
        /// Concurrency stamp for optimistic concurrency
        /// </summary>
        public new string? ConcurrencyStamp { get; set; }

        /// <summary>
        /// Navigation property for role claims
        /// </summary>
        public virtual ICollection<RoleClaim> RoleClaims { get; set; } = new List<RoleClaim>();

        /// <summary>
        /// Navigation property for user roles
        /// </summary>
        public virtual ICollection<UserRole> UserRoles { get; set; } = new List<UserRole>();
    }
}
