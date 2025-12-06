namespace Tadaol.Domain.ValueObjects;

public record Price(decimal Value)
{
    public static Price FromDecimal(decimal value)
    {
        if (value < 0)
            throw new ArgumentException("Price cannot be negative", nameof(value));
        return new Price(value);
    }
}
