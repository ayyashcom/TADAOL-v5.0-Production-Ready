using System;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a tenant in the multi-tenant system
    /// Each tenant can have multiple users and accounts
    /// </summary>
    public class Tenant
    {
        public Guid Id { get; set; }
        
        /// <summary>
        /// Unique identifier for the tenant
        /// </summary>
        public string Identifier { get; set; } = string.Empty;
        
        /// <summary>
        /// Tenant name for display purposes
        /// </summary>
        public string Name { get; set; } = string.Empty;
        
        /// <summary>
        /// Tenant description
        /// </summary>
        public string? Description { get; set; }
        
        /// <summary>
        /// Maximum number of users allowed for this tenant
        /// </summary>
        public int MaxUsers { get; set; } = 100;
        
        /// <summary>
        /// Maximum number of accounts allowed per user
        /// </summary>
        public int MaxAccountsPerUser { get; set; } = 2;
        
        /// <summary>
        /// Maximum total account balance across all users
        /// </summary>
        public decimal MaxTotalBalance { get; set; } = 1000000m;
        
        /// <summary>
        /// Whether this tenant is active
        /// </summary>
        public bool IsActive { get; set; } = true;
        
        /// <summary>
        /// Tenant settings as JSON
        /// </summary>
        public string? SettingsJson { get; set; }
        
        /// <summary>
        /// Contact email for tenant administrator
        /// </summary>
        public string? AdminEmail { get; set; }
        
        /// <summary>
        /// Contact phone for tenant administrator
        /// </summary>
        public string? AdminPhone { get; set; }
        
        /// <summary>
        /// Subscription plan type
        /// </summary>
        public SubscriptionPlan SubscriptionPlan { get; set; } = SubscriptionPlan.Basic;
        
        /// <summary>
        /// When the tenant was created
        /// </summary>
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When the tenant was last updated
        /// </summary>
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When the subscription expires
        /// </summary>
        public DateTime? SubscriptionExpiresAt { get; set; }
        
        // Navigation properties
        public virtual ICollection<User> Users { get; set; } = new List<User>();
        
        // Parameterless constructor for EF Core
        protected Tenant() { }
        
        public Tenant(string identifier, string name, SubscriptionPlan plan = SubscriptionPlan.Basic)
        {
            Id = Guid.NewGuid();
            Identifier = identifier;
            Name = name;
            SubscriptionPlan = plan;
            CreatedAt = DateTime.UtcNow;
            UpdatedAt = DateTime.UtcNow;
            
            // Set defaults based on subscription plan
            SetDefaultsForPlan(plan);
        }
        
        private void SetDefaultsForPlan(SubscriptionPlan plan)
        {
            switch (plan)
            {
                case SubscriptionPlan.Basic:
                    MaxUsers = 10;
                    MaxAccountsPerUser = 2;
                    MaxTotalBalance = 100000m; // $100K
                    break;
                case SubscriptionPlan.Professional:
                    MaxUsers = 50;
                    MaxAccountsPerUser = 3;
                    MaxTotalBalance = 500000m; // $500K
                    break;
                case SubscriptionPlan.Enterprise:
                    MaxUsers = 100;
                    MaxAccountsPerUser = 5;
                    MaxTotalBalance = 2000000m; // $2M
                    break;
            }
        }
        
        /// <summary>
        /// Check if tenant can add more users
        /// </summary>
        public bool CanAddUser(int currentUsers)
        {
            return currentUsers < MaxUsers;
        }
        
        /// <summary>
        /// Check if tenant subscription is active
        /// </summary>
        public bool IsSubscriptionActive()
        {
            return IsActive && (!SubscriptionExpiresAt.HasValue || SubscriptionExpiresAt.Value > DateTime.UtcNow);
        }
        
        /// <summary>
        /// Get tenant settings as dictionary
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
        /// Update tenant settings
        /// </summary>
        public void UpdateSettings(Dictionary<string, object> settings)
        {
            SettingsJson = System.Text.Json.JsonSerializer.Serialize(settings);
            UpdatedAt = DateTime.UtcNow;
        }
    }
    
    /// <summary>
    /// Subscription plans for tenants
    /// </summary>
    public enum SubscriptionPlan
    {
        Basic = 1,
        Professional = 2,
        Enterprise = 3
    }
}
