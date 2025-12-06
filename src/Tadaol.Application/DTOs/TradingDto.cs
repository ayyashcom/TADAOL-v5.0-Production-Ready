using System.ComponentModel.DataAnnotations;

namespace Tadaol.Application.DTOs
{
    public class PositionDto
    {
        [Required]
        public string Id { get; set; }

        [Required]
        public string Symbol { get; set; }

        [Required]
        public string Side { get; set; }

        [Required]
        public decimal Size { get; set; }

        [Required]
        public decimal EntryPrice { get; set; }

        [Required]
        public decimal CurrentPrice { get; set; }

        public decimal UnrealizedPnL { get; set; }

        public decimal RealizedPnL { get; set; }

        public DateTime OpenedAt { get; set; }

        public DateTime? ClosedAt { get; set; }
    }

    public class PortfolioDto
    {
        [Required]
        public decimal TotalValue { get; set; }

        [Required]
        public decimal AvailableBalance { get; set; }

        public decimal TotalPnL { get; set; }

        public decimal TotalProfitLoss { get; set; }

        public List<PositionDto> Positions { get; set; } = new();
    }

    public class CreateOrderRequestDto
    {
        [Required(ErrorMessage = "AccountId is required")]
        public Guid AccountId { get; set; }

        [Required(ErrorMessage = "Symbol is required")]
        public string Symbol { get; set; } = string.Empty;

        [Required(ErrorMessage = "Side is required")]
        [RegularExpression("^(BUY|SELL)$", ErrorMessage = "Side must be BUY or SELL")]
        public string Side { get; set; } = "BUY";

        [Required(ErrorMessage = "Quantity is required")]
        [Range(0.001, 1000000, ErrorMessage = "Quantity must be between 0.001 and 1000000")]
        public decimal Quantity { get; set; }

        [Required(ErrorMessage = "Order type is required")]
        [RegularExpression("^(MARKET|LIMIT|STOP_LOSS)$", ErrorMessage = "Order type must be MARKET, LIMIT, or STOP_LOSS")]
        public string OrderType { get; set; } = "MARKET";

        [Required(ErrorMessage = "Price is required for LIMIT orders")]
        [Range(0.001, double.MaxValue, ErrorMessage = "Price must be greater than 0")]
        public decimal? Price { get; set; }

        [Range(0.001, double.MaxValue, ErrorMessage = "Stop loss must be greater than 0")]
        public decimal? StopLoss { get; set; }

        [Range(0.001, double.MaxValue, ErrorMessage = "Take profit must be greater than 0")]
        public decimal? TakeProfit { get; set; }

        public bool RequireApproval { get; set; } = false;

        [StringLength(500, ErrorMessage = "Notes cannot exceed 500 characters")]
        public string? Notes { get; set; }

        [RegularExpression("^(GTC|IOC|FOK)$", ErrorMessage = "Time in force must be GTC, IOC, or FOK")]
        public string? TimeInForce { get; set; } = "GTC";

        public bool ReduceOnly { get; set; } = false;

        public bool ClosePosition { get; set; } = false;

        public string? ClientOrderId { get; set; }

        public List<string>? Tags { get; set; } = new();
    }

    public class EvaluateSignalRequest
    {
        [Required(ErrorMessage = "Symbol is required")]
        [RegularExpression("^[A-Z0-9]{6,12}$", ErrorMessage = "Symbol must be uppercase letters and numbers, 6-12 characters")]
        public string Symbol { get; set; } = string.Empty;

        [Required(ErrorMessage = "Confidence is required")]
        [Range(0.0, 1.0, ErrorMessage = "Confidence must be between 0.0 and 1.0")]
        public double Confidence { get; set; }

        [Range(0.001, double.MaxValue, ErrorMessage = "Price must be greater than 0")]
        public decimal? CurrentPrice { get; set; }

        [Required(ErrorMessage = "Signal type is required")]
        [RegularExpression("^(BUY|SELL|HOLD)$", ErrorMessage = "Signal type must be BUY, SELL, or HOLD")]
        public string SignalType { get; set; } = "BUY";

        [Range(0.001, double.MaxValue, ErrorMessage = "Take profit must be greater than 0")]
        public decimal? SuggestedTakeProfit { get; set; }

        [Range(0.001, double.MaxValue, ErrorMessage = "Stop loss must be greater than 0")]
        public decimal? SuggestedStopLoss { get; set; }

        [StringLength(1000, ErrorMessage = "Analysis cannot exceed 1000 characters")]
        public string? Analysis { get; set; }

        public List<string>? Indicators { get; set; } = new();
    }

    public class ApproveAiActionRequest
    {
        [Required(ErrorMessage = "AI Action ID is required")]
        public Guid AiActionId { get; set; }

        [Required(ErrorMessage = "Approved status is required")]
        public bool Approved { get; set; }

        [Range(0.0, 1.0, ErrorMessage = "Confidence must be between 0.0 and 1.0")]
        public double? Confidence { get; set; }

        [StringLength(500, ErrorMessage = "Notes cannot exceed 500 characters")]
        public string? Notes { get; set; }
    }
}
