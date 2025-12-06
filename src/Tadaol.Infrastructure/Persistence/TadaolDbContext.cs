using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage.ValueConversion;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Interfaces;
using Tadaol.Application.Interfaces;
using Microsoft.EntityFrameworkCore.Diagnostics;

namespace Tadaol.Infrastructure.Persistence
{
    /// <summary>
    /// Entity Framework Core DbContext for TADAOL trading platform
    /// Supports multi-tenant architecture with proper entity configurations
    /// </summary>
    public class TadaolDbContext : DbContext, ITadaolDbContext
    {
        // DbSets for entities
        public DbSet<Tenant> Tenants { get; set; }
        public DbSet<User> Users { get; set; }
        public DbSet<Account> Accounts { get; set; }
        public DbSet<Order> Orders { get; set; }
        public DbSet<Trade> Trades { get; set; }
        public DbSet<Position> Positions { get; set; }
        public DbSet<AiAction> AiActions { get; set; }
        public DbSet<TradeAudit> TradeAudits { get; set; }
        public DbSet<MarketData> MarketData { get; set; }
        public DbSet<SystemDefault> SystemDefaults { get; set; }
        public DbSet<TradingLevel> TradingLevels { get; set; }
        
        // Advanced Trading Settings
        public DbSet<StrategySettings> StrategySettings { get; set; }
        public DbSet<IndicatorSettings> IndicatorSettings { get; set; }
        public DbSet<PairSelectionSettings> PairSelectionSettings { get; set; }
        public DbSet<DataProviderSettings> DataProviderSettings { get; set; }
        public DbSet<NewsDetectorSettings> NewsDetectorSettings { get; set; }
        public DbSet<Strategy> Strategies { get; set; }
        public DbSet<PortfolioStrategy> PortfolioStrategies { get; set; }
        public DbSet<AiModelPerformanceLog> AiModelPerformanceLogs { get; set; }
        
        // ASP.NET Core Identity Entities
        public DbSet<Role> Roles { get; set; }
        public DbSet<UserRole> UserRoles { get; set; }
        public DbSet<RoleClaim> RoleClaims { get; set; }
        public DbSet<UserClaim> UserClaims { get; set; }
        public DbSet<UserLogin> UserLogins { get; set; }
        public DbSet<UserToken> UserTokens { get; set; }
        public DbSet<UserExternalLogin> UserExternalLogins { get; set; }
        public DbSet<TwoFactorRecoveryCode> TwoFactorRecoveryCodes { get; set; }

        public TadaolDbContext(DbContextOptions<TadaolDbContext> options) : base(options)
        {
        }

        protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        {
            // Configure database provider based on environment variables
            if (!optionsBuilder.IsConfigured)
            {
                var conn = Environment.GetEnvironmentVariable("DB_CONNECTION");
                var provider = Environment.GetEnvironmentVariable("DB_PROVIDER") ?? "SqlServer";  // Default to SQL Server
                    
                optionsBuilder.UseSqlServer(conn ?? "Server=localhost\\SQLEXPRESS;Database=tadaol_db;Trusted_Connection=True;MultipleActiveResultSets=true;TrustServerCertificate=true;");
            }
            
            // Configure warnings to suppress pending model changes warning
            optionsBuilder.ConfigureWarnings(warnings => 
                warnings.Ignore(RelationalEventId.PendingModelChangesWarning));
        }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configure Money as keyless entity
            modelBuilder.Entity<Money>().HasNoKey();

            // Configure Tenant entity
            modelBuilder.Entity<Tenant>(entity =>
            {
                entity.HasKey(t => t.Id);
                entity.Property(t => t.Id).ValueGeneratedNever();
                entity.Property(t => t.Identifier).IsRequired().HasMaxLength(100);
                entity.Property(t => t.Name).IsRequired().HasMaxLength(200);
                entity.Property(t => t.Description).HasMaxLength(500);
                entity.Property(t => t.AdminEmail).HasMaxLength(255);
                entity.Property(t => t.AdminPhone).HasMaxLength(50);
                entity.Property(t => t.SettingsJson).HasColumnType("text");
                entity.Property(t => t.SubscriptionPlan).HasConversion<string>();
                entity.Property(t => t.MaxTotalBalance).HasPrecision(18, 8);
                
                // Unique index on identifier
                entity.HasIndex(t => t.Identifier).IsUnique();
                
                // Index on subscription for performance
                entity.HasIndex(t => new { t.SubscriptionPlan, t.IsActive });
            });

            // Configure User entity with multi-tenant support
            modelBuilder.Entity<User>(entity =>
            {
                entity.HasKey(u => u.Id);
                entity.Property(u => u.Id).ValueGeneratedNever();
                entity.Property(u => u.TenantId).IsRequired();
                entity.Property(u => u.Email).IsRequired().HasMaxLength(255);
                entity.Property(u => u.PasswordHash).IsRequired().HasMaxLength(500);
                entity.Property(u => u.FirstName).HasMaxLength(100);
                entity.Property(u => u.LastName).HasMaxLength(100);
                entity.Property(u => u.PhoneNumber).HasMaxLength(50);
                entity.Property(u => u.PreferredLanguage).HasMaxLength(10).HasDefaultValue("en");
                entity.Property(u => u.Timezone).HasMaxLength(50);
                entity.Property(u => u.EmailVerificationToken).HasMaxLength(255);
                entity.Property(u => u.PasswordResetToken).HasMaxLength(255);
                entity.Property(u => u.SettingsJson).HasColumnType("text");
                // entity.Property(u => u.Role).IsRequired().HasMaxLength(50).HasConversion<string>();
                
                // Foreign key to Tenant
                entity.HasOne(u => u.Tenant)
                      .WithMany(t => t.Users)
                      .HasForeignKey(u => u.TenantId)
                      .OnDelete(DeleteBehavior.Restrict);
                
                // Unique index on email within tenant
                entity.HasIndex(u => new { u.TenantId, u.Email }).IsUnique();
                
                // Index for performance
                // entity.HasIndex(u => new { u.TenantId, u.IsActive, u.Role });
            });

            // Configure Account entity
            modelBuilder.Entity<Account>(entity =>
            {
                entity.HasKey(a => a.Id);
                entity.Property(a => a.Id).ValueGeneratedNever();
                entity.Property(a => a.UserId).IsRequired();
                entity.Property(a => a.TenantId).IsRequired();
                entity.Property(a => a.Name).IsRequired().HasMaxLength(200);
                entity.Property(a => a.Currency).HasMaxLength(10).HasDefaultValue("USD");
                entity.Property(a => a.Notes).HasMaxLength(1000);
                entity.Property(a => a.SettingsJson).HasColumnType("text");
                entity.Property(a => a.MetadataJson).HasColumnType("text");
                entity.Property(a => a.AccountType).HasConversion<string>();
                entity.Property(a => a.RiskLevel).HasConversion<string>();
                
                // Configure decimal properties with precision for SQL Server
                entity.Property(a => a.Balance)
                      .HasPrecision(18, 8);
                
                entity.Property(a => a.DailyLossLimit)
                      .HasPrecision(18, 8);
                
                entity.Property(a => a.TotalProfitLoss)
                      .HasPrecision(18, 8);
                
                entity.Property(a => a.WinRate)
                      .HasPrecision(5, 4);
                
                entity.Property(a => a.MaxPositionSize)
                      .HasPrecision(18, 8);
                
                // Foreign keys
                entity.HasOne(a => a.User)
                      .WithMany(u => u.Accounts)
                      .HasForeignKey(a => a.UserId)
                      .OnDelete(DeleteBehavior.Restrict);
                      
                entity.HasOne(a => a.Tenant)
                      .WithMany()
                      .HasForeignKey(a => a.TenantId)
                      .OnDelete(DeleteBehavior.Restrict);
                
                // Unique index on account name within user
                entity.HasIndex(a => new { a.UserId, a.Name }).IsUnique();
                
                // Indexes for performance
                entity.HasIndex(a => new { a.TenantId, a.IsActive, a.AccountType });
                entity.HasIndex(a => a.Currency);
                entity.HasIndex(a => a.LastTradeAt);
            });

            // Configure Order entity
            modelBuilder.Entity<Order>(entity =>
            {
                entity.HasKey(o => o.Id);
                entity.Property(o => o.Id).ValueGeneratedNever();
                entity.Property(o => o.AccountId).IsRequired();
                entity.Property(o => o.OrderType).HasConversion<string>();
                entity.Property(o => o.Status).HasConversion<string>();
                
                // Configure Price value object
                entity.Property(o => o.Price)
                      .HasConversion(
                          price => price.Value,
                          amount => Price.FromDecimal(amount))
                      .HasPrecision(18, 8);
                
                entity.Property(o => o.Quantity)
                      .HasPrecision(18, 8);
                
                // Foreign key to Account
                entity.HasOne<Account>()
                      .WithMany(a => a.Orders)
                      .HasForeignKey(o => o.AccountId)
                      .OnDelete(DeleteBehavior.Restrict);
                
                // Indexes for performance
                entity.HasIndex(o => o.AccountId);
                entity.HasIndex(o => o.CreatedAt);
                entity.HasIndex(o => new { o.AccountId, o.Status, o.CreatedAt });
            });

            // Configure other entities with minimal mapping
            modelBuilder.Entity<Trade>(entity =>
            {
                entity.HasKey(t => t.Id);
                entity.Property(t => t.Id).ValueGeneratedNever();
                entity.Property(t => t.OrderId).IsRequired();
                entity.Property(t => t.Type).HasConversion<string>();
                
                entity.Property(t => t.Quantity)
                      .HasPrecision(18, 8);
                entity.Property(t => t.ExecutedPrice)
                      .HasPrecision(18, 8);
                entity.Property(t => t.ExecutedQuantity)
                      .HasPrecision(18, 8);
                entity.Property(t => t.Fee)
                      .HasPrecision(18, 8);
                entity.Property(t => t.RealizedPnL)
                      .HasPrecision(18, 8);
                
                entity.HasIndex(t => t.OrderId);
            });

            modelBuilder.Entity<Position>(entity =>
            {
                entity.HasKey(p => p.Id);
                entity.Property(p => p.Id).ValueGeneratedNever();
                entity.Property(p => p.AccountId).IsRequired();
                entity.Property(p => p.Symbol).IsRequired().HasMaxLength(20);
                entity.Property(p => p.Side).HasConversion<string>();
                entity.Property(p => p.Status).HasConversion<string>();
                
                entity.Property(p => p.Quantity)
                      .HasPrecision(18, 8);
                entity.Property(p => p.EntryPrice)
                      .HasPrecision(18, 8);
                entity.Property(p => p.ExitPrice)
                      .HasPrecision(18, 8);
                
                // Configure Money properties as decimal using correct property names
                entity.Property(p => p.UnrealizedPnLValue)
                      .HasPrecision(18, 8);
                
                entity.Property(p => p.RealizedPnLValue)
                      .HasPrecision(18, 8);
                
                entity.Property(p => p.MarginUsed)
                      .HasPrecision(18, 8);
                
                entity.HasIndex(p => p.AccountId);
                entity.HasIndex(p => new { p.AccountId, p.Symbol, p.Status });
            });

            modelBuilder.Entity<AiAction>(entity =>
            {
                entity.HasKey(a => a.Id);
                entity.Property(a => a.Id).ValueGeneratedNever();
                entity.Property(a => a.AccountId).IsRequired();
                entity.Property(a => a.Symbol).IsRequired().HasMaxLength(20);
                entity.Property(a => a.SignalType).IsRequired().HasMaxLength(50);
                entity.Property(a => a.Status).IsRequired().HasMaxLength(20);
                entity.Property(a => a.ApprovedBy).HasMaxLength(255);
                entity.Property(a => a.Notes).HasMaxLength(1000);
                entity.Property(a => a.Explanation).HasMaxLength(2000);
                entity.Property(a => a.ModelName).HasMaxLength(100);
                
                // Configure decimal properties with precision
                entity.Property(a => a.Confidence).HasPrecision(5, 4);
                entity.Property(a => a.SuggestedPrice).HasPrecision(18, 8);
                entity.Property(a => a.SuggestedQuantity).HasPrecision(18, 8);
                
                // Foreign key - User is optional for AiAction
                entity.HasOne(a => a.User)
                      .WithMany()
                      .HasForeignKey("UserId")
                      .OnDelete(DeleteBehavior.SetNull);
                      
                entity.HasOne<Account>()
                      .WithMany()
                      .HasForeignKey(a => a.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                entity.HasIndex(a => a.AccountId);
                entity.HasIndex(a => new { a.AccountId, a.Status });
                entity.HasIndex(a => a.CreatedAt);
            });

            modelBuilder.Entity<TradeAudit>(entity =>
            {
                entity.HasKey(a => a.Id);
                entity.Property(a => a.Id).ValueGeneratedNever();
                entity.Property(a => a.TenantId).IsRequired();
                entity.Property(a => a.AccountId).IsRequired();
                
                // Configure Money property as decimal using AmountValue
                entity.Property(a => a.AmountValue)
                      .HasPrecision(18, 8);
                
                entity.Property(a => a.RiskScore)
                      .HasPrecision(5, 4);
                
                // Ignore Money property to avoid mapping issues
                entity.Ignore(a => a.Amount);
                
                entity.HasIndex(a => a.TenantId);
                entity.HasIndex(a => a.AccountId);
                entity.HasIndex(a => a.Timestamp);
            });

            modelBuilder.Entity<MarketData>(entity =>
            {
                entity.HasKey(m => m.Id);
                entity.Property(m => m.Symbol).IsRequired().HasMaxLength(20);
                entity.Property(m => m.Timeframe).IsRequired().HasMaxLength(20);
                entity.Property(m => m.Source).IsRequired().HasMaxLength(50);
                
                entity.Property(m => m.Open)
                      .HasPrecision(18, 8);
                entity.Property(m => m.High)
                      .HasPrecision(18, 8);
                entity.Property(m => m.Low)
                      .HasPrecision(18, 8);
                entity.Property(m => m.Close)
                      .HasPrecision(18, 8);
                entity.Property(m => m.Volume)
                      .HasPrecision(18, 8);
                entity.Property(m => m.Bid)
                      .HasPrecision(18, 8);
                entity.Property(m => m.Ask)
                      .HasPrecision(18, 8);
                
                entity.HasIndex(m => new { m.Symbol, m.Timestamp });
            });

            // Configure SystemDefault entity
            modelBuilder.Entity<SystemDefault>(entity =>
            {
                entity.HasKey(s => s.Id);
                entity.Property(s => s.Id).ValueGeneratedNever();
                entity.Property(s => s.SettingKey).IsRequired().HasMaxLength(200);
                entity.Property(s => s.SettingValue).IsRequired().HasMaxLength(2000);
                entity.Property(s => s.FallbackValue).HasMaxLength(2000);
                entity.Property(s => s.Description).HasMaxLength(500);
                entity.Property(s => s.SettingType).HasConversion<string>();
                entity.Property(s => s.Category).HasConversion<string>();
                
                // Unique index on setting key
                entity.HasIndex(s => s.SettingKey).IsUnique();
                
                // Indexes for performance
                entity.HasIndex(s => new { s.Category, s.IsCritical });
            });

            // Configure TradingLevel entity
            modelBuilder.Entity<TradingLevel>(entity =>
            {
                entity.HasKey(t => t.Id);
                entity.Property(t => t.Id).ValueGeneratedNever();
                entity.Property(t => t.LevelName).IsRequired().HasMaxLength(100);
                entity.Property(t => t.LevelDescription).HasMaxLength(500);
                entity.Property(t => t.FiltersJson).HasColumnType("text");
                
                entity.Property(t => t.MaximumLeverage)
                      .HasPrecision(18, 8);
                
                entity.Property(t => t.MaximumPositionSize)
                      .HasPrecision(18, 8);
                
                entity.Property(t => t.MinimumPositionSize)
                      .HasPrecision(18, 8);
                
                entity.Property(t => t.RiskPercentage)
                      .HasPrecision(5, 4);
                
                // Unique index on level number
                entity.HasIndex(t => t.LevelNumber).IsUnique();
                
                // Index for performance
                entity.HasIndex(t => t.IsActive);
            });

            // Configure StrategySettings entity
            modelBuilder.Entity<StrategySettings>(entity =>
            {
                entity.HasKey(s => s.Id);
                entity.Property(s => s.Id).ValueGeneratedNever();
                entity.Property(s => s.UserId).IsRequired();
                entity.Property(s => s.AccountId).IsRequired();
                entity.Property(s => s.ClassName).IsRequired().HasMaxLength(100);
                entity.Property(s => s.Name).IsRequired().HasMaxLength(100);
                entity.Property(s => s.Timeframe).IsRequired().HasMaxLength(20);
                
                // Foreign keys
                entity.HasOne(s => s.User)
                      .WithMany()
                      .HasForeignKey(s => s.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(s => s.Account)
                      .WithMany()
                      .HasForeignKey(s => s.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on user-account combination
                entity.HasIndex(s => new { s.UserId, s.AccountId }).IsUnique();
            });

            // Configure IndicatorSettings entity
            modelBuilder.Entity<IndicatorSettings>(entity =>
            {
                entity.HasKey(i => i.Id);
                entity.Property(i => i.Id).ValueGeneratedNever();
                entity.Property(i => i.UserId).IsRequired();
                entity.Property(i => i.AccountId).IsRequired();
                
                // Foreign keys
                entity.HasOne(i => i.User)
                      .WithMany()
                      .HasForeignKey(i => i.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(i => i.Account)
                      .WithMany()
                      .HasForeignKey(i => i.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on user-account combination
                entity.HasIndex(i => new { i.UserId, i.AccountId }).IsUnique();
            });

            // Configure PairSelectionSettings entity
            modelBuilder.Entity<PairSelectionSettings>(entity =>
            {
                entity.HasKey(p => p.Id);
                entity.Property(p => p.Id).ValueGeneratedNever();
                entity.Property(p => p.UserId).IsRequired();
                entity.Property(p => p.AccountId).IsRequired();
                entity.Property(p => p.AnalysisTimeframe).IsRequired().HasMaxLength(20);
                
                entity.Property(p => p.MinAtrPercentage)
                      .HasPrecision(5, 4);
                
                // Ignore list properties temporarily for PostgreSQL compatibility
                entity.Ignore(p => p.ForexUniverse);
                entity.Ignore(p => p.CryptoUniverse);
                
                // Foreign keys
                entity.HasOne(p => p.User)
                      .WithMany()
                      .HasForeignKey(p => p.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(p => p.Account)
                      .WithMany()
                      .HasForeignKey(p => p.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on user-account combination
                entity.HasIndex(p => new { p.UserId, p.AccountId }).IsUnique();
            });

            // Configure DataProviderSettings entity
            modelBuilder.Entity<DataProviderSettings>(entity =>
            {
                entity.HasKey(d => d.Id);
                entity.Property(d => d.Id).ValueGeneratedNever();
                entity.Property(d => d.UserId).IsRequired();
                entity.Property(d => d.AccountId).IsRequired();
                
                // Foreign keys
                entity.HasOne(d => d.User)
                      .WithMany()
                      .HasForeignKey(d => d.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(d => d.Account)
                      .WithMany()
                      .HasForeignKey(d => d.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on user-account combination
                entity.HasIndex(d => new { d.UserId, d.AccountId }).IsUnique();
            });

            // Configure NewsDetectorSettings entity
            modelBuilder.Entity<NewsDetectorSettings>(entity =>
            {
                entity.HasKey(n => n.Id);
                entity.Property(n => n.Id).ValueGeneratedNever();
                entity.Property(n => n.UserId).IsRequired();
                entity.Property(n => n.AccountId).IsRequired();
                
                // Foreign keys
                entity.HasOne(n => n.User)
                      .WithMany()
                      .HasForeignKey(n => n.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(n => n.Account)
                      .WithMany()
                      .HasForeignKey(n => n.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on user-account combination
                entity.HasIndex(n => new { n.UserId, n.AccountId }).IsUnique();
            });

            // Update User entity configuration with new fields
            modelBuilder.Entity<User>(entity =>
            {
                entity.Property(u => u.TelegramChatId).HasMaxLength(100);
                entity.Property(u => u.WhatsAppNumber).HasMaxLength(50);
                entity.Property(u => u.NotificationEmail).HasMaxLength(255);
                entity.Property(u => u.NotificationChannelsJson).HasColumnType("text");
                
                // Foreign key to TradingLevel
                entity.HasOne<TradingLevel>()
                      .WithMany()
                      .HasForeignKey(u => u.TradingLevelId)
                      .OnDelete(DeleteBehavior.SetNull);
            });

            // Configure Strategy entity
            modelBuilder.Entity<Strategy>(entity =>
            {
                entity.HasKey(s => s.Id);
                entity.Property(s => s.Id).ValueGeneratedNever();
                entity.Property(s => s.Name).IsRequired().HasMaxLength(200);
                entity.Property(s => s.Description).HasMaxLength(1000);
                entity.Property(s => s.ClassName).IsRequired().HasMaxLength(200);
                entity.Property(s => s.IsActive).HasDefaultValue(true);
                entity.Property(s => s.CreatedAt).HasDefaultValueSql("GETUTCDATE()");
                entity.Property(s => s.UpdatedAt).HasDefaultValueSql("GETUTCDATE()");
                
                entity.Property(s => s.MaxRiskPerTrade)
                      .HasPrecision(18, 8);
                
                entity.Property(s => s.MinBalance)
                      .HasPrecision(18, 8);
            });

            // Configure PortfolioStrategy entity
            modelBuilder.Entity<PortfolioStrategy>(entity =>
            {
                entity.HasKey(ps => ps.Id);
                entity.Property(ps => ps.Id).ValueGeneratedNever();
                entity.Property(ps => ps.AccountId).IsRequired();
                entity.Property(ps => ps.StrategyId).IsRequired();
                entity.Property(ps => ps.IsActive).HasDefaultValue(true);
                entity.Property(ps => ps.Weight).HasPrecision(18, 8).HasDefaultValue(1m);
                entity.Property(ps => ps.CreatedAt).HasDefaultValueSql("GETUTCDATE()");
                entity.Property(ps => ps.UpdatedAt).HasDefaultValueSql("GETUTCDATE()");
                
                // Foreign keys
                entity.HasOne(ps => ps.Account)
                      .WithMany()
                      .HasForeignKey(ps => ps.AccountId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(ps => ps.Strategy)
                      .WithMany()
                      .HasForeignKey(ps => ps.StrategyId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Unique index on account-strategy combination
                entity.HasIndex(ps => new { ps.AccountId, ps.StrategyId }).IsUnique();
            });

            // Configure AiModelPerformanceLog entity
            modelBuilder.Entity<AiModelPerformanceLog>(entity =>
            {
                entity.HasKey(log => log.Id);
                entity.Property(log => log.Id).ValueGeneratedNever();
                entity.Property(log => log.ModelName).IsRequired().HasMaxLength(100);
                entity.Property(log => log.AiActionId).IsRequired();
                entity.Property(log => log.SignalOutcome).IsRequired();
                entity.Property(log => log.ActualPnL).HasPrecision(18, 8);
                entity.Property(log => log.LoggedAt).HasDefaultValueSql("GETUTCDATE()");
                
                entity.Property(log => log.PredictedConfidence)
                      .HasPrecision(5, 4);
                
                entity.Property(log => log.SignalAccuracy)
                      .HasPrecision(5, 4);
                
                // Foreign key
                entity.HasOne(log => log.AiAction)
                      .WithMany()
                      .HasForeignKey(log => log.AiActionId)
                      .OnDelete(DeleteBehavior.Cascade);
                
                // Indexes for performance
                entity.HasIndex(log => log.ModelName);
                entity.HasIndex(log => log.LoggedAt);
                entity.HasIndex(log => new { log.ModelName, log.LoggedAt });
            });

            // Update Account entity configuration with new fields
            modelBuilder.Entity<Account>(entity =>
            {
                entity.Property(a => a.BinanceApiKey).HasMaxLength(500);
                entity.Property(a => a.BinanceApiSecret).HasMaxLength(500);
                entity.Property(a => a.ExchangeApiUrl).HasMaxLength(500);
                entity.Property(a => a.WebSocketUrl).HasMaxLength(500);
                entity.Property(a => a.AccountSettingsJson).HasColumnType("text");
                entity.Property(a => a.TradingConfigJson).HasColumnType("text");
                entity.Property(a => a.RiskSettingsJson).HasColumnType("text");
                entity.Property(a => a.NotificationPrefsJson).HasColumnType("text");
            });

            // Configure Money entity for SQL Server
            modelBuilder.Entity<Money>(entity =>
            {
                entity.Property(m => m.Amount)
                      .HasPrecision(18, 8);
            });

            // Configure ASP.NET Core Identity Entities
            modelBuilder.Entity<Role>(entity =>
            {
                entity.HasKey(r => r.Id);
                entity.Property(r => r.Id).ValueGeneratedNever();
                entity.Property(r => r.Name).IsRequired().HasMaxLength(256);
                entity.Property(r => r.NormalizedName).IsRequired().HasMaxLength(256);
                entity.Property(r => r.ConcurrencyStamp).IsConcurrencyToken();
                
                entity.HasIndex(r => r.NormalizedName).IsUnique();
            });

            modelBuilder.Entity<UserRole>(entity =>
            {
                entity.HasKey(ur => new { ur.UserId, ur.RoleId });
                
                entity.HasOne(ur => ur.User)
                      .WithMany(u => u.UserRoles)
                      .HasForeignKey(ur => ur.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
                      
                entity.HasOne(ur => ur.Role)
                      .WithMany(r => r.UserRoles)
                      .HasForeignKey(ur => ur.RoleId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<RoleClaim>(entity =>
            {
                entity.HasKey(rc => rc.Id);
                entity.Property(rc => rc.Id).ValueGeneratedNever();
                entity.Property(rc => rc.ClaimType).HasMaxLength(256);
                entity.Property(rc => rc.ClaimValue).HasMaxLength(256);
                
                entity.HasOne(rc => rc.Role)
                      .WithMany(r => r.RoleClaims)
                      .HasForeignKey(rc => rc.RoleId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<UserClaim>(entity =>
            {
                entity.HasKey(uc => uc.Id);
                entity.Property(uc => uc.Id).ValueGeneratedNever();
                entity.Property(uc => uc.ClaimType).HasMaxLength(256);
                entity.Property(uc => uc.ClaimValue).HasMaxLength(256);
                
                entity.HasOne(uc => uc.User)
                      .WithMany()
                      .HasForeignKey(uc => uc.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<UserLogin>(entity =>
            {
                entity.HasKey(ul => new { ul.LoginProvider, ul.ProviderKey });
                
                entity.Property(ul => ul.LoginProvider).HasMaxLength(128);
                entity.Property(ul => ul.ProviderKey).HasMaxLength(128);
                entity.Property(ul => ul.ProviderDisplayName).HasMaxLength(256);
                
                entity.HasOne(ul => ul.User)
                      .WithMany()
                      .HasForeignKey(ul => ul.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<UserToken>(entity =>
            {
                entity.HasKey(ut => new { ut.UserId, ut.LoginProvider, ut.Name });
                
                entity.Property(ut => ut.LoginProvider).HasMaxLength(128);
                entity.Property(ut => ut.Name).HasMaxLength(128);
                
                entity.HasOne(ut => ut.User)
                      .WithMany()
                      .HasForeignKey(ut => ut.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<UserExternalLogin>(entity =>
            {
                entity.HasKey(uel => new { uel.UserId, uel.LoginProvider });
                entity.Property(uel => uel.LoginProvider).IsRequired().HasMaxLength(128);
                entity.Property(uel => uel.ProviderKey).IsRequired().HasMaxLength(256);
                entity.Property(uel => uel.ProviderDisplayName).HasMaxLength(256);
                
                entity.HasOne(uel => uel.User)
                      .WithMany()
                      .HasForeignKey(uel => uel.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
            });

            modelBuilder.Entity<TwoFactorRecoveryCode>(entity =>
            {
                entity.HasKey(tfrc => tfrc.Id);
                entity.Property(tfrc => tfrc.Id).ValueGeneratedNever();
                entity.Property(tfrc => tfrc.Code).IsRequired().HasMaxLength(10);
                
                entity.HasOne(tfrc => tfrc.User)
                      .WithMany()
                      .HasForeignKey(tfrc => tfrc.UserId)
                      .OnDelete(DeleteBehavior.Cascade);
            });
        }
    }
}
