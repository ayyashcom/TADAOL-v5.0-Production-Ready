# بنية TADAOL التقنية - Clean Architecture

## 🏗️ نظرة عامة على البنية

TADAOL يتبع **Clean Architecture** مع تطبيق كامل لـ **SOLID Principles** و **Domain-Driven Design (DDD)**.

### الطبقات الأساسية

```
┌─────────────────────────────────────────────────────────────┐
│                   Presentation Layer                        │
│  (API Controllers, DTOs, Swagger Documentation)          │
├─────────────────────────────────────────────────────────────┤
│                   Application Layer                        │
│  (CQRS Commands/Queries, Services, Validators)            │
├─────────────────────────────────────────────────────────────┤
│                     Domain Layer                           │
│  (Entities, Value Objects, Domain Services, Events)       │
├─────────────────────────────────────────────────────────────┤
│                Infrastructure Layer                        │
│  (Data Access, External Services, Caching, Logging)      │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 طبقة النطاق (Domain Layer)

### الكيانات الأساسية (Core Entities)

#### 🏗️ كيانات المصادقة (Authentication Entities)
```csharp
// User.cs - المستخدم الأساسي
public class User : IdentityUser
{
    public string FirstName { get; private set; }
    public string LastName { get; private set; }
    public decimal Balance { get; private set; }
    public DateTime CreatedAt { get; private set; }
    public bool IsActive { get; private set; }
}

// Role.cs - أدوار النظام
public class Role : IdentityRole
{
    public string Description { get; private set; }
    public DateTime CreatedAt { get; private set; }
}

// UserRole.cs - ارتباط المستخدم بالدور
public class UserRole : IdentityUserRole<string>
{
    public DateTime AssignedAt { get; private set; }
    public string AssignedBy { get; private set; }
}
```

#### 📊 كيانات التداول (Trading Entities)
```csharp
// Account.cs - حساب التداول
public class Account : AggregateRoot
{
    public string Id { get; private set; }
    public string UserId { get; private set; }
    public string TenantId { get; private set; }
    public string Name { get; private set; }
    public AccountType AccountType { get; private set; }
    public Money Balance { get; private set; }
    public bool AiConsent { get; private set; }

    // Domain Methods
    public void GrantAiConsent() => AiConsent = true;
    public void Withdraw(Money amount) { /* ... */ }
    public void Deposit(Money amount) { /* ... */ }
}

// Trade.cs - صفقة التداول
public class Trade : AggregateRoot
{
    public string Id { get; private set; }
    public string AccountId { get; private set; }
    public string Symbol { get; private set; }
    public TradeType TradeType { get; private set; }
    public Money Amount { get; private set; }
    public decimal Price { get; private set; }
    public DateTime ExecutedAt { get; private set; }
    public TradeStatus Status { get; private set; }
}
```

### القيم (Value Objects)
```csharp
// Money.cs - قيمة المال
public record Money(decimal Amount, string Currency)
{
    public static Money Zero(decimal amount = 0) => new(amount, "USD");
    public static Money FromDecimal(decimal amount, string currency = "USD") => new(amount, currency);
}

// AccountType.cs - أنواع الحسابات
public enum AccountType
{
    Demo = 0,
    Live = 1,
    Islamic = 2,
    Corporate = 3
}
```

---

## 🔧 طبقة التطبيق (Application Layer)

### نمط CQRS (Command Query Responsibility Segregation)

#### الأوامر (Commands)
```csharp
// CreateAccountCommand.cs
public record CreateAccountCommand(
    string UserId,
    string TenantId,
    string Name,
    AccountType AccountType
) : IRequest<AccountDto>;

// CreateAccountHandler.cs
public class CreateAccountHandler : IRequestHandler<CreateAccountCommand, AccountDto>
{
    private readonly IAccountRepository _accountRepository;
    private readonly IUnitOfWork _unitOfWork;

    public async Task<AccountDto> Handle(CreateAccountCommand request, CancellationToken ct)
    {
        var account = new Account(
            Guid.NewGuid().ToString(),
            request.UserId,
            request.TenantId,
            request.Name,
            request.AccountType
        );

        await _accountRepository.AddAsync(account, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return account.ToDto();
    }
}
```

#### الاستعلامات (Queries)
```csharp
// GetAccountByIdQuery.cs
public record GetAccountByIdQuery(Guid Id) : IRequest<AccountDto>;

// GetAccountByIdHandler.cs
public class GetAccountByIdHandler : IRequestHandler<GetAccountByIdQuery, AccountDto>
{
    private readonly IAccountRepository _accountRepository;

    public async Task<AccountDto> Handle(GetAccountByIdQuery request, CancellationToken ct)
    {
        var account = await _accountRepository.GetByIdAsync(request.Id, ct);
        return account?.ToDto();
    }
}
```

---

## 🏗️ طبقة البنية التحتية (Infrastructure Layer)

### الوصول للبيانات (Data Access)

#### Repository Pattern
```csharp
// IAccountRepository.cs
public interface IAccountRepository
{
    Task<Account?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<Account?> GetByUserIdAsync(string userId, CancellationToken ct = default);
    Task<IEnumerable<Account>> GetAllAsync(CancellationToken ct = default);
    Task<Account> AddAsync(Account account, CancellationToken ct = default);
    Task<Account> UpdateAsync(Account account, CancellationToken ct = default);
    Task DeleteAsync(Guid id, CancellationToken ct = default);
    Task<bool> ExistsAsync(Guid id, CancellationToken ct = default);
}

// AccountRepository.cs
public class AccountRepository : IAccountRepository
{
    private readonly TadaolDbContext _context;

    public async Task<Account?> GetByIdAsync(Guid id, CancellationToken ct = default)
    {
        return await _context.Accounts
            .Include(a => a.Trades)
            .FirstOrDefaultAsync(a => a.Id == id.ToString(), ct);
    }
}
```

#### Entity Framework Configuration
```csharp
// AccountConfiguration.cs
public class AccountConfiguration : IEntityTypeConfiguration<Account>
{
    public void Configure(EntityTypeBuilder<Account> builder)
    {
        builder.HasKey(a => a.Id);
        
        builder.Property(a => a.Id)
            .HasMaxLength(36)
            .ValueGeneratedNever();

        builder.Property(a => a.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.Property(a => a.UserId)
            .IsRequired()
            .HasMaxLength(450);

        builder.Property(a => a.Balance)
            .HasConversion(
                v => v.Amount,
                v => new Money(v, "USD")
            );

        builder.HasOne<User>()
            .WithMany()
            .HasForeignKey(a => a.UserId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
```

### الخدمات الخارجية (External Services)

#### Binance Integration
```csharp
// IBinanceService.cs
public interface IBinanceService
{
    Task<OrderResult> PlaceOrderAsync(PlaceOrderRequest request);
    Task<OrderResult> CancelOrderAsync(string symbol, long orderId);
    Task<AccountBalance> GetAccountBalanceAsync();
    Task<IEnumerable<MarketTicker>> GetMarketTickersAsync();
}

// BinanceService.cs
public class BinanceService : IBinanceService
{
    private readonly IBinanceRestClient _binanceClient;
    private readonly ILogger<BinanceService> _logger;

    public async Task<OrderResult> PlaceOrderAsync(PlaceOrderRequest request)
    {
        try
        {
            var result = await _binanceClient.SpotApi.Trading.PlaceOrderAsync(
                symbol: request.Symbol,
                side: request.Side,
                type: request.Type,
                quantity: request.Quantity
            );

            return result.ToOrderResult();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to place order for {Symbol}", request.Symbol);
            throw new BinanceServiceException("Order placement failed", ex);
        }
    }
}
```

---

## 🎛️ طبقة العرض (Presentation Layer)

### API Controllers
```csharp
// AccountsController.cs
[ApiController]
[Route("api/v{version:apiVersion}/[controller]")]
[ApiVersion("1.0")]
public class AccountsController : ControllerBase
{
    private readonly IMediator _mediator;

    [HttpPost]
    public async Task<ActionResult<AccountDto>> CreateAccount(CreateAccountCommand command)
    {
        var result = await _mediator.Send(command);
        return CreatedAtAction(nameof(GetAccount), new { id = result.Id }, result);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<AccountDto>> GetAccount(Guid id)
    {
        var query = new GetAccountByIdQuery(id);
        var result = await _mediator.Send(query);
        return Ok(result);
    }
}
```

### DTOs
```csharp
// AccountDto.cs
public record AccountDto(
    string Id,
    string UserId,
    string Name,
    AccountType AccountType,
    MoneyDto Balance,
    bool AiConsent,
    DateTime CreatedAt
);

// MoneyDto.cs
public record MoneyDto(decimal Amount, string Currency);
```

---

## 🔐 نمط المصادقة والأمان

### JWT Configuration
```csharp
// Program.cs
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidAudience = jwtSettings.Audience,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.Secret))
        };
    });
```

### Authorization Policies
```csharp
// Authorization Setup
builder.Services.AddAuthorization(options =>
{
    options.AddPolicy("CanTrade", policy =>
        policy.RequireRole("Trader", "Admin"));
    
    options.AddPolicy("CanManageAccounts", policy =>
        policy.RequireRole("Admin"));
});
```

---

## 📊 نمط المراقبة والتسجيل

### Health Checks
```csharp
// Health Checks Configuration
builder.Services.AddHealthChecks()
    .AddDbContextCheck<TadaolDbContext>()
    .AddCheck<BinanceHealthCheck>("binance-service")
    .AddCheck<RedisHealthCheck>("redis-cache");
```

### Logging
```csharp
// Structured Logging
logger.LogInformation("Account created successfully. AccountId: {AccountId}, UserId: {UserId}", 
    account.Id, account.UserId);

logger.LogError(ex, "Failed to process trade. TradeId: {TradeId}", trade.Id);
```

---

## 🚀 نمط التخزين المؤقت (Caching)

### Redis Integration
```csharp
// Caching Service
public interface ICacheService
{
    Task<T?> GetAsync<T>(string key, CancellationToken ct = default);
    Task SetAsync<T>(string key, T value, TimeSpan? expiry = null, CancellationToken ct = default);
    Task RemoveAsync(string key, CancellationToken ct = default);
}

public class RedisCacheService : ICacheService
{
    private readonly IDatabase _database;

    public async Task<T?> GetAsync<T>(string key, CancellationToken ct = default)
    {
        var value = await _database.StringGetAsync(key);
        return value.HasValue ? JsonSerializer.Deserialize<T>(value) : default;
    }
}
```

---

## 🔄 نمط الأحداث (Events)

### Domain Events
```csharp
// AccountCreated.cs
public record AccountCreated(Guid AccountId, string UserId, DateTime CreatedAt) : IDomainEvent;

// TradeExecuted.cs
public record TradeExecuted(string TradeId, string AccountId, decimal Amount, decimal Price) : IDomainEvent;
```

### Event Handlers
```csharp
// AccountCreatedHandler.cs
public class AccountCreatedHandler : INotificationHandler<AccountCreated>
{
    private readonly INotificationService _notificationService;

    public async Task Handle(AccountCreated notification, CancellationToken ct)
    {
        await _notificationService.SendAccountCreatedNotification(
            notification.AccountId, 
            notification.UserId
        );
    }
}
```

---

## 📈 المقاييس والأداء

### Performance Patterns
```csharp
// Connection Pooling
optionsBuilder.UseNpgsql(connectionString, npgsqlOptions =>
{
    npgsqlOptions.EnableRetryOnFailure(maxRetryCount: 3);
    npgsqlOptions.CommandTimeout(30);
});

// Async/Await Pattern
public async Task<IEnumerable<Account>> GetActiveAccountsAsync(CancellationToken ct = default)
{
    return await _context.Accounts
        .Where(a => a.IsActive)
        .AsNoTracking()
        .ToListAsync(ct);
}
```

---

## 🎯 أفضل الممارسات

### SOLID Principles
- **Single Responsibility**: كل كلاس له مسؤولية واحدة
- **Open/Closed**: مفتوح للتمديد، مغلق للتعديل
- **Liskov Substitution**: يمكن استبدال الكلاسات الفرعية
- **Interface Segregation**: واجهات صغيرة ومحددة
- **Dependency Inversion**: الاعتماد على التجريدات

### DDD Patterns
- **Aggregate Root**: كيان رئيسي يتحكم في التجميع
- **Value Objects**: كائنات قيم غير قابلة للتغيير
- **Domain Services**: خدمات خاصة بالنطاق
- **Repositories**: طبقة تجريد للوصول للبيانات
- **Unit of Work**: إدارة المعاملات

---

**بنية TADAOL - مصممة للنمو والتطوير المستمر**

*مبنية على أفضل الممارسات التقنية مع التركيز على الأداء والأمان والقابلية للصيانة* 🏗️
