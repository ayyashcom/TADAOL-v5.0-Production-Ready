namespace Tadaol.Infrastructure.Settings;

public class PaperTradingSettings
{
    public bool Enabled { get; set; } = true;
    public decimal InitialBalance { get; set; } = 10000;
    public string Currency { get; set; } = "USDT";
    public bool MockOrders { get; set; } = true;
    public bool MockPrices { get; set; } = true;
}
