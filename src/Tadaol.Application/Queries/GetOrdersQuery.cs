using MediatR;
using Tadaol.Application.DTOs;
using System;

namespace Tadaol.Application.Queries
{
    /// <summary>
    /// Query for getting orders with pagination and filtering support
    /// Performance: <50ms response with pagination
    /// </summary>
    public record GetOrdersQuery(
        Guid AccountId,
        int PageNumber = 1,
        int PageSize = 10,
        string? Status = null,
        string? Symbol = null,
        DateTime? StartDate = null,
        DateTime? EndDate = null
    ) : IRequest<PaginatedResult<OrderDto>>
    {
        /// <summary>
        /// Validate and normalize pagination parameters
        /// </summary>
        public PaginationRequest Validate() => new PaginationRequest
        {
            PageNumber = Math.Max(1, PageNumber),
            PageSize = Math.Max(1, Math.Min(100, PageSize))
        };
    }
}
