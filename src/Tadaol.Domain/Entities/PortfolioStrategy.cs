namespace Tadaol.Domain.Entities;

public class PortfolioStrategy
{
    public Guid Id { get; set; }
    public Guid AccountId { get; set; }
    public Guid StrategyId { get; set; }
    public bool IsActive { get; set; } = true;
    public decimal Weight { get; set; } = 1m;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    
    // Navigation properties
    public virtual Account Account { get; set; } = null!;
    public virtual Strategy Strategy { get; set; } = null!;
}
