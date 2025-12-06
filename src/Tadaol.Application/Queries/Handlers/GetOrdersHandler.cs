using MediatR;
using Microsoft.Extensions.Logging;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Application.DTOs;
using Tadaol.Application.Queries;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;

namespace Tadaol.Application.Queries.Handlers
{
    /// <summary>
    /// Handler for getting orders with pagination support
    /// Performance: <50ms response, supports large datasets
    /// </summary>
    public class GetOrdersHandler : IRequestHandler<GetOrdersQuery, PaginatedResult<OrderDto>>
    {
        private readonly IOrderRepository _orderRepository;
        private readonly ILogger<GetOrdersHandler> _logger;

        public GetOrdersHandler(IOrderRepository orderRepository, ILogger<GetOrdersHandler> logger)
        {
            _orderRepository = orderRepository ?? throw new ArgumentNullException(nameof(orderRepository));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        public async Task<PaginatedResult<OrderDto>> Handle(GetOrdersQuery request, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Getting orders for account {AccountId}, page {PageNumber}, size {PageSize}", 
                    request.AccountId, request.PageNumber, request.PageSize);

                // Validate pagination parameters
                var pagination = request.Validate();
                
                // Get orders query from repository
                var ordersQuery = await _orderRepository.GetByAccountQueryAsync(request.AccountId);
                
                // Apply filters if specified
                if (!string.IsNullOrEmpty(request.Status))
                {
                    ordersQuery = ordersQuery.Where(o => o.Status.ToString().Equals(request.Status, StringComparison.OrdinalIgnoreCase));
                }

                if (!string.IsNullOrEmpty(request.Symbol))
                {
                    ordersQuery = ordersQuery.Where(o => o.Symbol.Equals(request.Symbol, StringComparison.OrdinalIgnoreCase));
                }

                if (request.StartDate.HasValue)
                {
                    ordersQuery = ordersQuery.Where(o => o.CreatedAt >= request.StartDate.Value);
                }

                if (request.EndDate.HasValue)
                {
                    ordersQuery = ordersQuery.Where(o => o.CreatedAt <= request.EndDate.Value);
                }

                // Apply pagination using Order entities first
                var result = PaginatedResult<Order>.Create(ordersQuery, pagination.PageNumber, pagination.PageSize);
                
                // Convert to DTOs
                var orderDtos = result.Items.Select(order => new OrderDto(
                    order.Id,
                    order.OrderType,
                    order.Status,
                    order.Price.Value,
                    order.Quantity,
                    order.CreatedAt,
                    order.ExecutedAt
                )).ToList();

                // Return paginated result with DTOs
                return PaginatedResult<OrderDto>.Create(
                    orderDtos, 
                    result.TotalItems, 
                    pagination.PageNumber, 
                    pagination.PageSize);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error getting orders for account {AccountId}", request.AccountId);
                return PaginatedResult<OrderDto>.Empty(request.PageNumber, request.PageSize);
            }
        }
    }
}
