using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Tadaol.Domain.Entities;
using Tadaol.Domain.ValueObjects;
using Tadaol.Infrastructure.Persistence;
using Tadaol.Infrastructure.Repositories;

namespace Tadaol.Infrastructure.Tests.Repositories;

public class AccountRepositoryTests : IDisposable
{
    private readonly TadaolDbContext _context;
    private readonly AccountRepository _repository;

    public AccountRepositoryTests()
    {
        var options = new DbContextOptionsBuilder<TadaolDbContext>()
            .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
            .Options;

        _context = new TadaolDbContext(options);
        _repository = new AccountRepository(_context);
    }

    [Fact]
    public async Task AddAsync_ShouldAddAccount()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var account = new Account(accountId.ToString(), tenantId, "Test Account");

        // Act
        await _repository.AddAsync(account);

        // Assert
        var savedAccount = await _context.Accounts.FindAsync(accountId.ToString());
        Assert.NotNull(savedAccount);
        Assert.Equal(account.Balance, savedAccount.Balance);
    }

    [Fact]
    public async Task GetByIdAsync_ShouldReturnAccount_WhenExists()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var account = new Account(accountId.ToString(), tenantId, "Test Account");
        await _repository.AddAsync(account);

        // Act
        var result = await _repository.GetByIdAsync(accountId);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(account.Id, result.Id);
    }

    [Fact]
    public async Task GetByIdAsync_ShouldReturnNull_WhenNotExists()
    {
        // Act
        var result = await _repository.GetByIdAsync(Guid.NewGuid());

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task GetByUserIdAsync_ShouldReturnAccount()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var account = new Account(userId: userId.ToString(), tenantId: tenantId, name: "Test Account", accountType: AccountType.Demo);
        await _repository.AddAsync(account);

        // Act
        var result = await _repository.GetByUserIdAsync(userId.ToString());

        // Assert
        Assert.NotNull(result);
        Assert.Equal(userId.ToString(), result.UserId);
    }

    [Fact]
    public async Task GetActiveAccountsAsync_ShouldReturnActiveAccounts()
    {
        // Arrange
        var tenantId = Guid.NewGuid();
        var userId1 = Guid.NewGuid();
        var userId2 = Guid.NewGuid();
        var activeAccount1 = new Account(userId: userId1.ToString(), tenantId: tenantId, name: "Active Account 1");
        var activeAccount2 = new Account(userId: userId2.ToString(), tenantId: tenantId, name: "Active Account 2");
        
        // Enable AI consent for both accounts
        activeAccount1.GrantAiConsent();
        activeAccount2.GrantAiConsent();
        
        await _repository.AddAsync(activeAccount1);
        await _repository.AddAsync(activeAccount2);

        // Act
        var result = await _repository.GetActiveAccountsAsync();

        // Assert
        Assert.Equal(2, result.Count()); // Only accounts with AiConsent == true are returned
    }

    public void Dispose()
    {
        _context.Dispose();
    }
}
