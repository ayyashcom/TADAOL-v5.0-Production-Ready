using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Entities;

public class Strategy
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public StrategyType Type { get; set; } = StrategyType.Technical;
    public bool IsActive { get; set; } = true;
    public decimal MinBalance { get; set; } = 1000m;
    public decimal MaxRiskPerTrade { get; set; } = 0.02m;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}

public enum StrategyType
{
    Technical = 0,
    Fundamental = 1,
    AI = 2,
    Hybrid = 3
}
