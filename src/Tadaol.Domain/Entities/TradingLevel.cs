namespace Tadaol.Domain.Entities
{
    public class TradingLevel
    {
        public Guid Id { get; set; }
        public string LevelName { get; set; } = string.Empty;
        public int LevelNumber { get; set; }
        public decimal MinimumPositionSize { get; set; }
        public decimal MaximumPositionSize { get; set; }
        public decimal MaximumLeverage { get; set; }
        public decimal RiskPercentage { get; set; } = 10m; // Default 10% risk
        public string RiskLevel { get; set; } = string.Empty;
        
        // Added missing properties
        public string LevelDescription { get; set; } = string.Empty;
        public string FiltersJson { get; set; } = "{}";
        public bool IsActive { get; set; } = true;
        
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
    }
}
