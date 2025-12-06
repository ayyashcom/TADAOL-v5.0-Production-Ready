namespace Tadaol.Domain.ValueObjects;

public record Percentage(double Value) 
{ 
    public static Percentage FromDecimal(decimal val) => new((double)val);
    public static Percentage FromDouble(double val) => new(val);
}
