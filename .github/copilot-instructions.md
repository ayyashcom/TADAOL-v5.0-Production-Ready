# Copilot Instructions - TADAOL Trading Platform v5.0

🧭 **AI Agent Guide for Productive Development**

---

## 🎯 Project Overview

**TADAOL** is an advanced **AI-powered trading platform** built with **Clean Architecture** using .NET 9.0, EF Core, and React. The platform executes trading strategies with <100ms latency, manages multi-tenant portfolios, and integrates AI signal generation with Telegram notifications.

### Key Constraints
- **All responses in Arabic** (per project.rules.md Rule #1)
- **Single Source of Truth (SSOT)**: SQL Server database only (`tadaol_db`)
- **Architecture**: Clean Architecture + DDD + CQRS
- **KPIs**: >15% annual return, <100ms trade execution, >85% signal accuracy, >90% test coverage
- **Tech Stack**: .NET 9.0 (C#), EF Core with SQL Server, xUnit tests, MediatR (CQRS)

---

## 📁 Critical Project Structure

```
src/
├── Tadaol.Domain/              ← DDD aggregates, entities, value objects, domain events
│   ├── Entities/               ← Order, Trade, Position, Account, User, Tenant
│   ├── ValueObjects/           ← Money, Price, OrderSide, OrderStatus
│   ├── Enums/                  ← Trading enums (OrderType, TradeDirection)
│   └── Services/               ← Domain services (RiskCalculation, etc.)
├── Tadaol.Application/         ← CQRS commands/queries, business logic, DTOs
│   ├── Commands/               ← IRequest<T> handlers for state changes
│   ├── Queries/                ← IRequest<T> handlers for reads
│   ├── Behaviors/              ← MediatR pipeline (validation, logging, transactions)
│   ├── Services/               ← Application services (orchestration)
│   └── Validators/             ← FluentValidation rules
├── Tadaol.Infrastructure/      ← Data access, external services, configuration
│   ├── Persistence/            ← TadaolDbContext, repository implementations
│   ├── Migrations/             ← EF Core migrations (append-only, immutable)
│   ├── Services/               ← Binance API, email, background jobs
│   └── ExternalServices/       ← Third-party integrations
├── Tadaol.AI/                  ← ML.NET models, signal generation
├── Tadaol.API/                 ← ASP.NET Core host, dependency injection, health checks
└── tests/                       ← xUnit tests (Domain.Tests, Application.Tests, etc.)
```

---

## 🏗️ Architecture Patterns

### 1. **Clean Architecture + DDD**
- **Domain Layer** (Tadaol.Domain): Pure business logic, no external dependencies
  - Rich entities with validation (e.g., `Order` enforces state transitions)
  - Value objects for Money/Price with invariant checks
  - Domain events for audit trails
- **Application Layer** (Tadaol.Application): CQRS + handlers
  - Commands = state changes → wrapped in transactions
  - Queries = reads → cached when appropriate
  - Validators run before handlers via MediatR pipeline behavior
- **Infrastructure Layer** (Tadaol.Infrastructure): Data access, external calls
  - Repository pattern for persistence
  - Configuration from environment variables only (no hardcodes)
- **Presentation Layer** (Tadaol.API): Controllers and health checks
  - Minimal logic; delegates to MediatR handlers

### 2. **CQRS (Command Query Responsibility Segregation)**
All business operations flow through **MediatR**:
```csharp
// Command example (state change)
public class EvaluateSignalAndPlaceOrderCommand : IRequest<Guid>
{
    public Guid AiActionId { get; set; }
    public SignalDto Signal { get; set; }
}

// Handler implements IRequestHandler<TCommand, TResponse>
public class EvaluateSignalAndPlaceOrderHandler 
    : IRequestHandler<EvaluateSignalAndPlaceOrderCommand, Guid>
{
    public async Task<Guid> Handle(/*...*/) => /* execute trade */;
}

// Query example (read-only)
public class GetAccountBalanceQuery : IRequest<decimal> { }
public class GetAccountBalanceHandler 
    : IRequestHandler<GetAccountBalanceQuery, decimal> { }

// In controller:
var orderId = await _mediator.Send(new EvaluateSignalAndPlaceOrderCommand { /*...*/ });
```

### 3. **Database Configuration**
- **DbContext**: `Tadaol.Infrastructure.Persistence.TadaolDbContext`
- **Connection String**: Environment variable `DB_CONNECTION`
- **Provider**: SQL Server (configured in `OnConfiguring()` method)
- **Migrations**: `src/Tadaol.Infrastructure/Migrations/` (append-only, managed via `dotnet ef`)

**Current Migration**: `20251129021750_InitialCreate` (21 tables for trading domain)

**Key Entities**:
- `Tenant` (multi-tenancy support)
- `User`, `Account` (user & portfolio management)
- `Order`, `Trade`, `Position` (trading core)
- `AiAction` (AI signal approvals)
- `TradeAudit`, `MarketData` (audit & analytics)
- `StrategySettings`, `IndicatorSettings` (configuration)

### 4. **Dependency Injection in Program.cs**
`Tadaol.API/Program.cs` registers all services in order:
1. **Logging** (Serilog) — must be first for diagnostics
2. **Configuration** — environment variables & appsettings
3. **Database** — DbContext with EF Core
4. **Authentication** — JWT with JwtBearer
5. **MediatR** — auto-register commands/queries/handlers from assemblies
6. **FluentValidation** — attach to MediatR pipeline
7. **Repositories** — register IRepository implementations
8. **Domain Services** — business logic services
9. **External Services** — Binance API, Telegram, email
10. **Controllers** — API endpoints

**Pattern**: Always inject via interfaces; never hardcode implementations.

---

## 🚀 Critical Development Workflows

### Database Changes
1. **Modify domain entity** (Tadaol.Domain/Entities/YourEntity.cs)
2. **Update DbContext** (add DbSet or modify configuration in OnModelCreating)
3. **Create migration**:
   ```powershell
   cd src/Tadaol.Infrastructure
   dotnet ef migrations add YourMigrationName -c TadaolDbContext
   ```
4. **Apply migration** (runs automatically on API startup via `context.Database.Migrate()`)
5. **Test**: Run `dotnet test` to verify no regressions

### Adding a New Command
1. Define command in `Tadaol.Application/Commands/YourCommand.cs`:
   ```csharp
   public class YourCommand : IRequest<YourResult> { }
   ```
2. Create handler in `Tadaol.Application/Commands/Handlers/YourCommandHandler.cs`
3. Add validator in `Tadaol.Application/Validators/YourCommandValidator.cs`
4. Register in `Program.cs` (auto-discovery via MediatR assembly scan)
5. Test in `tests/Tadaol.Application.Tests/`
6. Expose via controller or API endpoint

### Building & Testing
```powershell
# Build solution
dotnet build

# Run all tests (xUnit)
dotnet test

# Run specific test class
dotnet test --filter "ClassName=YourTests"

# Run with coverage (requires coverlet)
dotnet test /p:CollectCoverage=true

# Health check
curl http://localhost:7001/health
```

---

## 🔗 Integration Points & Data Flows

### Trading Execution Flow
```
1. AI Signal Generated (Tadaol.AI/Services)
   ↓
2. Create AiAction (Domain entity)
   ↓
3. Send EvaluateSignalAndPlaceOrderCommand (MediatR)
   ↓
4. Validate signal against Account risk limits (Domain service)
   ↓
5. Create Order entity, save to DB via Repository
   ↓
6. Execute via Binance API (ExternalServices)
   ↓
7. Update Order status, create Trade audit log
   ↓
8. Send Telegram notification
```

### Multi-Tenancy
- **Tenant entity** as root aggregate
- All users/accounts filtered by `TenantId`
- JWT claims include tenant ID for authorization
- Queries automatically scoped to current tenant via middleware

### Audit Logging
- `TradeAudit` table tracks all state changes (immutable append-only)
- `AiAction` table records all AI decisions for compliance
- Domain events trigger audit events via `TradeAuditService`

---

## 🧪 Testing Conventions

### Test Structure (per TADAOL rules: >90% coverage)
```csharp
// tests/Tadaol.Application.Tests/EvaluateSignalAndPlaceOrderHandlerTests.cs
public class EvaluateSignalAndPlaceOrderHandlerTests
{
    // Arrange: Setup test data
    // Act: Execute handler
    // Assert: Verify side effects (DB state, events, etc.)
    
    [Fact]
    public async Task Handle_WithValidSignal_PlacesOrder()
    {
        // Arrange
        var handler = new EvaluateSignalAndPlaceOrderHandler(_mockRepository);
        var command = new EvaluateSignalAndPlaceOrderCommand { /*...*/ };
        
        // Act
        var orderId = await handler.Handle(command, CancellationToken.None);
        
        // Assert
        Assert.NotEqual(Guid.Empty, orderId);
        // Verify DB state via repository mock or in-memory context
    }
}
```

### Key Test Files
- `tests/Tadaol.Domain.Tests/` — Entity behavior, value object invariants
- `tests/Tadaol.Application.Tests/` — Command/query handlers, CQRS logic
- `tests/Tadaol.Infrastructure.Tests/` — Repository, EF Core, migrations
- `tests/Tadaol.AI.Tests/` — Signal generation, ML.NET model accuracy

---

## 📋 Project-Specific Conventions

### 1. **No Hardcoded Configuration**
- Connection strings, API keys, thresholds → environment variables only
- Read via `IConfiguration` or environment in `Program.cs`
- Example: `Environment.GetEnvironmentVariable("DB_CONNECTION")`

### 2. **File Naming & Organization**
- **Commands**: `src/Tadaol.Application/Commands/YourCommand.cs` + `Handlers/YourCommandHandler.cs`
- **Queries**: `src/Tadaol.Application/Queries/YourQuery.cs` + `Handlers/YourQueryHandler.cs`
- **Entities**: `src/Tadaol.Domain/Entities/YourEntity.cs` (immutable properties, private setters)
- **ValueObjects**: `src/Tadaol.Domain/ValueObjects/YourValueObject.cs` (equality by value)
- **Migrations**: Auto-generated in `src/Tadaol.Infrastructure/Migrations/` (DO NOT EDIT by hand)

### 3. **Entity Design (Domain-Driven)**
```csharp
public class Order
{
    public Guid Id { get; private set; } // Private setter = aggregate root
    public Guid AccountId { get; private set; }
    public OrderStatus Status { get; private set; }
    
    // Constructor validates invariants
    public Order(Guid accountId, OrderType type, Price price, decimal qty)
    {
        if (accountId == Guid.Empty) throw new ArgumentException(/*...*/);
        // ... more validations
        AccountId = accountId;
    }
    
    // Methods enforce state transitions
    public void Fill() { if (Status != OrderStatus.Pending) throw; Status = OrderStatus.Filled; }
    public void Cancel() { if (Status != OrderStatus.Pending) throw; Status = OrderStatus.Cancelled; }
}
```

### 4. **MediatR Pipeline Behaviors** (in `Tadaol.Application/Behaviors/`)
- **Validation**: `ValidationBehavior` runs FluentValidation before handler
- **Transaction**: `TransactionBehavior` wraps commands in DbContext transaction
- **Logging**: Built-in via Serilog (configured in Program.cs)
- **Performance**: Log latency for KPI monitoring (<100ms threshold)

### 5. **Repository Pattern**
- Interface: `src/Tadaol.Infrastructure/Persistence/Repositories/IYourRepository.cs`
- Implementation: `src/Tadaol.Infrastructure/Persistence/Repositories/YourRepository.cs`
- Always: Inject `IYourRepository` in handlers, not `DbContext` directly
- Exception: DbContext injected in queries for read-only access

### 6. **Error Handling & Validation**
- **Validation errors**: FluentValidation + MediatR behavior (returns 400 Bad Request)
- **Business logic errors**: Throw domain exceptions (e.g., `InvalidOrderStateException`)
- **API responses**: Standardized error format with error codes (see controllers)
- **No try-catch in handlers**: Let MediatR pipeline handle exceptions

### 7. **Logging Standards**
```csharp
using Serilog;

logger.Information("Processing order {OrderId} for account {AccountId}", orderId, accountId);
logger.Warning("Signal confidence below threshold: {Confidence}", confidence);
logger.Error(ex, "Failed to execute order {OrderId}", orderId);
```

### 8. **Response Serialization**
- Commands return domain IDs (for location headers)
- Queries return DTOs (flattened, no sensitive data)
- Always use camelCase for JSON (handled by ASP.NET defaults)

---

## 🔐 Key Files to Reference

| File | Purpose |
|------|---------|
| `.clinerules/project.rules.md` | **Mandatory rules** (SSOT, testing, logging, no duplication) |
| `.clinerules/agent.md` | AI agent behavior expectations |
| `.clinerules/vision.md` | Project KPIs and architecture decisions |
| `progress.txt` | Session tracking (append-only, no edits) |
| `CHANGELOG.md` | User-facing release notes (Keep a Changelog format) |
| `docs/` | Technical & user documentation (organized hierarchically) |
| `conversion_log.txt` | Detailed phase-by-phase execution log |

---

## 🎬 Before Starting Any Task

1. ✅ **Read project.rules.md** — Confirm SSOT, testing requirements, logging
2. ✅ **Check progress.txt** — Resume incomplete sessions, log your task
3. ✅ **Verify DB schema** — `dotnet ef dbcontext info` or inspect TadaolDbContext.cs
4. ✅ **Review existing patterns** — Search for similar handlers/entities before creating new ones
5. ✅ **Confirm no duplication** — Use `grep "ClassName" src/` to find existing implementations
6. ✅ **Run tests first** — Establish baseline before changes: `dotnet test`

---

## 📊 Performance & KPI Gates

| Metric | Target | How to Verify |
|--------|--------|---------------|
| API latency | <100ms | Serilog logs include handler execution time |
| Trade execution | <100ms | Check `EvaluateSignalAndPlaceOrderHandler` duration |
| Signal accuracy | >85% | Backtesting via `Tadaol.Backtest` project |
| Test coverage | >90% | `dotnet test /p:CollectCoverage=true` |
| Annual return | >15% | `scripts/validate-kpis.ps1` |
| Uptime | 99.9% | Health checks at `/health` and `/health/ready` |

---

## ⚠️ Common Pitfalls & Solutions

| Issue | Root Cause | Fix |
|-------|-----------|-----|
| "Pending model changes" warning | DbContext modified but no migration | `dotnet ef migrations add` → review → apply |
| Migration conflicts | Multiple migrations with same timestamp | Delete stray files, use `dotnet ef migrations remove` |
| Unit test fails on DB access | Tests using real DbContext | Use in-memory provider or mock IRepository |
| Hardcoded connection string | Dev shortcuts | Use `Environment.GetEnvironmentVariable()` always |
| Duplicate handler logic | Copy-paste errors | Extract shared logic to base class or domain service |
| Slow query in handler | N+1 queries or missing indexes | Use `.Include()` in LINQ, check query logs |
| Telegram notifications not sending | API key missing or wrong | Verify `TELEGRAM_BOT_TOKEN` env var + retry logic |

---

## 🎯 Decision Tree for Adding Features

```
Is it a state change (create/update/delete)?
├─ YES → Create Command + Handler in Tadaol.Application/Commands/
│        Add validation in Tadaol.Application/Validators/
│        Register in Program.cs via MediatR
│        Test in tests/Tadaol.Application.Tests/
│
└─ NO (read-only) → Create Query + Handler in Tadaol.Application/Queries/
                    Consider caching for performance
                    Test in tests/Tadaol.Application.Tests/

Does it require a new entity or table?
├─ YES → Define Entity in Tadaol.Domain/Entities/
│        Configure in TadaolDbContext.OnModelCreating()
│        Create migration: `dotnet ef migrations add YourEntityAdded`
│        Create Repository interface + implementation
│
└─ NO → Use existing entity via Repository

Does it call Binance API, send email, or notify Telegram?
├─ YES → Create service in Tadaol.Infrastructure/ExternalServices/
│        Register interface in Program.cs
│        Inject into handler
│        Mock in unit tests
│
└─ NO → Handle purely in domain/application layer
```

---

## 🔄 Feedback Loop Checklist

After implementing any feature:

- [ ] Code compiles without warnings
- [ ] All tests pass: `dotnet test`
- [ ] Test coverage ≥90%
- [ ] No duplication found via grep search
- [ ] Log entry added to `progress.txt`
- [ ] API health checks pass: `curl http://localhost:7001/health`
- [ ] CHANGELOG.md updated with feature description
- [ ] Performance verified (<100ms for critical paths)
- [ ] Migration applied and DB verified: `dotnet ef dbcontext info`
- [ ] Code review: Self-review for SOLID principles & architecture compliance

---

## 📞 When to Escalate

Stop and request human review if:
- Modifying core domain logic (Order, Trade, Position states)
- Adding new tables or changing existing entity relationships
- Implementing financial calculations (profit/loss, risk metrics)
- Changing database schema (migrations)
- Security-related changes (authentication, authorization, encryption)
- Architectural decisions (new layer, new bounded context, new external service)
- Performance concerns (query optimization, caching strategy)

Always document findings in `progress.txt` with reasoning before escalating.

---

## ✅ Quick Reference Commands

```powershell
# Build & test
dotnet build
dotnet test

# Database
dotnet ef migrations add YourMigrationName -c TadaolDbContext
dotnet ef database update
dotnet ef dbcontext info

# Run API locally
cd src/Tadaol.API
dotnet run

# Health check
curl http://localhost:7001/health

# Run specific test
dotnet test --filter "ClassName=YourTests"
```

---

**Last Updated**: 2025-11-29  
**Version**: 5.0  
**Status**: ✅ Production-Ready  
**Maintainer**: TADAOL Dev Team
