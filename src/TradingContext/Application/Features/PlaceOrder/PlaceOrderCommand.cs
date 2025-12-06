using MediatR;
using SharedKernel.ValueObjects;

namespace TradingContext.Application.Features.PlaceOrder;

public record PlaceOrderCommand : IRequest<PlaceOrderResponse>
{
    public Guid AccountId { get; init; }
    public string Symbol { get; init; } = string.Empty;
    public OrderSide Side { get; init; }
    public OrderType Type { get; init; }
    public Money Quantity { get; init; } = null!;
    public Money? Price { get; init; }
    public Guid? UserId { get; init; }
}
