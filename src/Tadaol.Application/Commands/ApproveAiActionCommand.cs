using MediatR;
using System.ComponentModel.DataAnnotations;

namespace Tadaol.Application.Commands
{
    public class ApproveAiActionCommand : IRequest<Unit>
    {
        [Required(ErrorMessage = "AI Action ID is required")]
        public Guid AiActionId { get; set; }
        
        [Required(ErrorMessage = "Approved by is required")]
        [StringLength(100, ErrorMessage = "Approved by cannot exceed 100 characters")]
        public string ApprovedBy { get; set; } = string.Empty;
        
        [StringLength(500, ErrorMessage = "Notes cannot exceed 500 characters")]
        public string? Notes { get; set; }
    }
}
