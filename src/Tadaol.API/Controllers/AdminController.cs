using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Tadaol.Infrastructure.Services.Background.MarketData;
using Tadaol.Infrastructure.Services.Background.Trading;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/admin")]
    [Authorize(Roles = "Admin")]
    public class AdminController : ControllerBase
    {
        private readonly FetchMarketDataService _fetchMarketDataService;
        private readonly ProcessMarketDataService _processMarketDataService;
        private readonly SyncOrdersService _syncOrdersService;
        private readonly ReconcileTradesService _reconcileTradesService;

        public AdminController(
            FetchMarketDataService fetchMarketDataService,
            ProcessMarketDataService processMarketDataService,
            SyncOrdersService syncOrdersService,
            ReconcileTradesService reconcileTradesService)
        {
            _fetchMarketDataService = fetchMarketDataService;
            _processMarketDataService = processMarketDataService;
            _syncOrdersService = syncOrdersService;
            _reconcileTradesService = reconcileTradesService;
        }

        [HttpPost("trigger-fetch-market-data")]
        public async Task<IActionResult> TriggerFetchMarketData()
        {
            try
            {
                await _fetchMarketDataService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                return Ok(new { message = "Market data fetch triggered successfully", timestamp = DateTime.UtcNow });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message, timestamp = DateTime.UtcNow });
            }
        }

        [HttpPost("trigger-process-signals")]
        public async Task<IActionResult> TriggerProcessSignals()
        {
            try
            {
                await _processMarketDataService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                return Ok(new { message = "Signal processing triggered successfully", timestamp = DateTime.UtcNow });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message, timestamp = DateTime.UtcNow });
            }
        }

        [HttpPost("trigger-sync-orders")]
        public async Task<IActionResult> TriggerSyncOrders()
        {
            try
            {
                await _syncOrdersService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                return Ok(new { message = "Order sync triggered successfully", timestamp = DateTime.UtcNow });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message, timestamp = DateTime.UtcNow });
            }
        }

        [HttpPost("trigger-reconcile-trades")]
        public async Task<IActionResult> TriggerReconcileTrades()
        {
            try
            {
                await _reconcileTradesService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                return Ok(new { message = "Trade reconciliation triggered successfully", timestamp = DateTime.UtcNow });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message, timestamp = DateTime.UtcNow });
            }
        }

        [HttpPost("trigger-all-background-services")]
        public async Task<IActionResult> TriggerAllBackgroundServices()
        {
            try
            {
                var results = new List<object>();
                
                // Fetch market data
                await _fetchMarketDataService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                results.Add(new { service = "FetchMarketData", status = "Success", timestamp = DateTime.UtcNow });
                
                // Process signals
                await _processMarketDataService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                results.Add(new { service = "ProcessMarketData", status = "Success", timestamp = DateTime.UtcNow });
                
                // Sync orders
                await _syncOrdersService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                results.Add(new { service = "SyncOrders", status = "Success", timestamp = DateTime.UtcNow });
                
                // Reconcile trades
                await _reconcileTradesService.ExecuteManuallyAsync(HttpContext.RequestAborted);
                results.Add(new { service = "ReconcileTrades", status = "Success", timestamp = DateTime.UtcNow });
                
                return Ok(new { 
                    message = "All background services triggered successfully", 
                    results = results,
                    timestamp = DateTime.UtcNow 
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new { error = ex.Message, timestamp = DateTime.UtcNow });
            }
        }
    }
}
