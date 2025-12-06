using Microsoft.AspNetCore.Mvc;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class MarketController : ControllerBase
    {
        [HttpGet("provider")]
        public IActionResult GetProvider()
        {
            // Mock implementation for testing
            return Ok(new { 
                provider = "FCS",
                mode = "Demo",
                status = "Active",
                lastUpdate = DateTime.UtcNow
            });
        }
    }
}
