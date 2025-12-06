using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Authorization;
using MediatR;
using Tadaol.AI.Services;
using Tadaol.Application.Commands;
using DomainMarketData = Tadaol.Domain.Entities.MarketData;

namespace Tadaol.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin,Trader")]
public class AiController : ControllerBase
{
    private readonly SignalPredictor _predictor;
    private readonly FeatureExtractor _extractor;
    private readonly ILogger<AiController> _logger;
    private readonly IMediator _mediator;

    public AiController(
        SignalPredictor predictor, 
        FeatureExtractor extractor,
        ILogger<AiController> logger,
        IMediator mediator)
    {
        _predictor = predictor;
        _extractor = extractor;
        _logger = logger;
        _mediator = mediator;
    }

    [HttpPost("predict")]
    public async Task<IActionResult> PredictSignal([FromBody] MarketDataRequest request)
    {
        try
        {
            // Convert to Domain MarketData format
            var domainMarketData = new DomainMarketData(
                request.Symbol, 
                request.Price, 
                request.Volume, 
                "1m", 
                "API"
            );

            // Extract features from market data
            var features = await _extractor.ExtractFeaturesAsync(request.Symbol, DateTime.UtcNow, 100);
            
            // Predict signal using AI (using async method)
            var prediction = await _predictor.PredictSignalAsync(request.Symbol, DateTime.UtcNow);

            if (prediction.Confidence < 0.85f)
            {
                return BadRequest(new { 
                    Error = "Low Confidence",
                    Message = $"Prediction confidence {prediction.Confidence:P2} is below 85% threshold",
                    Confidence = prediction.Confidence,
                    Signal = prediction.BuySignal,
                    Explanation = "Based on volatility features"
                });
            }

            _logger.LogInformation("AI Signal predicted: {Signal} with confidence {Confidence:P2}", 
                prediction.BuySignal ? "BUY" : "SELL", prediction.Confidence);

            return Ok(new { 
                Signal = prediction.BuySignal ? "BUY" : "SELL",
                Confidence = $"{prediction.Confidence:P2}",
                Explanation = "Based on volatility and trend analysis",
                Features = new[] { "PriceChange", "Volume", "Volatility", "RSI", "MACD" },
                Timestamp = DateTime.UtcNow
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error predicting AI signal for symbol: {Symbol}", request.Symbol);
            return BadRequest(new { 
                Error = "AI Prediction Failed",
                Message = ex.Message 
            });
        }
    }

    [HttpPost("features/extract")]
    public async Task<IActionResult> ExtractFeatures([FromBody] MarketDataRequest request)
    {
        try
        {
            // Extract features from market data using async method
            var features = await _extractor.ExtractFeaturesAsync(request.Symbol, DateTime.UtcNow, 100);

            return Ok(new {
                Symbol = request.Symbol,
                Features = features.Select((f, index) => new {
                    Name = GetFeatureName(index),
                    Value = f,
                    Description = GetFeatureDescription(GetFeatureName(index))
                }).ToArray(),
                Count = features.Length,
                Timestamp = DateTime.UtcNow
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error extracting features for symbol: {Symbol}", request.Symbol);
            return BadRequest(new { 
                Error = "Feature Extraction Failed",
                Message = ex.Message 
            });
        }
    }

    [HttpPost("approve-action")]
    public async Task<IActionResult> Approve([FromBody] ApproveAiActionCommand cmd)
    {
        try
        {
            _logger.LogInformation("Approving AI action: {AiActionId} by {ApprovedBy}", cmd.AiActionId, cmd.ApprovedBy);
            
            await _mediator.Send(cmd);
            
            return Ok(new { 
                Message = "AI action approved successfully",
                AiActionId = cmd.AiActionId,
                ApprovedBy = cmd.ApprovedBy,
                Timestamp = DateTime.UtcNow
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error approving AI action: {AiActionId}", cmd.AiActionId);
            return BadRequest(new { 
                Error = "Failed to approve AI action",
                Message = ex.Message 
            });
        }
    }

    [HttpGet("models/status")]
    public async Task<IActionResult> GetModelStatus()
    {
        try
        {
            // This would typically check the status of ML models
            return Ok(new {
                Models = new[] {
                    new {
                        Name = "SignalPredictor",
                        Status = "Active",
                        Version = "1.0.0",
                        LastTrained = "2024-01-01T00:00:00Z",
                        Accuracy = 0.87m
                    },
                    new {
                        Name = "FeatureExtractor",
                        Status = "Active",
                        Version = "1.0.0",
                        LastTrained = "2024-01-01T00:00:00Z",
                        Accuracy = 0.92m
                    }
                },
                Timestamp = DateTime.UtcNow
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving AI model status");
            return BadRequest(new { 
                Error = "Failed to get model status",
                Message = ex.Message 
            });
        }
    }

    private string GetFeatureName(int index)
    {
        return index switch
        {
            0 => "PriceChange",
            1 => "Volume", 
            2 => "Volatility",
            3 => "MovingAverage",
            4 => "RSI",
            5 => "MACD",
            6 => "BollingerBand",
            7 => "Momentum",
            8 => "VolumeWeightedPrice",
            9 => "VolatilityRatio",
            _ => $"Feature{index}"
        };
    }

    private string GetFeatureDescription(string featureName)
    {
        return featureName switch
        {
            "RSI" => "Relative Strength Index - momentum oscillator",
            "MACD" => "Moving Average Convergence Divergence",
            "Volatility" => "Price volatility over the period",
            "Volume" => "Trading volume indicator",
            "Trend" => "Price trend direction",
            _ => "Technical analysis feature"
        };
    }
}

public class MarketDataRequest
{
    public string Symbol { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public decimal Volume { get; set; }
    public DateTime? Timestamp { get; set; }
}
