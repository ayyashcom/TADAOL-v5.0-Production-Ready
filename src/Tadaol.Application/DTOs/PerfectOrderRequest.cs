using System.ComponentModel.DataAnnotations;

namespace Tadaol.Application.DTOs
{
    public class PerfectOrderRequest
    {
        [Required(ErrorMessage = "Symbol is required")]
        [StringLength(20, MinimumLength = 3, ErrorMessage = "Symbol must be 3-20 characters")]
        public string Symbol { get; set; }
        
        [Required(ErrorMessage = "Side is required")]
        [RegularExpression(@"^(BUY|SELL|Buy|Sell)$", ErrorMessage = "Side must be BUY or SELL")]
        public string Side { get; set; }
        
        [Required(ErrorMessage = "Type is required")]
        [RegularExpression(@"^(MARKET|LIMIT|STOP|Market|Limit|Stop)$", ErrorMessage = "Type must be MARKET, LIMIT, or STOP")]
        public string Type { get; set; }
        
        [Range(0.00000001, 1000000, ErrorMessage = "Quantity must be between 0.00000001 and 1000000")]
        public decimal Quantity { get; set; }
        
        [Range(0.01, 1000000, ErrorMessage = "Price must be between 0.01 and 1000000")]
        public decimal? Price { get; set; }
        
        [Required(ErrorMessage = "Account ID is required")]
        public Guid AccountId { get; set; }
        
        [Required(ErrorMessage = "User ID is required")]
        public Guid UserId { get; set; }
        
        public string TimeInForce { get; set; } = "IOC";
        public bool Testnet { get; set; } = true;
    }
}
