using Telegram.Bot;
using Telegram.Bot.Types;
using System.Diagnostics;

namespace Tadaol.Infrastructure.ExternalServices;

public class TelegramNotifier
{
    private readonly TelegramBotClient _bot;
    private readonly long _chatId;

    public TelegramNotifier(string token, long chatId)
    {
        _chatId = chatId;
        
        // Handle invalid token gracefully for development
        if (string.IsNullOrEmpty(token) || token == "test-token-for-development")
        {
            Console.WriteLine("⚠️ Telegram disabled: Using development token");
            _bot = null;
            return;
        }
        
        try
        {
            _bot = new TelegramBotClient(token);
        }
        catch (ArgumentException ex)
        {
            Console.WriteLine($"⚠️ Telegram disabled: Invalid token - {ex.Message}");
            _bot = null;
        }
    }

    public async Task SendNotificationAsync(string message)
    {
        if (_bot == null)
        {
            Console.WriteLine($"📱 Telegram (disabled): {message}");
            return;
        }

        try
        {
            var stopwatch = Stopwatch.StartNew();
            
            await _bot.SendTextMessageAsync(
                chatId: _chatId,
                text: message,
                parseMode: Telegram.Bot.Types.Enums.ParseMode.Markdown);

            stopwatch.Stop();
            
            // KPI: <50ms target from requirements
            if (stopwatch.ElapsedMilliseconds > 50)
            {
                Console.WriteLine($"⚠️ Telegram notification took {stopwatch.ElapsedMilliseconds}ms (>50ms target)");
            }

            await Task.CompletedTask;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Telegram notification failed: {ex.Message}");
        }
    }

    public async Task SendOrderNotificationAsync(string orderId, decimal amount, string type)
    {
        var message = $"🔄 *Order Placed*\n" +
                     $"ID: `{orderId}`\n" +
                     $"Type: {type}\n" +
                     $"Amount: {amount}\n" +
                     $"Time: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC";

        await SendNotificationAsync(message);
    }

    public async Task SendTradeNotificationAsync(string tradeId, decimal profit, string symbol)
    {
        var message = profit >= 0 
            ? $"✅ *Trade Closed - Profit*\nID: `{tradeId}`\nSymbol: {symbol}\nProfit: +{profit:F2}"
            : $"❌ *Trade Closed - Loss*\nID: `{tradeId}`\nSymbol: {symbol}\nLoss: {profit:F2}";

        await SendNotificationAsync(message);
    }

    public async Task SendAlertAsync(string alertType, string details)
    {
        var message = $"🚨 *Alert*\n" +
                     $"Type: {alertType}\n" +
                     $"Details: {details}\n" +
                     $"Time: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC";

        await SendNotificationAsync(message);
    }
}
