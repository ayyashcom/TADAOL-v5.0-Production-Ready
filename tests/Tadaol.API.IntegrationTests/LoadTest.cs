using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using Xunit;
using Tadaol.API;

namespace Tadaol.API.IntegrationTests;

public class LoadTest : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly WebApplicationFactory<Program> _factory;
    private readonly HttpClient _client;

    public LoadTest(WebApplicationFactory<Program> factory)
    {
        _factory = factory;
        _client = _factory.CreateClient();
    }

    [Fact]
    public async Task LoadTest_TradingAPI_ShouldHandleConcurrentRequests()
    {
        // Arrange
        var testOrder = new
        {
            AccountId = Guid.NewGuid(),
            Symbol = "XAUUSD",
            OrderType = "Buy",
            Quantity = 100,
            Price = 1800.50m
        };

        var json = JsonSerializer.Serialize(testOrder);
        var content = new StringContent(json, Encoding.UTF8, "application/json");
        
        var tasks = new List<Task<HttpResponseMessage>>();
        var stopwatch = System.Diagnostics.Stopwatch.StartNew();

        // Act - Simulate 100 concurrent requests
        for (int i = 0; i < 100; i++)
        {
            tasks.Add(_client.PostAsync("/api/trading/orders", content));
        }

        var responses = await Task.WhenAll(tasks);
        stopwatch.Stop();

        // Assert
        var successCount = responses.Count(r => r.IsSuccessStatusCode);
        var avgResponseTime = stopwatch.ElapsedMilliseconds / 100.0;

        Assert.True(successCount > 90, $"Expected >90% success rate, got {successCount}%");
        Assert.True(avgResponseTime < 200, $"Expected <200ms average response time, got {avgResponseTime}ms");
        
        // Log performance metrics
        Console.WriteLine($"Load Test Results:");
        Console.WriteLine($"- Total Requests: 100");
        Console.WriteLine($"- Success Rate: {successCount}%");
        Console.WriteLine($"- Average Response Time: {avgResponseTime:F2}ms");
        Console.WriteLine($"- Total Time: {stopwatch.ElapsedMilliseconds}ms");
    }
}
