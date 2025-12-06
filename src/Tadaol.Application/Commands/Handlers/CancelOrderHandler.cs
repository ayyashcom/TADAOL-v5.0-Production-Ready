using MediatR;
using Microsoft.Extensions.Logging;
using System;
using System.Threading;
using System.Threading.Tasks;
using Tadaol.Application.Commands;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.Events;

namespace Tadaol.Application.Commands.Handlers
{
    /// <summary>
    /// Handler for canceling orders
    /// </summary>
    public class CancelOrderHandler : IRequestHandler<CancelOrderCommand, CancelOrderResult>
    {
        private readonly IOrderRepository _orderRepository;
        private readonly IAccountRepository _accountRepository;
        private readonly IBinanceAdapter _binanceAdapter;
        private readonly IMediator _mediator;
        private readonly ILogger<CancelOrderHandler> _logger;

        public CancelOrderHandler(
            IOrderRepository orderRepository,
            IAccountRepository accountRepository,
            IBinanceAdapter binanceAdapter,
            IMediator mediator,
            ILogger<CancelOrderHandler> logger)
        {
            _orderRepository = orderRepository ?? throw new ArgumentNullException(nameof(orderRepository));
            _accountRepository = accountRepository ?? throw new ArgumentNullException(nameof(accountRepository));
            _binanceAdapter = binanceAdapter ?? throw new ArgumentNullException(nameof(binanceAdapter));
            _mediator = mediator ?? throw new ArgumentNullException(nameof(mediator));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        /// <summary>
        /// Handle cancel order command
        /// </summary>
        public async Task<CancelOrderResult> Handle(CancelOrderCommand request, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Starting order cancellation for OrderId: {OrderId}, UserId: {UserId}", 
                    request.OrderId, request.UserId);

                // Validate order exists and user has permission
                var order = await _orderRepository.GetByIdAsync(request.OrderId);
                if (order == null)
                {
                    _logger.LogWarning("Order {OrderId} not found", request.OrderId);
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        ErrorMessage = "Order not found"
                    };
                }

                // Verify user owns the order
                if (order.UserId != request.UserId)
                {
                    _logger.LogWarning("User {UserId} does not own order {OrderId}", request.UserId, request.OrderId);
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        ErrorMessage = "Access denied - insufficient permissions"
                    };
                }

                // Verify account matches
                if (order.AccountId != request.AccountId)
                {
                    _logger.LogWarning("Order {OrderId} account mismatch. Expected: {ExpectedAccountId}, Actual: {ActualAccountId}", 
                        request.OrderId, request.AccountId, order.AccountId);
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        ErrorMessage = "Account mismatch"
                    };
                }

                // Check if order can be cancelled
                if (!CanCancelOrder(order, request.ForceCancel))
                {
                    _logger.LogWarning("Order {OrderId} cannot be cancelled in current status: {Status}", 
                        request.OrderId, order.Status);
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        Status = order.Status.ToString(),
                        ErrorMessage = $"Order cannot be cancelled in status: {order.Status}"
                    };
                }

                // Get account for API credentials
                var account = await _accountRepository.GetByIdAsync(request.AccountId, cancellationToken);
                if (account == null)
                {
                    _logger.LogError("Account {AccountId} not found for order {OrderId}", request.AccountId, request.OrderId);
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        ErrorMessage = "Account not found"
                    };
                }

                // Attempt to cancel order on exchange
                var cancellationResult = await _binanceAdapter.CancelOrderAsync(
                    order.ExchangeOrderId);

                if (!cancellationResult)
                {
                    _logger.LogError("Failed to cancel order {OrderId} on exchange", 
                        request.OrderId);
                    
                    return new CancelOrderResult
                    {
                        Success = false,
                        OrderId = request.OrderId,
                        ErrorMessage = "Exchange cancellation failed"
                    };
                }

                // Update order status in database
                order.UpdateStatus(OrderStatus.Cancelled);
                order.SetCancellationDetails(request.Reason ?? string.Empty);

                await _orderRepository.UpdateAsync(order);

                // Publish order cancelled event
                await _mediator.Publish(new OrderCancelledEvent
                {
                    OrderId = order.Id,
                    UserId = order.UserId,
                    AccountId = order.AccountId,
                    Symbol = order.Symbol,
                    Side = order.Side,
                    Quantity = order.Quantity,
                    Price = order.Price.Value,
                    ExchangeOrderId = order.ExchangeOrderId,
                    Reason = request.Reason ?? string.Empty,
                    CancelledAt = DateTime.UtcNow
                }, cancellationToken);

                _logger.LogInformation("Successfully cancelled order {OrderId} for symbol {Symbol}", 
                    request.OrderId, order.Symbol);

                return new CancelOrderResult
                {
                    Success = true,
                    OrderId = order.Id,
                    Status = OrderStatus.Cancelled.ToString(),
                    CancelledAt = DateTime.UtcNow,
                    ExchangeOrderId = order.ExchangeOrderId
                };
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error cancelling order {OrderId}", request.OrderId);
                
                return new CancelOrderResult
                {
                    Success = false,
                    OrderId = request.OrderId,
                    ErrorMessage = $"Internal error: {ex.Message}"
                };
            }
        }

        /// <summary>
        /// Check if order can be cancelled
        /// </summary>
        private bool CanCancelOrder(Order order, bool forceCancel)
        {
            // Force cancel allows cancellation of any order
            if (forceCancel)
                return true;

            // Orders that can be cancelled
            return order.Status == OrderStatus.Pending ||
                   order.Status == OrderStatus.Filled ||
                   order.Status == OrderStatus.Rejected;
        }
    }

    /// <summary>
    /// Event for order cancellation
    /// </summary>
    public class OrderCancelledEvent : INotification
    {
        public Guid OrderId { get; set; }
        public Guid UserId { get; set; }
        public Guid AccountId { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public OrderSide Side { get; set; }
        public decimal Quantity { get; set; }
        public decimal Price { get; set; }
        public string ExchangeOrderId { get; set; } = string.Empty;
        public string Reason { get; set; } = string.Empty;
        public DateTime CancelledAt { get; set; }
    }
}
