using Tadaol.Domain.Enums;

namespace Tadaol.Application.DTOs;

public record OrderDto(
    Guid Id,
    OrderType Type,
    OrderStatus Status,
    decimal Price,
    decimal Quantity,
    DateTime CreatedAt,
    DateTime? ExecutedAt
);
