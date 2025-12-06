using MediatR;
using System;
using System.ComponentModel.DataAnnotations;

namespace Tadaol.Application.Commands
{
    /// <summary>
    /// Command to cancel an existing order
    /// </summary>
    public class CancelOrderCommand : IRequest<CancelOrderResult>
    {
        /// <summary>
        /// Order ID to cancel
        /// </summary>
        [Required(ErrorMessage = "Order ID is required")]
        public Guid OrderId { get; set; }

        /// <summary>
        /// User ID requesting cancellation
        /// </summary>
        [Required(ErrorMessage = "User ID is required")]
        public Guid UserId { get; set; }

        /// <summary>
        /// Account ID for the order
        /// </summary>
        [Required(ErrorMessage = "Account ID is required")]
        public Guid AccountId { get; set; }

        /// <summary>
        /// Reason for cancellation (optional)
        /// </summary>
        [StringLength(500, ErrorMessage = "Reason cannot exceed 500 characters")]
        public string? Reason { get; set; }

        /// <summary>
        /// Force cancellation even if order is being processed
        /// </summary>
        public bool ForceCancel { get; set; } = false;
    }

    /// <summary>
    /// Result of order cancellation
    /// </summary>
    public class CancelOrderResult
    {
        /// <summary>
        /// Success flag
        /// </summary>
        public bool Success { get; set; }

        /// <summary>
        /// Cancelled order ID
        /// </summary>
        public Guid OrderId { get; set; }

        /// <summary>
        /// Order status after cancellation
        /// </summary>
        public string Status { get; set; } = string.Empty;

        /// <summary>
        /// Cancellation timestamp
        /// </summary>
        public DateTime CancelledAt { get; set; } = DateTime.UtcNow;

        /// <summary>
        /// Error message if cancellation failed
        /// </summary>
        public string ErrorMessage { get; set; } = string.Empty;

        /// <summary>
        /// Exchange order ID
        /// </summary>
        public string ExchangeOrderId { get; set; } = string.Empty;
    }
}
