using MediatR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Application.Interfaces;

namespace Tadaol.Application.Queries.Handlers
{
    public class GetPendingAiActionsHandler : IRequestHandler<GetPendingAiActionsQuery, List<AiActionDto>>
    {
        private readonly ITadaolDbContext _context;
        private readonly ILogger<GetPendingAiActionsHandler> _logger;

        public GetPendingAiActionsHandler(
            ITadaolDbContext context,
            ILogger<GetPendingAiActionsHandler> logger)
        {
            _context = context ?? throw new ArgumentNullException(nameof(context));
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
        }

        public async Task<List<AiActionDto>> Handle(GetPendingAiActionsQuery request, CancellationToken cancellationToken)
        {
            try
            {
                var query = _context.AiActions.AsQueryable();

                // Filter by account if specified
                if (request.AccountId.HasValue)
                {
                    query = query.Where(a => a.AccountId == request.AccountId.Value);
                }

                // Get only pending actions
                query = query.Where(a => a.Status == "Pending" || a.Status == "Created");

                // Apply limit if specified
                if (request.Limit.HasValue && request.Limit.Value > 0)
                {
                    query = query.Take(request.Limit.Value);
                }

                var actions = await query
                    .OrderByDescending(a => a.CreatedAt)
                    .Select(a => new AiActionDto
                    {
                        Id = a.Id,
                        Symbol = a.Symbol,
                        SignalType = a.SignalType,
                        Confidence = a.Confidence,
                        SuggestedPrice = a.SuggestedPrice,
                        SuggestedQuantity = a.SuggestedQuantity,
                        Status = a.Status,
                        RequireHumanApproval = a.RequireHumanApproval,
                        CreatedAt = a.CreatedAt,
                        ApprovedAt = a.ApprovedAt,
                        ApprovedBy = a.ApprovedBy,
                        Notes = a.Notes
                    })
                    .ToListAsync(cancellationToken);

                _logger.LogInformation("Retrieved {Count} pending AI actions", actions.Count);
                return actions;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving pending AI actions");
                throw;
            }
        }
    }
}
