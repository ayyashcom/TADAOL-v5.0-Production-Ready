using System;
using System.Collections.Generic;
using Tadaol.Domain.Enums;
using Microsoft.AspNetCore.Identity;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a user in multi-tenant system with ASP.NET Core Identity support
    /// Each user belongs to a tenant and can have multiple accounts and roles
    /// </summary>
    public class User : IdentityUser<string>
    {
        /// <summary>
        /// The primary key for user
        /// </summary>
        public new string Id { get; set; } = string.Empty;

        /// <summary>
        /// Tenant this user belongs to
        /// </summary>
        public Guid TenantId { get; set; }
        
        /// <summary>
        /// User email address (unique within tenant)
        /// </summary>
        public new string Email { get; set; } = string.Empty;
        
        /// <summary>
        /// Normalized email address for case-insensitive lookups
        /// </summary>
        public new string NormalizedEmail { get; set; } = string.Empty;
        
        /// <summary>
        /// Hashed password
        /// </summary>
        public new string PasswordHash { get; set; } = string.Empty;
        
        /// <summary>
        /// A random value that must change whenever a user is persisted to be store
        /// </summary>
        public new string? SecurityStamp { get; set; }
        
        /// <summary>
        /// A random value that must change whenever a user credentials are changed
        /// </summary>
        public new string? ConcurrencyStamp { get; set; }
        
        /// <summary>
        /// User first name
        /// </summary>
        public string? FirstName { get; set; }
        
        /// <summary>
        /// User last name
        /// </summary>
        public string? LastName { get; set; }
        
        /// <summary>
        /// User phone number
        /// </summary>
        public new string? PhoneNumber { get; set; }
        
        /// <summary>
        /// Whether phone number is confirmed
        /// </summary>
        public new bool PhoneNumberConfirmed { get; set; } = false;
        
        /// <summary>
        /// Whether user email is confirmed
        /// </summary>
        public new bool EmailConfirmed { get; set; } = false;
        
        /// <summary>
        /// Whether user account is locked out
        /// </summary>
        public new bool LockoutEnabled { get; set; } = true;
        
        /// <summary>
        /// When lockout ends
        /// </summary>
        public new DateTimeOffset? LockoutEnd { get; set; }
        
        /// <summary>
        /// Number of failed login attempts
        /// </summary>
        public new int AccessFailedCount { get; set; } = 0;
        
        /// <summary>
        /// Whether two-factor authentication is enabled
        /// </summary>
        public new bool TwoFactorEnabled { get; set; } = false;
        
        /// <summary>
        /// User's preferred language
        /// </summary>
        public string PreferredLanguage { get; set; } = "en";
        
        /// <summary>
        /// User's timezone
        /// </summary>
        public string? Timezone { get; set; }
        
        /// <summary>
        /// Telegram chat ID for notifications
        /// </summary>
        public string? TelegramChatId { get; set; }
        
        /// <summary>
        /// WhatsApp number for notifications
        /// </summary>
        public string? WhatsAppNumber { get; set; }
        
        /// <summary>
        /// Email for notifications
        /// </summary>
        public string? NotificationEmail { get; set; }
        
        /// <summary>
        /// Preferred notification channels (JSON array)
        /// </summary>
        public string? NotificationChannelsJson { get; set; }
        
        /// <summary>
        /// Whether user has consented to AI processing
        /// </summary>
        public bool AiConsent { get; set; } = false;
        
        /// <summary>
        /// Whether user account is active
        /// </summary>
        public bool IsActive { get; set; } = true;
        
        /// <summary>
        /// When user was created
        /// </summary>
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When user was last updated
        /// </summary>
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When user last logged in
        /// </summary>
        public DateTime? LastLoginAt { get; set; }
        
        /// <summary>
        /// Email verification token
        /// </summary>
        public string? EmailVerificationToken { get; set; }
        
        /// <summary>
        /// Password reset token
        /// </summary>
        public string? PasswordResetToken { get; set; }
        
        /// <summary>
        /// When password reset token expires
        /// </summary>
        public DateTime? PasswordResetTokenExpiresAt { get; set; }
        
        /// <summary>
        /// Whether user has expert mode enabled
        /// </summary>
        public bool IsExpertMode { get; set; } = false;
        
        /// <summary>
        /// When expert mode was requested
        /// </summary>
        public DateTime? ExpertModeRequestedAt { get; set; }
        
        /// <summary>
        /// When expert mode was approved
        /// </summary>
        public DateTime? ExpertModeApprovedAt { get; set; }
        
        /// <summary>
        /// Admin who approved expert mode
        /// </summary>
        public Guid? ExpertModeApprovedBy { get; set; }
        
        /// <summary>
        /// Trading level ID for user
        /// </summary>
        public Guid? TradingLevelId { get; set; }
        
        /// <summary>
        /// User settings as JSON
        /// </summary>
        public string? SettingsJson { get; set; }
        
        /// <summary>
        /// User's username (for Identity)
        /// </summary>
        public new string? UserName { get; set; }
        
        /// <summary>
        /// Normalized username for case-insensitive lookups
        /// </summary>
        public new string? NormalizedUserName { get; set; }
        
        // Navigation properties for ASP.NET Core Identity
        public virtual ICollection<UserClaim> Claims { get; set; } = new List<UserClaim>();
        public virtual ICollection<UserLogin> Logins { get; set; } = new List<UserLogin>();
        public virtual ICollection<UserToken> Tokens { get; set; } = new List<UserToken>();
        public virtual ICollection<UserRole> UserRoles { get; set; } = new List<UserRole>();
        public virtual ICollection<TwoFactorRecoveryCode> RecoveryCodes { get; set; } = new List<TwoFactorRecoveryCode>();
        
        // Original navigation properties
        public virtual Tenant Tenant { get; set; } = null!;
        public virtual ICollection<Account> Accounts { get; set; } = new List<Account>();
        public virtual ICollection<AiAction> AiActions { get; set; } = new List<AiAction>();
        public virtual ICollection<TradeAudit> TradeAudits { get; set; } = new List<TradeAudit>();
        
        // Parameterless constructor for EF Core
        protected User() { }
        
        public User(Guid tenantId, string email, string passwordHash)
        {
            Id = Guid.NewGuid().ToString();
            TenantId = tenantId;
            Email = email;
            NormalizedEmail = email.ToUpperInvariant();
            UserName = email;
            NormalizedUserName = email.ToUpperInvariant();
            PasswordHash = passwordHash;
            SecurityStamp = Guid.NewGuid().ToString();
            ConcurrencyStamp = Guid.NewGuid().ToString();
            CreatedAt = DateTime.UtcNow;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Update user profile information
        /// </summary>
        public void UpdateProfile(string? firstName = null, string? lastName = null, 
            string? phoneNumber = null, string? preferredLanguage = null, string? timezone = null)
        {
            FirstName = firstName;
            LastName = lastName;
            PhoneNumber = phoneNumber;
            PreferredLanguage = preferredLanguage ?? PreferredLanguage;
            Timezone = timezone;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Update user password
        /// </summary>
        public void UpdatePassword(string newPasswordHash)
        {
            PasswordHash = newPasswordHash;
            SecurityStamp = Guid.NewGuid().ToString();
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Grant AI consent
        /// </summary>
        public void GrantAiConsent()
        {
            AiConsent = true;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Revoke AI consent
        /// </summary>
        public void RevokeAiConsent()
        {
            AiConsent = false;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Deactivate user account
        /// </summary>
        public void Deactivate()
        {
            IsActive = false;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Activate user account
        /// </summary>
        public void Activate()
        {
            IsActive = true;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Update last login time
        /// </summary>
        public void UpdateLastLogin()
        {
            LastLoginAt = DateTime.UtcNow;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get user's full name
        /// </summary>
        public string GetFullName()
        {
            if (!string.IsNullOrEmpty(FirstName) && !string.IsNullOrEmpty(LastName))
                return $"{FirstName} {LastName}";
            if (!string.IsNullOrEmpty(FirstName))
                return FirstName;
            return Email;
        }
        
        /// <summary>
        /// Get user display name
        /// </summary>
        public string GetDisplayName()
        {
            var fullName = GetFullName();
            return fullName != Email ? fullName : Email.Split('@')[0];
        }
        
        /// <summary>
        /// Check if user can create more accounts based on tenant limits
        /// </summary>
        public bool CanCreateAccount(int currentAccountCount, int maxAccountsPerUser)
        {
            return currentAccountCount < maxAccountsPerUser && IsActive;
        }
        
        /// <summary>
        /// Check if user has trader privileges
        /// </summary>
        public bool IsTrader()
        {
            if (!IsActive) return false;
            
            // Check through UserRoles collection
            foreach (var userRole in UserRoles)
            {
                if (userRole.Role.Name.Contains("Trader") || userRole.Role.Name.Contains("Admin"))
                    return true;
            }
            return false;
        }
        
        /// <summary>
        /// Check if user has admin privileges
        /// </summary>
        public bool IsAdmin()
        {
            if (!IsActive) return false;
            
            // Check through UserRoles collection
            foreach (var userRole in UserRoles)
            {
                if (userRole.Role.Name.Contains("Admin"))
                    return true;
            }
            return false;
        }
        
        /// <summary>
        /// Check if user can manage other users
        /// </summary>
        public bool CanManageUsers()
        {
            return IsAdmin();
        }
        
        /// <summary>
        /// Set email verification token
        /// </summary>
        public void SetEmailVerificationToken(string token)
        {
            EmailVerificationToken = token;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Verify email
        /// </summary>
        public bool VerifyEmail(string token)
        {
            if (EmailVerificationToken == token)
            {
                EmailConfirmed = true;
                EmailVerificationToken = null;
                UpdatedAt = DateTime.UtcNow;
                return true;
            }
            return false;
        }
        
        /// <summary>
        /// Set password reset token
        /// </summary>
        public void SetPasswordResetToken(string token, DateTime expiresAt)
        {
            PasswordResetToken = token;
            PasswordResetTokenExpiresAt = expiresAt;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Check and consume password reset token
        /// </summary>
        public bool IsValidPasswordResetToken(string token)
        {
            if (PasswordResetToken == token && 
                PasswordResetTokenExpiresAt.HasValue && 
                PasswordResetTokenExpiresAt.Value > DateTime.UtcNow)
            {
                ClearPasswordResetToken();
                return true;
            }
            return false;
        }
        
        /// <summary>
        /// Clear password reset token
        /// </summary>
        public void ClearPasswordResetToken()
        {
            PasswordResetToken = null;
            PasswordResetTokenExpiresAt = null;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get user settings as dictionary
        /// </summary>
        public Dictionary<string, object> GetSettings()
        {
            if (string.IsNullOrEmpty(SettingsJson))
                return new Dictionary<string, object>();
                
            try
            {
                return System.Text.Json.JsonSerializer.Deserialize<Dictionary<string, object>>(SettingsJson) 
                       ?? new Dictionary<string, object>();
            }
            catch
            {
                return new Dictionary<string, object>();
            }
        }
        
        /// <summary>
        /// Update user settings
        /// </summary>
        public void UpdateSettings(Dictionary<string, object> settings)
        {
            SettingsJson = System.Text.Json.JsonSerializer.Serialize(settings);
            UpdatedAt = DateTime.UtcNow;
        }
    }
}
