using System.ComponentModel.DataAnnotations.Schema;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Audit trail for all trading actions in multi-tenant system
    /// Tracks human and AI actions with tamper-proof timestamps
    /// </summary>
    public class TradeAudit
    {
        public Guid Id { get; private set; } = Guid.NewGuid();
        
        /// <summary>
        /// Tenant this audit belongs to
        /// </summary>
        public Guid TenantId { get; private set; }
        
        /// <summary>
        /// Account this audit relates to
        /// </summary>
        public Guid AccountId { get; private set; }
        
        /// <summary>
        /// Trade ID this audit relates to (if applicable)
        /// </summary>
        public Guid? TradeId { get; private set; }
        
        /// <summary>
        /// Order ID this audit relates to (if applicable)
        /// </summary>
        public Guid? OrderId { get; private set; }
        
        /// <summary>
        /// User who performed action
        /// </summary>
        public Guid UserId { get; private set; }
        
        /// <summary>
        /// Action source (AI/Human/System)
        /// </summary>
        public string ActionSource { get; private set; } = string.Empty;
        
        /// <summary>
        /// Type of action performed
        /// </summary>
        public string ActionType { get; private set; } = string.Empty;
        
        /// <summary>
        /// Description of action
        /// </summary>
        public string Description { get; private set; } = string.Empty;
        
        /// <summary>
        /// Amount involved in action (if applicable)
        /// </summary>
        public Money? Amount { get; private set; }
        
        /// <summary>
        /// Decimal amount value for database storage
        /// </summary>
        public decimal? AmountValue { get; private set; }
        
        /// <summary>
        /// Symbol involved (if applicable)
        /// </summary>
        public string? Symbol { get; private set; }
        
        /// <summary>
        /// Reason for action (if applicable)
        /// </summary>
        public string? Reason { get; private set; }
        
        /// <summary>
        /// Details as JSON for additional context
        /// </summary>
        public string? DetailsJson { get; private set; }
        
        /// <summary>
        /// Tamper-proof timestamp
        /// </summary>
        public DateTime Timestamp { get; private set; } = DateTime.UtcNow;
        
        /// <summary>
        /// IP address of user
        /// </summary>
        public string? IpAddress { get; private set; }
        
        /// <summary>
        /// User agent string
        /// </summary>
        public string? UserAgent { get; private set; }
        
        /// <summary>
        /// Whether this audit record is critical
        /// </summary>
        public bool IsCritical { get; private set; } = false;
        
        /// <summary>
        /// Risk score associated with this action
        /// </summary>
        public decimal RiskScore { get; private set; } = 0;
        
        // Parameterless constructor for EF Core
        protected TradeAudit() { }
        
        // Constructor for trade-related audit
        public TradeAudit(Guid tenantId, Guid accountId, Guid userId, string actionSource, 
            string actionType, string description, Guid? tradeId = null, Guid? orderId = null,
            Money? amount = null, string? symbol = null, string? reason = null)
        {
            if (tenantId == Guid.Empty)
                throw new ArgumentException("Tenant ID cannot be empty", nameof(tenantId));
            
            if (accountId == Guid.Empty)
                throw new ArgumentException("Account ID cannot be empty", nameof(accountId));
            
            if (userId == Guid.Empty)
                throw new ArgumentException("User ID cannot be empty", nameof(userId));
            
            if (string.IsNullOrWhiteSpace(actionSource))
                throw new ArgumentException("Action source cannot be empty", nameof(actionSource));
            
            if (string.IsNullOrWhiteSpace(actionType))
                throw new ArgumentException("Action type cannot be empty", nameof(actionType));

            TenantId = tenantId;
            AccountId = accountId;
            UserId = userId;
            ActionSource = actionSource;
            ActionType = actionType;
            Description = description;
            TradeId = tradeId;
            OrderId = orderId;
            Amount = amount;
            AmountValue = amount?.Amount; // Set decimal value for database
            Symbol = symbol;
            Reason = reason;
            Timestamp = DateTime.UtcNow;
        }
        
        // Constructor with IP and UserAgent
        public TradeAudit(Guid tenantId, Guid accountId, Guid userId, string actionSource, 
            string actionType, string description, string? ipAddress, string? userAgent,
            Guid? tradeId = null, Guid? orderId = null, Money? amount = null, 
            string? symbol = null, string? reason = null)
            : this(tenantId, accountId, userId, actionSource, actionType, description, 
                tradeId, orderId, amount, symbol, reason)
        {
            IpAddress = ipAddress;
            UserAgent = userAgent;
        }
        
        // Constructor for critical events
        public TradeAudit(Guid tenantId, Guid accountId, Guid userId, string actionSource, 
            string actionType, string description, decimal riskScore, bool isCritical = false,
            string? detailsJson = null)
            : this(tenantId, accountId, userId, actionSource, actionType, description)
        {
            RiskScore = riskScore;
            IsCritical = isCritical;
            DetailsJson = detailsJson;
        }
        
        /// <summary>
        /// Check if action was performed by AI
        /// </summary>
        public bool IsFromAi()
        {
            return ActionSource.Equals(ActionSources.AI, StringComparison.OrdinalIgnoreCase);
        }
        
        /// <summary>
        /// Check if action was performed by Human
        /// </summary>
        public bool IsFromHuman()
        {
            return ActionSource.Equals(ActionSources.Human, StringComparison.OrdinalIgnoreCase);
        }
        
        /// <summary>
        /// Check if action was performed by System
        /// </summary>
        public bool IsFromSystem()
        {
            return ActionSource.Equals(ActionSources.System, StringComparison.OrdinalIgnoreCase);
        }
        
        /// <summary>
        /// Get audit summary
        /// </summary>
        public AuditSummary GetSummary()
        {
            return new AuditSummary
            {
                Id = Id,
                Timestamp = Timestamp,
                ActionSource = ActionSource,
                ActionType = ActionType,
                Description = Description,
                IsCritical = IsCritical,
                RiskScore = RiskScore,
                HasAmount = Amount != null,
                Symbol = Symbol
            };
        }
    }
    
    /// <summary>
    /// Action sources for audit tracking
    /// </summary>
    public static class ActionSources
    {
        public const string AI = "AI";
        public const string Human = "Human";
        public const string System = "System";
    }
    
    /// <summary>
    /// Common action types for audit tracking
    /// </summary>
    public static class ActionTypes
    {
        // Order actions
        public const string OrderCreated = "OrderCreated";
        public const string OrderModified = "OrderModified";
        public const string OrderCancelled = "OrderCancelled";
        public const string OrderExecuted = "OrderExecuted";
        
        // Trade actions
        public const string TradeOpened = "TradeOpened";
        public const string TradeClosed = "TradeClosed";
        public const string TradeModified = "TradeModified";
        
        // Account actions
        public const string AccountCreated = "AccountCreated";
        public const string AccountModified = "AccountModified";
        public const string AccountDeactivated = "AccountDeactivated";
        public const string FundsWithdrawn = "FundsWithdrawn";
        public const string FundsDeposited = "FundsDeposited";
        
        // User actions
        public const string UserLoggedIn = "UserLoggedIn";
        public const string UserLoggedOut = "UserLoggedOut";
        public const string PasswordChanged = "PasswordChanged";
        public const string ProfileUpdated = "ProfileUpdated";
        
        // AI actions
        public const string AiSignalGenerated = "AiSignalGenerated";
        public const string AiActionExecuted = "AiActionExecuted";
        public const string AiConsentGranted = "AiConsentGranted";
        public const string AiConsentRevoked = "AiConsentRevoked";
        
        // Security actions
        public const string SuspiciousActivity = "SuspiciousActivity";
        public const string SecurityAlert = "SecurityAlert";
        public const string RiskLimitBreached = "RiskLimitBreached";
        
        // System actions
        public const string SystemBackup = "SystemBackup";
        public const string SystemMaintenance = "SystemMaintenance";
        public const string DataExported = "DataExported";
    }
    
    /// <summary>
    /// Summary of audit record for display
    /// </summary>
    public class AuditSummary
    {
        public Guid Id { get; set; }
        public DateTime Timestamp { get; set; }
        public string ActionSource { get; set; } = string.Empty;
        public string ActionType { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public bool IsCritical { get; set; }
        public decimal RiskScore { get; set; }
        public bool HasAmount { get; set; }
        public string? Symbol { get; set; }
    }
}
