using MediatR;

namespace Tadaol.Application.Commands
{
    public class EvaluateSignalAndPlaceOrderCommand : IRequest<Guid>
    {
        public Guid AiActionId { get; set; }
        public SignalDto Signal { get; set; } = null!;
    }

    public class SignalDto
    {
        public string Symbol { get; set; } = string.Empty;
        public string Side { get; set; } = string.Empty;
        public decimal Confidence { get; set; }
        public decimal Price { get; set; }
        public decimal Quantity { get; set; }
        public DateTime Timestamp { get; set; }
    }
}
