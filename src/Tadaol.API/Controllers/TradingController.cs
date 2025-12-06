using Microsoft.AspNetCore.Mvc;
using Tadaol.Infrastructure.ExternalServices;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class TradingController : ControllerBase
    {
        private readonly TelegramNotifier _telegramNotifier;

        public TradingController(TelegramNotifier telegramNotifier)
        {
            _telegramNotifier = telegramNotifier;
        }

        [HttpPost("create-order")]
        public IActionResult CreateOrder([FromBody] CreateOrderRequest request)
        {
            try
            {
                // Simple mock order creation for testing
                var orderId = Guid.NewGuid();
                
                // Send Telegram notification for new order
                var message = $"🔄 *صفقة جديدة*\n" +
                             $"الرمز: {request.Symbol}\n" +
                             $"النوع: {request.Side}\n" +
                             $"الكمية: {request.Quantity}\n" +
                             $"السعر: {request.Price:C}\n" +
                             $"الوقت: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC";

                _ = Task.Run(async () => await _telegramNotifier.SendNotificationAsync(message));
                
                return Created("", new { 
                    Message = "Order created successfully",
                    OrderId = orderId,
                    Symbol = request.Symbol,
                    Side = request.Side,
                    Quantity = request.Quantity,
                    Price = request.Price,
                    Timestamp = DateTime.UtcNow,
                    Status = "Created"
                });
            }
            catch (Exception ex)
            {
                return StatusCode(StatusCodes.Status500InternalServerError, 
                    new { message = "An error occurred while creating order" });
            }
        }

        [HttpGet("orders")]
        public IActionResult GetOrders()
        {
            try
            {
                // Simple mock orders for testing
                var orders = new object[]
                {
                    new {
                        Id = Guid.NewGuid(),
                        Symbol = "BTCUSDT",
                        Side = "BUY",
                        Quantity = 0.001m,
                        Price = 45000m,
                        Status = "Filled",
                        CreatedAt = DateTime.UtcNow.AddMinutes(-10),
                        ExecutedAt = DateTime.UtcNow.AddMinutes(-9)
                    },
                    new {
                        Id = Guid.NewGuid(),
                        Symbol = "ETHUSDT",
                        Side = "SELL",
                        Quantity = 0.1m,
                        Price = 3000m,
                        Status = "Pending",
                        CreatedAt = DateTime.UtcNow.AddMinutes(-5),
                        ExecutedAt = (DateTime?)null
                    }
                };
                
                return Ok(orders);
            }
            catch (Exception ex)
            {
                return StatusCode(StatusCodes.Status500InternalServerError, 
                    new { message = "An error occurred while retrieving orders" });
            }
        }
    }

    public class CreateOrderRequest
    {
        public string Symbol { get; set; } = string.Empty;
        public string Side { get; set; } = string.Empty;
        public decimal Quantity { get; set; }
        public decimal? Price { get; set; }
        public bool RequireApproval { get; set; } = false;
    }
}
