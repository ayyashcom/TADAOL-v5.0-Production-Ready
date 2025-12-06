using Xunit;
using Moq;
using MediatR;
using Tadaol.Application.Commands;
using Tadaol.Application.Commands.Handlers;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Enums;
using Tadaol.Domain.Interfaces;
using Tadaol.Domain.Services;
using Tadaol.Domain.ValueObjects;
using Tadaol.Domain.Events;
using FluentAssertions;

namespace Tadaol.Application.Tests.Commands;

public class CreateOrderHandlerTests
{
    private readonly Mock<IOrderRepository> _mockOrderRepository;
    private readonly Mock<IAccountRepository> _mockAccountRepository;
    private readonly CreateOrderHandler _handler;

    public CreateOrderHandlerTests()
    {
        _mockOrderRepository = new Mock<IOrderRepository>();
        _mockAccountRepository = new Mock<IAccountRepository>();
        
        // Create real OrderDomainService instance instead of mocking
        var orderDomainService = new OrderDomainService();
        var mockMediator = new Mock<IMediator>();

        _handler = new CreateOrderHandler(
            _mockOrderRepository.Object,
            _mockAccountRepository.Object,
            orderDomainService,
            mockMediator.Object);
    }

    [Fact]
    public async Task CreateOrderHandler_ValidCommand_ReturnsOrderId()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var command = new CreateOrderCommand(accountId, OrderType.Market, 100m, 10);
        var account = new Account(accountId.ToString(), tenantId, "Test Account");
        account.GrantAiConsent();
        account.Deposit(10000m); // Add sufficient balance

        _mockAccountRepository.Setup(r => r.GetByIdAsync(accountId, It.IsAny<CancellationToken>())).ReturnsAsync(account);

        // Act
        var result = await _handler.Handle(command, default);

        // Assert
        result.Should().NotBe(Guid.Empty);
        _mockOrderRepository.Verify(r => r.AddAsync(It.IsAny<Order>()), Times.Once);
    }

    [Fact]
    public async Task CreateOrderHandler_InvalidOrder_ThrowsException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var command = new CreateOrderCommand(accountId, OrderType.Market, -100m, 10);
        var account = new Account(accountId.ToString(), tenantId, "Test Account");

        _mockAccountRepository.Setup(r => r.GetByIdAsync(accountId, It.IsAny<CancellationToken>())).ReturnsAsync(account);

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(() => _handler.Handle(command, default));
    }

    [Fact]
    public async Task CreateOrderHandler_AccountNotFound_ThrowsException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var command = new CreateOrderCommand(accountId, OrderType.Market, 100m, 10);

        _mockAccountRepository.Setup(r => r.GetByIdAsync(accountId, It.IsAny<CancellationToken>())).ReturnsAsync((Account?)null);

        // Act & Assert
        await Assert.ThrowsAsync<InvalidOperationException>(() => _handler.Handle(command, default));
    }

    [Fact]
    public async Task CreateOrderHandler_NoAiConsent_ThrowsException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var command = new CreateOrderCommand(accountId, OrderType.Market, 100m, 10);
        var account = new Account(accountId.ToString(), tenantId, "Test Account");
        account.RevokeAiConsent(); // No AI consent

        _mockAccountRepository.Setup(r => r.GetByIdAsync(accountId, It.IsAny<CancellationToken>())).ReturnsAsync(account);

        // Act & Assert
        await Assert.ThrowsAsync<InvalidOperationException>(() => _handler.Handle(command, default));
    }

    [Fact]
    public async Task CreateOrderHandler_InsufficientBalance_ThrowsException()
    {
        // Arrange
        var accountId = Guid.NewGuid();
        var tenantId = Guid.NewGuid();
        var command = new CreateOrderCommand(accountId, OrderType.Market, 1000000m, 10); // Very large order
        var account = new Account(accountId.ToString(), tenantId, "Test Account");
        account.GrantAiConsent();

        _mockAccountRepository.Setup(r => r.GetByIdAsync(accountId, It.IsAny<CancellationToken>())).ReturnsAsync(account);

        // Act & Assert
        await Assert.ThrowsAsync<InvalidOperationException>(() => _handler.Handle(command, default));
    }
}
