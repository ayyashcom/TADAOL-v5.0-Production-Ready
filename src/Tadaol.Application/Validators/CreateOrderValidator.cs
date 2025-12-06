using FluentValidation;
using Tadaol.Application.DTOs;

namespace Tadaol.Application.Validators
{
    public class CreateOrderValidator : AbstractValidator<CreateOrderRequestDto>
    {
        public CreateOrderValidator()
        {
            RuleFor(x => x.AccountId)
                .NotEmpty()
                .WithMessage("AccountId is required")
                .Must(accountId => Guid.TryParse(accountId.ToString(), out _))
                .WithMessage("AccountId must be a valid GUID");

            RuleFor(x => x.Symbol)
                .NotEmpty()
                .WithMessage("Symbol is required")
                .Matches(@"^[A-Z0-9]{6,12}$")
                .WithMessage("Symbol must be uppercase letters and numbers, 6-12 characters")
                .Must(symbol => symbol.EndsWith("USDT") || symbol.EndsWith("BTC") || symbol.EndsWith("ETH"))
                .WithMessage("Symbol must end with USDT, BTC, or ETH");

            RuleFor(x => x.Side)
                .NotEmpty()
                .WithMessage("Side is required")
                .Must(side => side == "BUY" || side == "SELL")
                .WithMessage("Side must be BUY or SELL");

            RuleFor(x => x.Quantity)
                .GreaterThan(0)
                .WithMessage("Quantity must be greater than 0")
                .LessThanOrEqualTo(1000000)
                .WithMessage("Quantity cannot exceed 1000000")
                .PrecisionScale(18, 8, false)
                .WithMessage("Quantity cannot have more than 8 decimal places");

            RuleFor(x => x.OrderType)
                .NotEmpty()
                .WithMessage("OrderType is required")
                .Must(type => type == "MARKET" || type == "LIMIT" || type == "STOP_LOSS")
                .WithMessage("OrderType must be MARKET, LIMIT, or STOP_LOSS");

            When(x => x.OrderType == "LIMIT", () =>
            {
                RuleFor(x => x.Price)
                    .GreaterThan(0)
                    .WithMessage("Price must be greater than 0 for LIMIT orders")
                    .PrecisionScale(18, 8, false)
                    .WithMessage("Price cannot have more than 8 decimal places");
            });

            RuleFor(x => x.StopLoss)
                .GreaterThan(0)
                .When(x => x.StopLoss.HasValue)
                .WithMessage("StopLoss must be greater than 0")
                .PrecisionScale(18, 8, false)
                .When(x => x.StopLoss.HasValue)
                .WithMessage("StopLoss cannot have more than 8 decimal places");

            RuleFor(x => x.TakeProfit)
                .GreaterThan(0)
                .When(x => x.TakeProfit.HasValue)
                .WithMessage("TakeProfit must be greater than 0")
                .PrecisionScale(18, 8, false)
                .When(x => x.TakeProfit.HasValue)
                .WithMessage("TakeProfit cannot have more than 8 decimal places");

            // Enhanced business rules
            When(x => x.StopLoss.HasValue && x.TakeProfit.HasValue, () =>
            {
                RuleFor(x => x)
                    .Must(order => order.StopLoss < order.TakeProfit)
                    .When(order => order.Side == "BUY")
                    .WithMessage("For BUY orders, StopLoss must be less than TakeProfit");
                
                RuleFor(x => x)
                    .Must(order => order.StopLoss > order.TakeProfit)
                    .When(order => order.Side == "SELL")
                    .WithMessage("For SELL orders, StopLoss must be greater than TakeProfit");
            });
        }
    }
}
