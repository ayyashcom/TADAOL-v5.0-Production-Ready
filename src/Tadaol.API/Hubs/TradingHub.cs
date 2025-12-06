using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Logging;
using System;
using System.Threading.Tasks;
using Tadaol.Application.DTOs;

namespace Tadaol.API.Hubs;

[Authorize]
public class TradingHub : Hub
{
    private readonly ILogger<TradingHub> _logger;
    private static readonly Dictionary<string, HashSet<string>> _userConnections = new();

    public TradingHub(ILogger<TradingHub> logger)
    {
        _logger = logger;
    }

    public override async Task OnConnectedAsync()
    {
        var userId = GetUserId();
        if (!string.IsNullOrEmpty(userId))
        {
            if (!_userConnections.ContainsKey(userId))
            {
                _userConnections[userId] = new HashSet<string>();
            }
            _userConnections[userId].Add(Context.ConnectionId);

            _logger.LogInformation("User {UserId} connected with connection {ConnectionId}", userId, Context.ConnectionId);
            
            // Join user to their personal group
            await Groups.AddToGroupAsync(Context.ConnectionId, $"user_{userId}");
            
            // Join to role-based groups
            var userRole = GetUserRole();
            if (!string.IsNullOrEmpty(userRole))
            {
                await Groups.AddToGroupAsync(Context.ConnectionId, $"role_{userRole}");
            }
        }

        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        var userId = GetUserId();
        if (!string.IsNullOrEmpty(userId) && _userConnections.ContainsKey(userId))
        {
            _userConnections[userId].Remove(Context.ConnectionId);
            
            if (_userConnections[userId].Count == 0)
            {
                _userConnections.Remove(userId);
            }

            _logger.LogInformation("User {UserId} disconnected. Remaining connections: {Count}", 
                userId, _userConnections.ContainsKey(userId) ? _userConnections[userId].Count : 0);
        }

        await base.OnDisconnectedAsync(exception);
    }

    // Server-side methods to call clients
    public async Task BroadcastOrderUpdate(OrderDto order)
    {
        await Clients.All.SendAsync("OrderUpdate", order);
        _logger.LogDebug("Broadcasted order update for {OrderId}", order.Id);
    }

    public async Task BroadcastPositionUpdate(PositionDto position)
    {
        await Clients.All.SendAsync("PositionUpdate", position);
        _logger.LogDebug("Broadcasted position update for {PositionId}", position.Id);
    }

    public async Task BroadcastTradeUpdate(TradeDto trade)
    {
        await Clients.All.SendAsync("TradeUpdate", trade);
        _logger.LogDebug("Broadcasted trade update for {TradeId}", trade.Id);
    }

    public async Task BroadcastSignal(SignalDto signal)
    {
        await Clients.All.SendAsync("NewSignal", signal);
        _logger.LogDebug("Broadcasted new signal for {Symbol}", signal.Symbol);
    }

    public async Task SendToUser(string userId, string method, object data)
    {
        await Clients.Group($"user_{userId}").SendAsync(method, data);
        _logger.LogDebug("Sent {Method} to user {UserId}", method, userId);
    }

    public async Task SendToRole(string role, string method, object data)
    {
        await Clients.Group($"role_{role}").SendAsync(method, data);
        _logger.LogDebug("Sent {Method} to role {Role}", method, role);
    }

    public async Task BroadcastPortfolioUpdate(PortfolioDto portfolio)
    {
        await Clients.All.SendAsync("PortfolioUpdate", portfolio);
        _logger.LogDebug("Broadcasted portfolio update");
    }

    public async Task BroadcastAiAction(AiActionDto aiAction)
    {
        await Clients.All.SendAsync("NewAiAction", aiAction);
        _logger.LogDebug("Broadcasted AI action {ActionId}", aiAction.Id);
    }

    public async Task BroadcastRiskAlert(RiskAlertDto riskAlert)
    {
        await Clients.All.SendAsync("RiskAlert", riskAlert);
        _logger.LogDebug("Broadcasted risk alert {AlertId}", riskAlert.Id);
    }

    // Client-side methods (called from frontend)
    public async Task SubscribeToSymbol(string symbol)
    {
        await Groups.AddToGroupAsync(Context.ConnectionId, $"symbol_{symbol}");
        _logger.LogDebug("User subscribed to symbol {Symbol}", symbol);
    }

    public async Task UnsubscribeFromSymbol(string symbol)
    {
        await Groups.RemoveFromGroupAsync(Context.ConnectionId, $"symbol_{symbol}");
        _logger.LogDebug("User unsubscribed from symbol {Symbol}", symbol);
    }

    public async Task SubscribeToAccount(string accountId)
    {
        await Groups.AddToGroupAsync(Context.ConnectionId, $"account_{accountId}");
        _logger.LogDebug("User subscribed to account {AccountId}", accountId);
    }

    // Utility methods
    private string GetUserId()
    {
        return Context.User?.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
    }

    private string GetUserRole()
    {
        return Context.User?.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value;
    }

    // Public methods for external services
    public static int GetConnectedUsersCount()
    {
        return _userConnections.Count;
    }

    public static int GetUserConnectionsCount(string userId)
    {
        return _userConnections.ContainsKey(userId) ? _userConnections[userId].Count : 0;
    }
}

// DTOs for SignalR communication
public class SignalDto
{
    public string Id { get; set; } = string.Empty;
    public string Symbol { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public double Confidence { get; set; }
    public DateTime Timestamp { get; set; }
    public string? Explanation { get; set; }
}

public class PositionDto
{
    public string Id { get; set; } = string.Empty;
    public string Symbol { get; set; } = string.Empty;
    public string Side { get; set; } = string.Empty;
    public decimal Quantity { get; set; }
    public decimal EntryPrice { get; set; }
    public decimal CurrentPrice { get; set; }
    public decimal PnL { get; set; }
    public string Status { get; set; } = string.Empty;
}

public class PortfolioDto
{
    public decimal TotalValue { get; set; }
    public decimal AvailableBalance { get; set; }
    public decimal TotalPnL { get; set; }
    public PositionDto[] Positions { get; set; } = Array.Empty<PositionDto>();
}

public class AiActionDto
{
    public string Id { get; set; } = string.Empty;
    public string Symbol { get; set; } = string.Empty;
    public string Action { get; set; } = string.Empty;
    public double Confidence { get; set; }
    public DateTime CreatedAt { get; set; }
    public bool RequiresApproval { get; set; }
}

public class RiskAlertDto
{
    public string Id { get; set; } = string.Empty;
    public string Type { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public string? Symbol { get; set; }
    public DateTime Timestamp { get; set; }
    public string Severity { get; set; } = string.Empty;
}
