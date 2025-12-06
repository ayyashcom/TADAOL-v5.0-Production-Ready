using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a token for a user (e.g., authentication token, refresh token)
    /// </summary>
    public class UserToken
    {
        /// <summary>
        /// The user ID for this token
        /// </summary>
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// The login provider for this token
        /// </summary>
        public string LoginProvider { get; set; } = string.Empty;

        /// <summary>
        /// The name of the token
        /// </summary>
        public string Name { get; set; } = string.Empty;

        /// <summary>
        /// The token value
        /// </summary>
        public string? Value { get; set; }

        /// <summary>
        /// Navigation property to the user
        /// </summary>
        public virtual User User { get; set; } = null!;
    }
}
