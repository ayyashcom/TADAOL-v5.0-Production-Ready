using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class LoadTestController : ControllerBase
    {
        private readonly ILogger<LoadTestController> _logger;

        public LoadTestController(ILogger<LoadTestController> logger)
        {
            _logger = logger;
        }

        [HttpGet("balance")]
        [AllowAnonymous]
        public async Task<ActionResult<object>> GetBalance()
        {
            try
            {
                // Simulate account balance data for load testing
                var balanceData = new
                {
                    AccountId = Guid.NewGuid(),
                    Currency = "USDT",
                    TotalBalance = 10000.00m,
                    AvailableBalance = 7500.00m,
                    UsedBalance = 2500.00m,
                    UnrealizedPnL = 150.50m,
                    RealizedPnL = 75.25m,
                    UsedMargin = 1000.00m,
                    AvailableMargin = 6500.00m,
                    MarginLevel = 750.00m,
                    PositionValue = 2500.00m,
                    OpenPositionsCount = 3,
                    LastUpdated = DateTime.UtcNow,
                    Success = true
                };

                // Simulate some processing time
                await Task.Delay(10);

                return Ok(balanceData);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving balance");
                return StatusCode(StatusCodes.Status500InternalServerError, 
                    new { message = "An error occurred while retrieving balance" });
            }
        }
    }
}
