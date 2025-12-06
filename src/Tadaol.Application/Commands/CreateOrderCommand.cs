using MediatR;
using Tadaol.Domain.Enums;

namespace Tadaol.Application.Commands;

public record CreateOrderCommand(
    Guid AccountId, 
    OrderType Type, 
    decimal Price, 
    decimal Quantity,
    string? Symbol = null,
    bool IsAiGenerated = false
) : IRequest<Guid>;
