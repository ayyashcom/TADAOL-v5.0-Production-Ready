namespace Tadaol.Domain.Entities;

public class AiModelPerformanceLog
{
    public Guid Id { get; set; }
    public string ModelName { get; set; } = string.Empty;
    public Guid AiActionId { get; set; }
    public bool SignalOutcome { get; set; }
    public decimal ActualPnL { get; set; }
    public decimal PredictedConfidence { get; set; }
    public decimal SignalAccuracy { get; set; }
    public DateTime LoggedAt { get; set; } = DateTime.UtcNow;
    public DateTime? TradeClosedAt { get; set; }
    public string? Notes { get; set; }
    
    // Navigation properties
    public virtual AiAction AiAction { get; set; } = null!;
}
