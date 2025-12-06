using MediatR;

namespace Tadaol.Application.Queries
{
    public class GetPendingAiActionsQuery : IRequest<List<AiActionDto>>
    {
        public int? Limit { get; set; }
        public Guid? AccountId { get; set; }
    }

    public class AiActionDto
    {
        public Guid Id { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public string SignalType { get; set; } = string.Empty;
        public decimal Confidence { get; set; }
        public decimal SuggestedPrice { get; set; }
        public decimal SuggestedQuantity { get; set; }
        public string Status { get; set; } = string.Empty;
        public bool RequireHumanApproval { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? ApprovedAt { get; set; }
        public string? ApprovedBy { get; set; }
        public string? Notes { get; set; }
    }
}
