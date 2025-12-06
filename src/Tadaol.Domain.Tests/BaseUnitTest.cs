using AutoFixture;
using AutoFixture.Xunit2;
using Xunit;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Tests
{
    /// <summary>
    /// Base class for all unit tests providing AutoFixture configuration
    /// </summary>
    public abstract class BaseUnitTest : IClassFixture<TestFixture>
    {
        protected readonly IFixture Fixture;
        protected readonly TestFixture TestFixture;

        protected BaseUnitTest(TestFixture testFixture)
        {
            TestFixture = testFixture;
            Fixture = new Fixture();
            
            // Configure AutoFixture to avoid circular references
            Fixture.Behaviors.Add(new OmitOnRecursionBehavior());
            
            // Customize common value objects
            Fixture.Customize<Money>(c => c.FromFactory(() => new Money(1000m, "USD")));
            Fixture.Customize<Price>(c => c.FromFactory(() => new Price(50000m)));
            Fixture.Customize<Percentage>(c => c.FromFactory(() => new Percentage(0.01m)));
            
            // Customize enums to use random values
            Fixture.Customize<OrderStatus>(c => c.FromFactory(() => Fixture.Create<OrderStatus>()));
            Fixture.Customize<OrderSide>(c => c.FromFactory(() => Fixture.Create<OrderSide>()));
            Fixture.Customize<OrderType>(c => c.FromFactory(() => Fixture.Create<OrderType>()));
        }
    }

    /// <summary>
    /// Test fixture for shared test data and configuration
    /// </summary>
    public class TestFixture
    {
        public TestFixture()
        {
            // Initialize any shared test data here
        }
    }
}
