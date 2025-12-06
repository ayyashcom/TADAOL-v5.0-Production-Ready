using MediatR;
using Tadaol.Application.Commands;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Events;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.Services;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Application.Commands.Handlers;

public class CreateOrderHandler : IRequestHandler<CreateOrderCommand, Guid>
{
    private readonly IOrderRepository _orderRepository;
    private readonly IAccountRepository _accountRepository;
    private readonly OrderDomainService _orderDomainService;
    private readonly IMediator _mediator;

    public CreateOrderHandler(
        IOrderRepository orderRepository,
        IAccountRepository accountRepository,
        OrderDomainService orderDomainService,
        IMediator mediator)
    {
        _orderRepository = orderRepository;
        _accountRepository = accountRepository;
        _orderDomainService = orderDomainService;
        _mediator = mediator;
    }

    public async Task<Guid> Handle(CreateOrderCommand request, CancellationToken cancellationToken)
    {
        // Validate account exists
        var account = await _accountRepository.GetByIdAsync(request.AccountId);
        if (account == null)
            throw new InvalidOperationException($"Account {request.AccountId} not found");

        // Create order with proper value objects
        var price = Price.FromDecimal(request.Price);
        var order = new Order(request.AccountId, request.Type, price, request.Quantity);

        // Validate order using domain service
        if (!_orderDomainService.IsValidOrder(order))
            throw new InvalidOperationException("Invalid order");

        // Check if account can place this order (risk check)
        if (!_orderDomainService.CanPlaceOrder(account, order))
            throw new InvalidOperationException("Order exceeds risk limits or insufficient balance");

        // Save order
        await _orderRepository.AddAsync(order);

        // Publish domain event
        await _mediator.Publish(
            new OrderPlacedEvent(order.Id, order.AccountId, order.OrderType, order.Quantity, order.Price.Value, order.Symbol, order.Side, order.CreatedAt),
            cancellationToken);

        return order.Id;
    }
}
