using MediatR;
using System.ComponentModel.DataAnnotations;
using System;

namespace Tadaol.Application.Commands
{
    public class UnrestrictedApproveAiActionCommand : IRequest<bool>
    {
        [Required(ErrorMessage = "AI Action ID is required")]
        public Guid AiActionId { get; set; }
        
        [Required(ErrorMessage = "Approved by email is required")]
        [EmailAddress(ErrorMessage = "Valid email required")]
        public string ApprovedBy { get; set; }
        
        public string Notes { get; set; }
        
        [Required(ErrorMessage = "User ID is required")]
        public Guid UserId { get; set; }
        
        public DateTime ApprovedAt { get; set; } = DateTime.UtcNow;
        
        public bool IsApproved { get; set; } = true;
    }
}
