using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// Represents a trading account in multi-tenant system
    /// Each account belongs to a user and tenant
    /// </summary>
    public class Account
    {
        public Guid Id { get; set; }
        
        /// <summary>
        /// User who owns this account
        /// </summary>
        public string UserId { get; set; } = string.Empty;
        
        /// <summary>
        /// Tenant this account belongs to
        /// </summary>
        public Guid TenantId { get; set; }
        
        /// <summary>
        /// Account name/alias for identification
        /// </summary>
        public string Name { get; set; } = string.Empty;
        
        /// <summary>
        /// Account type (Live, Demo, Paper)
        /// </summary>
        public AccountType AccountType { get; set; } = AccountType.Live;
        
        /// <summary>
        /// Account balance
        /// </summary>
        public decimal Balance { get; set; } = 0;
        
        /// <summary>
        /// Account currency
        /// </summary>
        public string Currency { get; set; } = "USD";
        
        /// <summary>
        /// Whether AI consent is enabled for this account
        /// </summary>
        public bool AiConsent { get; set; } = false;
        
        /// <summary>
        /// Whether account is active
        /// </summary>
        public bool IsActive { get; set; } = true;
        
        /// <summary>
        /// Maximum daily loss limit
        /// </summary>
        public decimal DailyLossLimit { get; set; } = 1000m;
        
        /// <summary>
        /// Maximum position size limit
        /// </summary>
        public decimal MaxPositionSize { get; set; } = 10000m;
        
        /// <summary>
        /// Maximum number of open positions
        /// </summary>
        public int MaxOpenPositions { get; set; } = 10;
        
        /// <summary>
        /// Risk level (Conservative, Moderate, Aggressive)
        /// </summary>
        public RiskLevel RiskLevel { get; set; } = RiskLevel.Moderate;
        
        /// <summary>
        /// Foreign key to TradingLevel
        /// </summary>
        public Guid? TradingLevelId { get; set; }
        
        /// <summary>
        /// Account settings as JSON
        /// </summary>
        public string? SettingsJson { get; set; }
        
        /// <summary>
        /// Account metadata as JSON
        /// </summary>
        public string? MetadataJson { get; set; }
        
        /// <summary>
        /// When account was created
        /// </summary>
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When account was last updated
        /// </summary>
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When account was last traded
        /// </summary>
        public DateTime? LastTradeAt { get; set; }
        
        /// <summary>
        /// Total profit/loss for the account
        /// </summary>
        public decimal TotalProfitLoss { get; set; } = 0;
        
        /// <summary>
        /// Total trades executed
        /// </summary>
        public int TotalTrades { get; set; } = 0;
        
        /// <summary>
        /// Winning trades percentage
        /// </summary>
        public decimal WinRate { get; set; } = 0;
        
        /// <summary>
        /// Account notes
        /// </summary>
        public string? Notes { get; set; }
        
        /// <summary>
        /// Binance API Key for this account
        /// </summary>
        public string? BinanceApiKey { get; set; }
        
        /// <summary>
        /// Binance API Secret for this account (encrypted)
        /// </summary>
        public string? BinanceApiSecret { get; set; }
        
        /// <summary>
        /// Whether this account uses testnet
        /// </summary>
        public bool UseTestnet { get; set; } = true;
        
        /// <summary>
        /// Exchange API URL (can be customized)
        /// </summary>
        public string? ExchangeApiUrl { get; set; }
        
        /// <summary>
        /// WebSocket URL for real-time data
        /// </summary>
        public string? WebSocketUrl { get; set; }
        
        /// <summary>
        /// Account-specific settings as JSON
        /// </summary>
        public string? AccountSettingsJson { get; set; }
        
        /// <summary>
        /// Trading configuration as JSON
        /// </summary>
        public string? TradingConfigJson { get; set; }
        
        /// <summary>
        /// Risk management settings as JSON
        /// </summary>
        public string? RiskSettingsJson { get; set; }
        
        /// <summary>
        /// Notification preferences as JSON
        /// </summary>
        public string? NotificationPrefsJson { get; set; }
        
        /// <summary>
        /// Whether account settings are overridden by user
        /// </summary>
        public bool IsSettingsOverridden { get; set; } = false;
        
        /// <summary>
        /// When settings override was requested
        /// </summary>
        public DateTime? SettingsOverrideRequestedAt { get; set; }
        
        /// <summary>
        /// When settings override was approved
        /// </summary>
        public DateTime? SettingsOverrideApprovedAt { get; set; }
        
        /// <summary>
        /// Admin who approved settings override
        /// </summary>
        public Guid? SettingsOverrideApprovedBy { get; set; }
        
        // Navigation properties
        public virtual User User { get; set; } = null!;
        public virtual Tenant Tenant { get; set; } = null!;
        public virtual TradingLevel? TradingLevel { get; set; }
        public virtual ICollection<Order> Orders { get; set; } = new List<Order>();
        public virtual ICollection<Trade> Trades { get; set; } = new List<Trade>();
        public virtual ICollection<Position> Positions { get; set; } = new List<Position>();
        
        // Parameterless constructor for EF Core
        protected Account() { }
        
        public Account(string userId, Guid tenantId, string name, AccountType accountType = AccountType.Live)
        {
            Id = Guid.NewGuid();
            UserId = userId;
            TenantId = tenantId;
            Name = name;
            AccountType = accountType;
            CreatedAt = DateTime.UtcNow;
            UpdatedAt = DateTime.UtcNow;
            
            // Set defaults based on account type
            SetDefaultsForAccountType(accountType);
        }
        
        private void SetDefaultsForAccountType(AccountType accountType)
        {
            switch (accountType)
            {
                case AccountType.Demo:
                    DailyLossLimit = 100m; // $100
                    MaxPositionSize = 1000m; // $1K
                    MaxOpenPositions = 5;
                    break;
                case AccountType.Paper:
                    DailyLossLimit = 500m; // $500
                    MaxPositionSize = 5000m; // $5K
                    MaxOpenPositions = 8;
                    break;
                case AccountType.Live:
                default:
                    DailyLossLimit = 1000m; // $1K
                    MaxPositionSize = 10000m; // $10K
                    MaxOpenPositions = 10;
                    break;
            }
        }
        
        /// <summary>
        /// Deposit funds into account
        /// </summary>
        public void Deposit(decimal amount, string? notes = null)
        {
            if (amount <= 0)
                throw new ArgumentException("Deposit amount must be positive", nameof(amount));
                
            Balance += amount;
            UpdatedAt = DateTime.UtcNow;
            
            if (!string.IsNullOrEmpty(notes))
                Notes = $"Deposit: {amount:C2} - {notes}";
        }
        
        /// <summary>
        /// Withdraw funds from account
        /// </summary>
        public void Withdraw(decimal amount, string? notes = null)
        {
            if (amount <= 0)
                throw new ArgumentException("Withdrawal amount must be positive", nameof(amount));
                
            if (Balance < amount)
                throw new InvalidOperationException("Insufficient funds");
                
            Balance -= amount;
            UpdatedAt = DateTime.UtcNow;
            
            if (!string.IsNullOrEmpty(notes))
                Notes = $"Withdrawal: {amount:C2} - {notes}";
        }
        
        /// <summary>
        /// Check if account has sufficient funds
        /// </summary>
        public bool CanWithdraw(decimal amount)
        {
            return Balance >= amount && amount > 0 && IsActive;
        }
        
        /// <summary>
        /// Check if account can place order
        /// </summary>
        public bool CanPlaceOrder(decimal orderValue)
        {
            return Balance >= orderValue && IsActive;
        }
        
        /// <summary>
        /// Check if account can open new position
        /// </summary>
        public bool CanOpenPosition(decimal positionValue, int currentOpenPositions)
        {
            return IsActive && 
                   currentOpenPositions < MaxOpenPositions && 
                   positionValue <= MaxPositionSize;
        }
        
        /// <summary>
        /// Update account statistics after trade
        /// </summary>
        public void UpdateTradeStats(decimal profitLoss)
        {
            TotalProfitLoss += profitLoss;
            TotalTrades++;
            
            // Calculate win rate (simplified - would need more complex logic in real system)
            if (TotalTrades > 0)
            {
                // This is a simplified calculation
                WinRate = TotalProfitLoss > 0 ? (decimal)(TotalTrades * 0.6m / TotalTrades * 100m) : 0;
            }
            
            LastTradeAt = DateTime.UtcNow;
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
        /// Deactivate account
        /// </summary>
        public void Deactivate(string? reason = null)
        {
            IsActive = false;
            UpdatedAt = DateTime.UtcNow;
            
            if (!string.IsNullOrEmpty(reason))
                Notes = $"Account deactivated: {reason}";
        }
        
        /// <summary>
        /// Activate account
        /// </summary>
        public void Activate()
        {
            IsActive = true;
            UpdatedAt = DateTime.UtcNow;
            Notes = "Account activated";
        }
        
        /// <summary>
        /// Update risk settings
        /// </summary>
        public void UpdateRiskSettings(RiskLevel riskLevel, decimal? dailyLossLimit = null, 
            decimal? maxPositionSize = null, int? maxOpenPositions = null)
        {
            RiskLevel = riskLevel;
            
            // Update limits based on risk level
            switch (riskLevel)
            {
                case RiskLevel.Conservative:
                    DailyLossLimit = dailyLossLimit ?? 500m;
                    MaxPositionSize = maxPositionSize ?? 5000m;
                    MaxOpenPositions = maxOpenPositions ?? 5;
                    break;
                case RiskLevel.Moderate:
                    DailyLossLimit = dailyLossLimit ?? 1000m;
                    MaxPositionSize = maxPositionSize ?? 10000m;
                    MaxOpenPositions = maxOpenPositions ?? 10;
                    break;
                case RiskLevel.Aggressive:
                    DailyLossLimit = dailyLossLimit ?? 2000m;
                    MaxPositionSize = maxPositionSize ?? 20000m;
                    MaxOpenPositions = maxOpenPositions ?? 20;
                    break;
            }
            
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get account settings as dictionary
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
        /// Update account settings
        /// </summary>
        public void UpdateSettings(Dictionary<string, object> settings)
        {
            SettingsJson = System.Text.Json.JsonSerializer.Serialize(settings);
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get account metadata as dictionary
        /// </summary>
        public Dictionary<string, object> GetMetadata()
        {
            if (string.IsNullOrEmpty(MetadataJson))
                return new Dictionary<string, object>();
                
            try
            {
                return System.Text.Json.JsonSerializer.Deserialize<Dictionary<string, object>>(MetadataJson) 
                       ?? new Dictionary<string, object>();
            }
            catch
            {
                return new Dictionary<string, object>();
            }
        }
        
        /// <summary>
        /// Update account metadata
        /// </summary>
        public void UpdateMetadata(Dictionary<string, object> metadata)
        {
            MetadataJson = System.Text.Json.JsonSerializer.Serialize(metadata);
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Check if account is within daily loss limit
        /// </summary>
        public bool IsWithinDailyLossLimit(decimal currentDailyLoss)
        {
            return currentDailyLoss <= DailyLossLimit;
        }
        
        /// <summary>
        /// Get account summary
        /// </summary>
        public AccountSummary GetSummary()
        {
            return new AccountSummary
            {
                Id = Id,
                Name = Name,
                Balance = Balance,
                Currency = Currency,
                AccountType = AccountType,
                IsActive = IsActive,
                TotalProfitLoss = TotalProfitLoss,
                TotalTrades = TotalTrades,
                WinRate = WinRate,
                LastTradeAt = LastTradeAt,
                RiskLevel = RiskLevel,
                MaxPositionSize = MaxPositionSize,
                MaxOpenPositions = MaxOpenPositions
            };
        }
    }
    
    /// <summary>
    /// Account types
    /// </summary>
    public enum AccountType
    {
        /// <summary>
        /// Real trading account with real money
        /// </summary>
        Live = 1,
        
        /// <summary>
        /// Demo account with virtual money
        /// </summary>
        Demo = 2,
        
        /// <summary>
        /// Paper trading account for practice
        /// </summary>
        Paper = 3
    }
    
    /// <summary>
    /// Risk levels for accounts
    /// </summary>
    public enum RiskLevel
    {
        /// <summary>
        /// Conservative risk management
        /// </summary>
        Conservative = 1,
        
        /// <summary>
        /// Moderate risk management
        /// </summary>
        Moderate = 2,
        
        /// <summary>
        /// Aggressive risk management
        /// </summary>
        Aggressive = 3
    }
    
    /// <summary>
    /// Account summary for display
    /// </summary>
    public class AccountSummary
    {
        public Guid Id { get; set; }
        public string Name { get; set; } = string.Empty;
        public decimal Balance { get; set; }
        public string Currency { get; set; } = string.Empty;
        public AccountType AccountType { get; set; }
        public bool IsActive { get; set; }
        public decimal TotalProfitLoss { get; set; }
        public int TotalTrades { get; set; }
        public decimal WinRate { get; set; }
        public DateTime? LastTradeAt { get; set; }
        public RiskLevel RiskLevel { get; set; }
        public decimal MaxPositionSize { get; set; }
        public int MaxOpenPositions { get; set; }
    }
}
