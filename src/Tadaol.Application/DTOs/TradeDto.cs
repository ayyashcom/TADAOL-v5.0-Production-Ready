namespace Tadaol.Application.DTOs;

public record TradeDto(
    Guid Id,
    Guid OrderId,
    decimal ExecutedPrice,
    decimal ExecutedQuantity,
    decimal ProfitLoss,
    DateTime ExecutedAt,
    string Explanation
);
