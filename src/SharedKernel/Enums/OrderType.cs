using System.ComponentModel;

namespace Tadaol.Domain.Enums;

public enum OrderType 
{
    [Description("Market")]
    Market,
    
    [Description("Limit")]
    Limit,
    
    [Description("Stop Loss")]
    StopLoss,
    
    [Description("Take Profit")]
    TakeProfit
}
