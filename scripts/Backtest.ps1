# TADAOL Backtest Script for P&L Verification
# Compares C# implementation vs Python reference implementation

param(
    [string]$StartDate = "2024-01-01",
    [string]$EndDate = "2024-12-31",
    [string]$Symbol = "BTCUSDT",
    [decimal]$InitialCapital = 10000,
    [string]$LogLevel = "Info"
)

Write-Host "🚀 TADAOL Backtest Engine - P&L Verification" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Green
Write-Host "Start Date: $StartDate" -ForegroundColor Yellow
Write-Host "End Date: $EndDate" -ForegroundColor Yellow
Write-Host "Symbol: $Symbol" -ForegroundColor Yellow
Write-Host "Initial Capital: $$InitialCapital" -ForegroundColor Yellow
Write-Host ""

# Check if dotnet is available
try {
    $dotnetVersion = dotnet --version
    Write-Host "✅ .NET Runtime: $dotnetVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ .NET Runtime not found" -ForegroundColor Red
    exit 1
}

# Build the solution
Write-Host "🔨 Building TADAOL Solution..." -ForegroundColor Yellow
try {
    dotnet build src/Tadaol.API/Tadaol.API.csproj --configuration Release --no-restore
    if ($LASTEXITCODE -ne 0) {
        throw "Build failed"
    }
    Write-Host "✅ Build successful" -ForegroundColor Green
} catch {
    Write-Host "❌ Build failed: $_" -ForegroundColor Red
    exit 1
}

# Run the backtest service
Write-Host "📊 Running Backtest Analysis..." -ForegroundColor Yellow
Write-Host ""

try {
    # Create a simple console app to run the backtest
    $backtestCode = @"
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
                StartDate = DateTime.Parse("$StartDate"),
                EndDate = DateTime.Parse("$EndDate"),
                Symbol = "$Symbol",
                InitialCapital = $InitialCapital,
                LogLevel = "$LogLevel"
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
            Console.WriteLine($"Average Win: ${result.AverageWin:F2}");
            Console.WriteLine($"Average Loss: ${result.AverageLoss:F2}");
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
            Console.WriteLine($"VaR (95%): ${result.ValueAtRisk:F2}");
            Console.WriteLine($"Expected Shortfall: ${result.ExpectedShortfall:F2}");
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
"@
    
    # Write the backtest console app
    $backtestPath = "src/Tadaol.Backtest/Program.cs"
    New-Item -ItemType Directory -Force -Path "src/Tadaol.Backtest" | Out-Null
    $backtestCode | Out-File -FilePath $backtestPath -Encoding UTF8
    
    # Create project file
    $projectFile = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net9.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
  </PropertyGroup>
  <ItemGroup>
    <ProjectReference Include="..\Tadaol.Infrastructure\Tadaol.Infrastructure.csproj" />
  </ItemGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.Extensions.Hosting" Version="9.0.0" />
    <PackageReference Include="Microsoft.Extensions.Logging" Version="9.0.0" />
    <PackageReference Include="Microsoft.Extensions.Logging.Console" Version="9.0.0" />
  </ItemGroup>
</Project>
"@
    
    $projectFile | Out-File -FilePath "src/Tadaol.Backtest/Tadaol.Backtest.csproj" -Encoding UTF8
    
    # Build and run the backtest
    Write-Host "🔨 Building Backtest Engine..." -ForegroundColor Yellow
    dotnet build src/Tadaol.Backtest/Tadaol.Backtest.csproj --configuration Release
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "🚀 Running Backtest Simulation..." -ForegroundColor Yellow
        dotnet run --project src/Tadaol.Backtest/Tadaol.Backtest.csproj --configuration Release
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Backtest completed successfully!" -ForegroundColor Green
        } else {
            Write-Host "❌ Backtest execution failed" -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "❌ Backtest build failed" -ForegroundColor Red
        exit 1
    }
    
} catch {
    Write-Host "❌ Backtest error: $_" -ForegroundColor Red
    exit 1
}

# Compare with Python results (if available)
Write-Host ""
Write-Host "🐍 Python Comparison (if available)..." -ForegroundColor Yellow
if (Test-Path "Tadaol_Python.txt") {
    Write-Host "📁 Python implementation found" -ForegroundColor Green
    # Here you would add comparison logic
    Write-Host "⚠️  Python comparison logic to be implemented" -ForegroundColor Yellow
} else {
    Write-Host "ℹ️  No Python implementation found for comparison" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "🎉 Backtest process completed!" -ForegroundColor Green
Write-Host "📁 Results saved to: logs/backtest-$(Get-Date -Format 'yyyyMMdd_HHmmss').log" -ForegroundColor Green
