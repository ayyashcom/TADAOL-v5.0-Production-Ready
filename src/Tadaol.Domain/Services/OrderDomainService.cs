using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Domain.Services;

public class OrderDomainService
{
    public virtual bool IsValidOrder(Order order)
    {
        if (order == null)
            return false;
        
        // From Python RiskManager: Basic validation
        if (order.Price.Value <= 0)
            return false;
        
        if (order.Quantity <= 0)
            return false;
        
        // Additional business rules
        if (order.AccountId == Guid.Empty)
            return false;
        
        return true;
    }

    public virtual bool CanPlaceOrder(Account account, Order order)
    {
        if (account == null || order == null)
            return false;
        
        // Check if account has sufficient balance
        var orderValue = order.GetValue();
        if (!account.CanPlaceOrder(orderValue))
            return false;
        
        // Check AI consent for automated orders
        if (!account.AiConsent)
            return false;
        
        return true;
    }

    public decimal CalculateOrderValue(Order order)
    {
        if (order == null)
            return 0;
        
        return order.GetValue();
    }

    public bool IsMarketOrder(Order order)
    {
        return order != null && order.Price.Value == 0;
    }
}
