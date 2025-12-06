using System;
using System.Threading.Tasks;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Tadaol.Infrastructure.Services;

namespace Tadaol.Backtest
{
    public class Program
    {
        public static async Task Main(string[] args)
        {
            var host = Host.CreateDefaultBuilder(args)
                .ConfigureServices((context, services) =>
                {
                    services.AddLogging(builder => builder.AddConsole());
                    services.AddScoped<BacktestService>();
                })
                .Build();

            var backtestService = host.Services.GetRequiredService<BacktestService>();
            
            Console.WriteLine("🚀 Starting TADAOL Backtest Engine");
            Console.WriteLine("=================================");
            
            var result = await backtestService.RunBacktestAsync(new BacktestParameters
            {
                StartDate = DateTime.Parse("2024-01-01"),
                EndDate = DateTime.Parse("2024-12-31"),
                Symbol = "BTCUSDT",
                InitialCapital = 10000,
                LogLevel = "Info"
            });
            
            Console.WriteLine("\n📊 BACKTEST RESULTS");
            Console.WriteLine("===================");
            Console.WriteLine($"Total Return: {result.TotalReturn:P2}");
            Console.WriteLine($"Win Rate: {result.WinRate:P2}");
            Console.WriteLine($"Max Drawdown: {result.MaxDrawdown:P2}");
            Console.WriteLine($"Sharpe Ratio: {result.SharpeRatio:F2}");
            Console.WriteLine($"Total Trades: {result.TotalTrades}");
            Console.WriteLine($"Profitable Trades: {result.ProfitableTrades}");
            Console.WriteLine($"Loss Trades: {result.LossTrades}");
            Console.WriteLine($"Average Win: ");
            Console.WriteLine($"Average Loss: ");
            Console.WriteLine($"Profit Factor: {result.ProfitFactor:F2}");
            
            // Performance metrics
            Console.WriteLine("\n⚡ PERFORMANCE METRICS");
            Console.WriteLine("====================");
            Console.WriteLine($"Execution Time: {result.ExecutionTime.TotalMilliseconds:F0}ms");
            Console.WriteLine($"Signals Processed: {result.SignalsProcessed}");
            Console.WriteLine($"Orders Executed: {result.OrdersExecuted}");
            
            // Risk metrics
            Console.WriteLine("\n🛡️  RISK METRICS");
            Console.WriteLine("================");
            Console.WriteLine($"VaR (95%): ");
            Console.WriteLine($"Expected Shortfall: ");
            Console.WriteLine($"Beta: {result.Beta:F2}");
            Console.WriteLine($"Alpha: {result.Alpha:F2}");
            
            Console.WriteLine("\n✅ Backtest completed successfully!");
        }
    }
    
    public class BacktestParameters
    {
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public string Symbol { get; set; } = string.Empty;
        public decimal InitialCapital { get; set; }
        public string LogLevel { get; set; } = "Info";
    }
    
    public class BacktestResult
    {
        public decimal TotalReturn { get; set; }
        public decimal WinRate { get; set; }
        public decimal MaxDrawdown { get; set; }
        public decimal SharpeRatio { get; set; }
        public int TotalTrades { get; set; }
        public int ProfitableTrades { get; set; }
        public int LossTrades { get; set; }
        public decimal AverageWin { get; set; }
        public decimal AverageLoss { get; set; }
        public decimal ProfitFactor { get; set; }
        public TimeSpan ExecutionTime { get; set; }
        public int SignalsProcessed { get; set; }
        public int OrdersExecuted { get; set; }
        public decimal ValueAtRisk { get; set; }
        public decimal ExpectedShortfall { get; set; }
        public decimal Beta { get; set; }
        public decimal Alpha { get; set; }
    }
}
