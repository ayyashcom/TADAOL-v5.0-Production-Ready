using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a claim associated with a user
    /// </summary>
    public class UserClaim
    {
        /// <summary>
        /// The primary key for user claim
        /// </summary>
        public int Id { get; set; }

        /// <summary>
        /// The user ID for this claim
        /// </summary>
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// The claim type
        /// </summary>
        public string? ClaimType { get; set; }

        /// <summary>
        /// The claim value
        /// </summary>
        public string? ClaimValue { get; set; }

        /// <summary>
        /// Navigation property to user
        /// </summary>
        public virtual User User { get; set; } = null!;
    }
}
