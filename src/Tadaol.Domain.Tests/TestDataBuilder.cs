using Bogus;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Enums;

namespace Tadaol.Domain.Tests
{
    /// <summary>
    /// Builder for creating test data using Bogus
    /// </summary>
    public static class TestDataBuilder
    {
        private static readonly Faker _faker = new Faker();

        public static Order BuildOrder(Guid? accountId = null, Guid? userId = null)
        {
            var order = new Order(accountId ?? Guid.NewGuid())
            {
                Id = Guid.NewGuid(),
                UserId = userId ?? Guid.NewGuid(),
                Symbol = _faker.Random.String2(3).ToUpper() + _faker.Random.String2(3).ToUpper(),
                OrderSide = _faker.PickRandom<OrderSide>(),
                OrderType = _faker.PickRandom<OrderType>(),
                Quantity = _faker.Random.Decimal(0.001m, 1000m),
                Price = new Price(_faker.Random.Decimal(1000m, 100000m)),
                Status = OrderStatus.Pending,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            return order;
        }

        public static Account BuildAccount(Guid? userId = null)
        {
            var account = new Account(
                userId ?? Guid.NewGuid(),
                _faker.Company.CompanyName(),
                Money.Zero)
            {
                Id = Guid.NewGuid(),
                IsEnabled = true,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            return account;
        }

        public static Position BuildPosition(Guid? accountId = null)
        {
            var position = new Position(accountId ?? Guid.NewGuid())
            {
                Id = Guid.NewGuid(),
                Symbol = _faker.Random.String2(3).ToUpper() + _faker.Random.String2(3).ToUpper(),
                Quantity = _faker.Random.Decimal(-1000m, 1000m),
                AveragePrice = new Price(_faker.Random.Decimal(1000m, 100000m)),
                CurrentPrice = new Price(_faker.Random.Decimal(1000m, 100000m)),
                Status = PositionStatus.Open,
                Side = _faker.Random.Decimal(0, 1) > 0.5m ? PositionSide.Long : PositionSide.Short,
                UnrealizedPnL = Money.Zero,
                RealizedPnL = Money.Zero,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            return position;
        }

        public static Trade BuildTrade(Guid? orderId = null, Guid? accountId = null)
        {
            var trade = new Trade(orderId ?? Guid.NewGuid(), accountId ?? Guid.NewGuid())
            {
                Id = Guid.NewGuid(),
                Symbol = _faker.Random.String2(3).ToUpper() + _faker.Random.String2(3).ToUpper(),
                Quantity = _faker.Random.Decimal(0.001m, 1000m),
                Price = new Price(_faker.Random.Decimal(1000m, 100000m)),
                Fee = new Money(_faker.Random.Decimal(0m, 100m), "USD"),
                Side = _faker.PickRandom<OrderSide>(),
                TradeTime = DateTime.UtcNow,
                ExternalTradeId = _faker.Random.String2(20),
                CreatedAt = DateTime.UtcNow
            };

            return trade;
        }

        public static User BuildUser()
        {
            var user = new User(
                _faker.Internet.Email(),
                _faker.Random.String2(20, 30), // username
                _faker.Random.String2(8, 16)) // password hash simulation
            {
                Id = Guid.NewGuid(),
                FirstName = _faker.Name.FirstName(),
                LastName = _faker.Name.LastName(),
                IsEnabled = true,
                Role = UserRole.User,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            return user;
        }

        public static AiAction BuildAiAction(Guid? accountId = null)
        {
            var action = new AiAction(accountId ?? Guid.NewGuid())
            {
                Id = Guid.NewGuid(),
                ActionType = "Buy", // Using string instead of enum
                ActionData = _faker.Lorem.Sentence(),
                Status = "Pending", // Using string instead of enum
                Symbol = _faker.Random.String2(3).ToUpper() + _faker.Random.String2(3).ToUpper(),
                Confidence = _faker.Random.Decimal(0.5m, 1.0m),
                ExpectedOutcome = _faker.Lorem.Sentence(),
                ActualOutcome = null,
                CreatedAt = DateTime.UtcNow,
                ProcessedAt = null
            };

            return action;
        }

        public static Money BuildMoney(decimal? amount = null, string? currency = null)
        {
            return new Money(amount ?? _faker.Random.Decimal(0, 100000m), currency ?? "USD");
        }

        public static Price BuildPrice(decimal? value = null)
        {
            return new Price(value ?? _faker.Random.Decimal(1000m, 100000m));
        }

        public static Percentage BuildPercentage(decimal? value = null)
        {
            return new Percentage(value ?? _faker.Random.Decimal(0m, 1m));
        }

        public static List<Order> BuildOrders(int count, Guid? accountId = null, Guid? userId = null)
        {
            return Enumerable.Range(0, count)
                .Select(_ => BuildOrder(accountId, userId))
                .ToList();
        }

        public static List<Trade> BuildTrades(int count, Guid? orderId = null, Guid? accountId = null)
        {
            return Enumerable.Range(0, count)
                .Select(_ => BuildTrade(orderId, accountId))
                .ToList();
        }

        public static List<Position> BuildPositions(int count, Guid? accountId = null)
        {
            return Enumerable.Range(0, count)
                .Select(_ => BuildPosition(accountId))
                .ToList();
        }

        public static MarketData BuildMarketData()
        {
            return new MarketData
            {
                Id = Guid.NewGuid(),
                Symbol = _faker.Random.String2(3).ToUpper() + _faker.Random.String2(3).ToUpper(),
                Open = _faker.Random.Decimal(1000m, 100000m),
                High = _faker.Random.Decimal(1000m, 100000m),
                Low = _faker.Random.Decimal(1000m, 100000m),
                Close = _faker.Random.Decimal(1000m, 100000m),
                Volume = _faker.Random.Decimal(100m, 1000000m),
                Timestamp = DateTime.UtcNow,
                Interval = _faker.PickRandom<string>("1m", "5m", "15m", "1h", "4h", "1d"),
                CreatedAt = DateTime.UtcNow
            };
        }
    }

    /// <summary>
    /// Extensions for test data builders
    /// </summary>
    public static class TestDataExtensions
    {
        public static Order WithStatus(this Order order, OrderStatus status)
        {
            order.Status = status;
            return order;
        }

        public static Order WithQuantity(this Order order, decimal quantity)
        {
            order.Quantity = quantity;
            return order;
        }

        public static Order WithPrice(this Order order, decimal price)
        {
            order.Price = new Price(price);
            return order;
        }

        public static Account WithBalance(this Account account, decimal balance)
        {
            account.Balance = new Money(balance, "USD");
            return account;
        }

        public static Position WithQuantity(this Position position, decimal quantity)
        {
            position.Quantity = quantity;
            return position;
        }

        public static Position WithStatus(this Position position, PositionStatus status)
        {
            position.Status = status;
            return position;
        }

        public static User WithRole(this User user, UserRole role)
        {
            user.Role = role;
            return user;
        }

        public static User WithEmail(this User user, string email)
        {
            user.Email = email;
            return user;
        }
    }
}
