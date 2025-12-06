using Microsoft.EntityFrameworkCore.Storage.ValueConversion;
using Tadaol.Domain.ValueObjects;

namespace Tadaol.Infrastructure.Persistence;

public class MoneyConverter : ValueConverter<Money, string>
{
    public MoneyConverter() : base(
        v => ConvertToProvider(v),
        s => ConvertFromProvider(s))
    {
    }

    private static string ConvertToProvider(Money money)
    {
        return $"{money.Amount}|{money.Currency}";
    }

    private static Money ConvertFromProvider(string value)
    {
        if (string.IsNullOrEmpty(value))
            return new Money(0, "USD");

        var parts = value.Split('|', 2);
        if (parts.Length != 2)
            return new Money(0, "USD");

        if (decimal.TryParse(parts[0], out var amount))
            return new Money(amount, parts[1]);
        
        return new Money(0, "USD");
    }
}
