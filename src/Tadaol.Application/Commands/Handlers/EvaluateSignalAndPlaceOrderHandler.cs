using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Events;
using Tadaol.Application.Interfaces;

namespace Tadaol.Application.Commands.Handlers
{
    public class EvaluateSignalAndPlaceOrderHandler : IRequestHandler<EvaluateSignalAndPlaceOrderCommand, Guid>
    {
        private readonly ITadaolDbContext _context;
        private readonly IMediator _mediator;
        private readonly ILogger<EvaluateSignalAndPlaceOrderHandler> _logger;

        public EvaluateSignalAndPlaceOrderHandler(
            ITadaolDbContext context,
            IMediator mediator,
            ILogger<EvaluateSignalAndPlaceOrderHandler> logger)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _mediator = mediator ?? throw new ArgumentNullException(nameof(mediator));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        public async Task<Guid> Handle(EvaluateSignalAndPlaceOrderCommand request, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Evaluating signal for AI action {AiActionId}", request.AiActionId);

                // Get AI action and account
                var aiAction = await _context.AiActions.FindAsync(new object[] { request.AiActionId }, cancellationToken);
                if (aiAction == null)
                {
                    throw new InvalidOperationException($"AI action {request.AiActionId} not found");
                }

                var account = await _context.Accounts.FindAsync(new object[] { aiAction.AccountId }, cancellationToken);
                if (account == null)
                {
                    throw new InvalidOperationException($"Account {aiAction.AccountId} not found");
                }

                // Gatekeeper check - if human loop required, publish pending event
                if (aiAction.RequireHumanApproval && !aiAction.IsApproved)
                {
                    _logger.LogInformation("AI action {AiActionId} requires human approval", request.AiActionId);
                    return Guid.Empty;
                }

                // Risk validation - this will be handled by RiskValidationBehavior
                // Position sizing calculation
                var riskPercentage = 0.02m; // 2% risk per trade
                var strategyWeight = 0.6m; // Default strategy weight
                var accountBalance = account.Balance;
                var riskAmount = accountBalance * strategyWeight * riskPercentage;
                
                // Calculate position size based on risk
                var stopLossPercentage = 0.02m; // 2% stop loss
                var stopLossPrice = request.Signal.Side.ToLower() == "buy" 
                    ? request.Signal.Price * (1 - stopLossPercentage)
                    : request.Signal.Price * (1 + stopLossPercentage);
                
                var suggestedQuantity = riskAmount / Math.Abs(request.Signal.Price - stopLossPrice);
                var finalQuantity = Math.Min(suggestedQuantity, request.Signal.Quantity);

                _logger.LogDebug("Position sizing: Risk={RiskAmount}, Quantity={Quantity}, StopLoss={StopLoss}", 
                    riskAmount, finalQuantity, stopLossPrice);

                // Create order
                var order = new Order(
                    aiAction.AccountId, 
                    OrderType.Market, 
                    new Price(request.Signal.Price), 
                    finalQuantity,
                    request.Signal.Symbol,
                    request.Signal.Side.ToLower() == "buy" ? OrderSide.Buy : OrderSide.Sell
                );

                _context.Orders.Add(order);
                await _context.SaveChangesAsync(cancellationToken);

                // Publish order placed event
                await _mediator.Publish(new OrderPlacedEvent(
                    order.Id,
                    order.AccountId,
                    order.OrderType,
                    order.Quantity,
                    order.Price.Value,
                    order.Symbol,
                    order.Side,
                    order.CreatedAt
                ), cancellationToken);

                _logger.LogInformation("Order {OrderId} created successfully for AI action {AiActionId}", 
                    order.Id, request.AiActionId);

                return order.Id;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error evaluating signal and placing order for AI action {AiActionId}", request.AiActionId);
                throw;
            }
        }
    }

}
