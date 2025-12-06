using MediatR;
using System;

namespace Tadaol.Domain.Events
{
    /// <summary>
    /// Event raised when a risk alert is triggered
    /// </summary>
    public class RiskAlertEvent : INotification
    {
        public Guid AccountId { get; set; }
        public decimal RiskScore { get; set; }
        public string[] RiskFactors { get; set; } = Array.Empty<string>();
        public DateTime Timestamp { get; set; }
        public string RequestType { get; set; } = string.Empty;
    }
}
