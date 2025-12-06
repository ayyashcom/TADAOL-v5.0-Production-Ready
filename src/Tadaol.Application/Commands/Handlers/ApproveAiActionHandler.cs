using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Application.Interfaces;

namespace Tadaol.Application.Commands.Handlers
{
    public class ApproveAiActionHandler : IRequestHandler<ApproveAiActionCommand, Unit>
    {
        private readonly ITadaolDbContext _context;
        private readonly IMediator _mediator;
        private readonly ILogger<ApproveAiActionHandler> _logger;

        public ApproveAiActionHandler(
            ITadaolDbContext context,
            IMediator mediator,
            ILogger<ApproveAiActionHandler> logger)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _mediator = mediator ?? throw new ArgumentNullException(nameof(mediator));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        public async Task<Unit> Handle(ApproveAiActionCommand request, CancellationToken cancellationToken)
        {
            try
            {
                _logger.LogInformation("Approving AI action {AiActionId} by {ApprovedBy}", 
                    request.AiActionId, request.ApprovedBy ?? "Unknown");

                var action = await _context.AiActions.FindAsync(new object[] { request.AiActionId }, cancellationToken);
                if (action == null)
                {
                    _logger.LogWarning("AI action {AiActionId} not found", request.AiActionId);
                    throw new InvalidOperationException($"AI action {request.AiActionId} not found");
                }

                action.Approve(request.ApprovedBy ?? "Unknown", request.Notes);

                await _context.SaveChangesAsync(cancellationToken);

                _logger.LogInformation("AI action {AiActionId} approved successfully", request.AiActionId);

                // Trigger evaluation and order placement
                await _mediator.Send(new EvaluateSignalAndPlaceOrderCommand 
                { 
                    AiActionId = request.AiActionId,
                    Signal = new SignalDto
                    {
                        Symbol = action.Symbol,
                        Side = action.SignalType.ToLower() == "buy" ? "buy" : "sell",
                        Confidence = action.Confidence,
                        Price = action.SuggestedPrice,
                        Quantity = action.SuggestedQuantity,
                        Timestamp = action.CreatedAt
                    }
                }, cancellationToken);

                return Unit.Value;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error approving AI action {AiActionId}", request.AiActionId);
                throw;
            }
        }
    }

}
