using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a two-factor authentication recovery code for a user
    /// </summary>
    public class TwoFactorRecoveryCode
    {
        /// <summary>
        /// The primary key for recovery code
        /// </summary>
        public int Id { get; set; }

        /// <summary>
        /// The user ID for this recovery code
        /// </summary>
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// The recovery code value
        /// </summary>
        public string? Code { get; set; }

        /// <summary>
        /// Indicates if this recovery code has been redeemed
        /// </summary>
        public bool Redeemed { get; set; }

        /// <summary>
        /// Navigation property to user
        /// </summary>
        public virtual User User { get; set; } = null!;
    }
}
