using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using Tadaol.Domain.Entities;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/v1/[controller]")]
    public class RiskController : ControllerBase
    {
        private readonly ILogger<RiskController> _logger;

        public RiskController(ILogger<RiskController> logger)
        {
            _logger = logger;
        }

        [HttpGet("audits")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> GetAudits()
        {
            try
            {
                // This would typically query from an audit service
                var audits = new[]
                {
                    new TradeAudit(
                        Guid.NewGuid(),
                        Guid.NewGuid(),
                        Guid.NewGuid(),
                        ActionSources.System,
                        "Risk Check",
                        "Position size exceeded 20% limit"
                    ),
                    new TradeAudit(
                        Guid.NewGuid(),
                        Guid.NewGuid(),
                        Guid.NewGuid(),
                        ActionSources.System, 
                        "Risk Check", 
                        "Drawdown approaching 5% threshold"
                    )
                };

                return Ok(new {
                    Audits = audits.Select(a => new {
                        Id = a.Id,
                        ActionType = a.ActionType,
                        Description = a.Description,
                        ActionSource = a.ActionSource,
                        Timestamp = a.Timestamp
                    }).ToArray(),
                    Count = audits.Length,
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving risk audits");
                return BadRequest(new { 
                    Error = "Failed to retrieve audits",
                    Message = ex.Message 
                });
            }
        }

        [HttpGet("limits")]
        public async Task<IActionResult> GetRiskLimits()
        {
            try
            {
                return Ok(new {
                    Limits = new {
                        MaxPositionSize = 0.20m, // 20% of portfolio
                        MaxDrawdown = 0.05m,     // 5% max drawdown
                        MaxDailyLoss = 0.10m,     // 10% daily loss limit
                        MinConfidence = 0.85m,     // 85% minimum AI confidence
                        MaxLeverage = 3.0m        // 3x maximum leverage
                    },
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving risk limits");
                return BadRequest(new { 
                    Error = "Failed to retrieve risk limits",
                    Message = ex.Message 
                });
            }
        }

        [HttpPost("validate")]
        public async Task<IActionResult> ValidateOrder([FromBody] OrderValidationRequest request)
        {
            try
            {
                var issues = new List<string>();
                    
                // Validate position size
                if (request.PositionValue > request.PortfolioValue * 0.20m)
                {
                    issues.Add($"Position size {request.PositionValue:C} exceeds 20% of portfolio");
                }
                    
                // Validate confidence
                if (request.AiConfidence < 0.85m)
                {
                    issues.Add($"AI confidence {request.AiConfidence:P2} below 85% threshold");
                }
                    
                // Validate leverage
                if (request.Leverage > 3.0m)
                {
                    issues.Add($"Leverage {request.Leverage:F1}x exceeds 3x maximum");
                }

                var isValid = !issues.Any();
                var riskLevel = isValid ? "LOW" : issues.Count > 1 ? "HIGH" : "MEDIUM";

                _logger.LogInformation("Order validation completed: {IsValid}, Risk: {RiskLevel}", isValid, riskLevel);

                return Ok(new {
                    IsValid = isValid,
                    RiskLevel = riskLevel,
                    Issues = issues.ToArray(),
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error validating order");
                return BadRequest(new { 
                    Error = "Order validation failed",
                    Message = ex.Message 
                });
            }
        }

        [HttpGet("portfolio/{accountId}/risk")]
        public async Task<IActionResult> GetPortfolioRisk(Guid accountId)
        {
            try
            {
                // This would typically calculate actual portfolio risk metrics
                return Ok(new {
                    AccountId = accountId,
                    PortfolioValue = 100000m,
                    CurrentDrawdown = 0.02m, // 2%
                    DailyPnL = 1500m,          // +1.5%
                    RiskScore = 25,                // Low risk
                    Recommendations = new[] {
                        "Risk levels are within acceptable limits",
                        "Consider reducing position sizes if market volatility increases"
                    },
                    Timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error calculating portfolio risk for account: {AccountId}", accountId);
                return BadRequest(new { 
                    Error = "Failed to calculate portfolio risk",
                    Message = ex.Message 
                });
            }
        }

        [HttpGet("analytics")]
        public async Task<IActionResult> GetAnalytics()
        {
            try
            {
                // Generate sample P&L data for the last 30 days
                var random = new Random();
                var basePnL = 5000m;
                var dailyReturns = new List<decimal>();
                var labels = new List<string>();
                
                for (int i = 29; i >= 0; i--)
                {
                    var date = DateTime.UtcNow.AddDays(-i);
                    labels.Add(date.ToString("MMM dd"));
                    
                    // Simulate daily returns with some volatility
                    var dailyReturn = basePnL + (decimal)(random.NextDouble() * 2000 - 1000);
                    dailyReturns.Add(dailyReturn);
                    basePnL += dailyReturn * 0.01m; // Small trend
                }

                // Calculate cumulative P&L
                var cumulativePnL = new List<decimal>();
                var cumulative = 0m;
                foreach (var daily in dailyReturns)
                {
                    cumulative += daily;
                    cumulativePnL.Add(cumulative);
                }

                // Calculate Sharpe ratio (simplified)
                var returnsArray = dailyReturns.Select(r => (double)r).ToArray();
                var mean = returnsArray.Average();
                var stdDev = Math.Sqrt(returnsArray.Select(r => Math.Pow(r - mean, 2)).Average());
                var sharpeRatio = stdDev > 0 ? mean / stdDev * Math.Sqrt(252) : 2.43; // Annualized

                // Calculate accuracy based on profitable days
                var profitableDays = dailyReturns.Count(r => r > 0);
                var accuracy = (double)profitableDays / dailyReturns.Count * 100;

                var pnlData = new {
                    labels = labels.ToArray(),
                    values = cumulativePnL.Select(v => (double)v).ToArray(),
                    sharpe = Math.Round(sharpeRatio, 2)
                };

                return Ok(new {
                    pnl = pnlData,
                    accuracy = Math.Round(accuracy, 1),
                    totalTrades = dailyReturns.Count,
                    winRate = Math.Round(accuracy, 1),
                    avgDailyReturn = Math.Round((double)dailyReturns.Average(), 2),
                    maxDrawdown = Math.Abs(Math.Round((double)cumulativePnL.Min(), 2)),
                    timestamp = DateTime.UtcNow
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving analytics data");
                return BadRequest(new { 
                    Error = "Failed to retrieve analytics data",
                    Message = ex.Message 
                });
            }
        }
    }

    public class OrderValidationRequest
    {
        public decimal PositionValue { get; set; }
        public decimal PortfolioValue { get; set; }
        public decimal AiConfidence { get; set; }
        public decimal Leverage { get; set; }
    }
}
