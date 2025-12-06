using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a login for a user (e.g., external provider login)
    /// </summary>
    public class UserLogin
    {
        /// <summary>
        /// The user ID for this login
        /// </summary>
        [Required]
        public string UserId { get; set; } = string.Empty;

        /// <summary>
        /// The login provider for this login
        /// </summary>
        [Required]
        [MaxLength(128)]
        public string LoginProvider { get; set; } = string.Empty;

        /// <summary>
        /// The provider key for this login
        /// </summary>
        [Required]
        [MaxLength(128)]
        public string ProviderKey { get; set; } = string.Empty;

        /// <summary>
        /// The display name for the provider
        /// </summary>
        [MaxLength(256)]
        public string? ProviderDisplayName { get; set; }

        /// <summary>
        /// Navigation property to user
        /// </summary>
        public virtual User User { get; set; } = null!;
    }
}
