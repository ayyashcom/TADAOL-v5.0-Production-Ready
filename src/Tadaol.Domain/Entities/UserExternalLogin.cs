using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents an external login for a user (e.g., Google, Facebook, Microsoft)
    /// </summary>
    public class UserExternalLogin
    {
        /// <summary>
        /// The primary key for the user external login
        /// </summary>
        public string LoginProvider { get; set; } = string.Empty;

        /// <summary>
        /// The provider key for the user external login
        /// </summary>
        public string ProviderKey { get; set; } = string.Empty;

        /// <summary>
        /// The display name for the external login provider
        /// </summary>
        public string? ProviderDisplayName { get; set; }

        /// <summary>
        /// The user ID for this external login
        /// </summary>
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// Navigation property to the user
        /// </summary>
        public virtual User User { get; set; } = null!;
    }
}
