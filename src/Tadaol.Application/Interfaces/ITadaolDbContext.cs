using Microsoft.EntityFrameworkCore;
using Tadaol.Domain.Entities;

namespace Tadaol.Application.Interfaces
{
    public interface ITadaolDbContext
    {
        DbSet<Account> Accounts { get; }
        DbSet<Order> Orders { get; }
        DbSet<Trade> Trades { get; }
        DbSet<Position> Positions { get; }
        DbSet<MarketData> MarketData { get; }
        DbSet<AiAction> AiActions { get; }
        DbSet<Strategy> Strategies { get; }
        DbSet<PortfolioStrategy> PortfolioStrategies { get; }
        DbSet<AiModelPerformanceLog> AiModelPerformanceLogs { get; }
        DbSet<User> Users { get; }
        DbSet<Tenant> Tenants { get; }
        DbSet<TradeAudit> TradeAudits { get; }
        
        Task<int> SaveChangesAsync(CancellationToken cancellationToken = default);
    }
}
