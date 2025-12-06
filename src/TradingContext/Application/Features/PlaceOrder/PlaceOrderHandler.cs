using MediatR;
using Microsoft.Extensions.Logging;
using SharedKernel.ValueObjects;
using TradingContext.Domain.Entities;
using TradingContext.Domain.Enums;
using TradingContext.Domain.Interfaces;
using TradingContext.Domain.Services;

namespace TradingContext.Application.Features.PlaceOrder;

public class PlaceOrderHandler : IRequestHandler<PlaceOrderCommand, PlaceOrderResponse>
{
    private readonly IOrderRepository _orderRepository;
    private readonly IAccountRepository _accountRepository;
    private readonly IOrderDomainService _orderDomainService;
    private readonly ILogger<PlaceOrderHandler> _logger;

    public PlaceOrderHandler(
        IOrderRepository orderRepository,
        IAccountRepository accountRepository,
        IOrderDomainService orderDomainService,
        ILogger<PlaceOrderHandler> logger)
    {
        _orderRepository = orderRepository;
        _accountRepository = accountRepository;
        _orderDomainService = orderDomainService;
        _logger = logger;
    }

    public async Task<PlaceOrderResponse> Handle(PlaceOrderCommand request, CancellationToken cancellationToken)
    {
        _logger.LogInformation("Placing order for account {AccountId}", request.AccountId);

        // Validate account exists
        var account = await _accountRepository.GetByIdAsync(request.AccountId);
        if (account == null)
        {
            throw new InvalidOperationException($"Account {request.AccountId} not found");
        }

        // Create order entity
        var order = Order.Create(
            request.AccountId,
            request.Symbol,
            request.Side,
            request.Type,
            request.Quantity,
            request.Price,
            request.UserId);

        // Validate order using domain service
        var validationResult = await _orderDomainService.ValidateOrderAsync(order, account);
        if (!validationResult.IsValid)
        {
            throw new InvalidOperationException(validationResult.ErrorMessage);
        }

        // Save order
        await _orderRepository.AddAsync(order);

        _logger.LogInformation("Order {OrderId} placed successfully for account {AccountId}", 
            order.Id, request.AccountId);

        return new PlaceOrderResponse
        {
            OrderId = order.Id,
            Symbol = order.Symbol,
            Side = order.Side,
            Type = order.Type,
            Quantity = order.Quantity.Amount,
            Price = order.Price?.Amount,
            Status = order.Status,
            CreatedAt = order.CreatedAt,
            Message = "Order placed successfully"
        };
    }
}
