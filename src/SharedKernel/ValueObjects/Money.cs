namespace Tadaol.Domain.ValueObjects;

public record Money(decimal Amount, string Currency = "USD") 
{ 
    public static Money operator +(Money a, Money b) => new(a.Amount + b.Amount, a.Currency);
    public static Money operator -(Money a, Money b) => new(a.Amount - b.Amount, a.Currency);
    public static Money operator *(Money a, decimal multiplier) => new(a.Amount * multiplier, a.Currency);
    public static Money operator /(Money a, decimal divisor) => new(a.Amount / divisor, a.Currency);
}
