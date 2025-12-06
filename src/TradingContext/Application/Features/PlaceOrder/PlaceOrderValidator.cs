using FluentValidation;
using SharedKernel.ValueObjects;

namespace TradingContext.Application.Features.PlaceOrder;

public class PlaceOrderValidator : AbstractValidator<PlaceOrderCommand>
{
    public PlaceOrderValidator()
    {
        RuleFor(x => x.AccountId)
            .NotEmpty()
            .WithMessage("Account ID is required");

        RuleFor(x => x.Symbol)
            .NotEmpty()
            .WithMessage("Symbol is required")
            .MaximumLength(20)
            .WithMessage("Symbol cannot exceed 20 characters");

        RuleFor(x => x.Quantity)
            .NotNull()
            .WithMessage("Quantity is required")
            .Must(q => q.Amount > 0)
            .WithMessage("Quantity must be greater than 0");

        RuleFor(x => x.Price)
            .Must(p => p == null || p.Amount > 0)
            .WithMessage("Price must be greater than 0 when specified");

        RuleFor(x => x.Type)
            .IsInEnum()
            .WithMessage("Invalid order type");

        RuleFor(x => x.Side)
            .IsInEnum()
            .WithMessage("Invalid order side");
    }
}
