using System;
using Tadaol.Domain.Entities;
using Xunit;

namespace Tadaol.Domain.Tests.Entities
{
    public class UserAccountAiTests
    {
        [Fact]
        public void VerifyEmail_WithCorrectToken_MarksEmailVerified()
        {
            var tenantId = Guid.NewGuid();
            var user = new User(tenantId, "test@example.com", "hash");
            user.SetEmailVerificationToken("token123");

            var result = user.VerifyEmail("token123");

            Assert.True(result);
            Assert.True(user.EmailConfirmed);
            Assert.Null(user.EmailVerificationToken);
        }

        [Fact]
        public void VerifyEmail_WithIncorrectToken_ReturnsFalse()
        {
            var tenantId = Guid.NewGuid();
            var user = new User(tenantId, "test2@example.com", "hash");
            user.SetEmailVerificationToken("token123");

            var result = user.VerifyEmail("wrongtoken");

            Assert.False(result);
            Assert.False(user.EmailConfirmed);
            Assert.Equal("token123", user.EmailVerificationToken);
        }

        [Fact]
        public void IsValidPasswordResetToken_WithValidToken_ConsumesToken()
        {
            var tenantId = Guid.NewGuid();
            var user = new User(tenantId, "reset@example.com", "hash");
            var expires = DateTime.UtcNow.AddMinutes(30);
            user.SetPasswordResetToken("reset123", expires);

            var ok = user.IsValidPasswordResetToken("reset123");

            Assert.True(ok);
            Assert.Null(user.PasswordResetToken);
            Assert.Null(user.PasswordResetTokenExpiresAt);
        }

        [Fact]
        public void IsValidPasswordResetToken_WithExpiredToken_ReturnsFalse()
        {
            var tenantId = Guid.NewGuid();
            var user = new User(tenantId, "reset2@example.com", "hash");
            var expires = DateTime.UtcNow.AddMinutes(-10);
            user.SetPasswordResetToken("reset123", expires);

            var ok = user.IsValidPasswordResetToken("reset123");

            Assert.False(ok);
            Assert.Equal("reset123", user.PasswordResetToken);
            Assert.True(user.PasswordResetTokenExpiresAt.HasValue);
        }

        [Fact]
        public void Account_DepositAndWithdraw_WorkAsExpected()
        {
            var userId = Guid.NewGuid().ToString();
            var tenantId = Guid.NewGuid();
            var account = new Account(userId, tenantId, "Test Account");

            // Deposit
            account.Deposit(1000m, "initial deposit");
            Assert.Equal(1000m, account.Balance);
            Assert.Contains("Deposit", account.Notes);

            // Withdraw valid amount
            account.Withdraw(250m, "partial withdrawal");
            Assert.Equal(750m, account.Balance);
            Assert.Contains("Withdrawal", account.Notes);
        }

        [Fact]
        public void Account_Withdraw_InsufficientFunds_Throws()
        {
            var userId = Guid.NewGuid().ToString();
            var tenantId = Guid.NewGuid();
            var account = new Account(userId, tenantId, "Test Account");

            account.Deposit(100m);

            Assert.Throws<InvalidOperationException>(() => account.Withdraw(200m));
        }

        [Fact]
        public void AiAction_Execute_SetsExecutedAndPreventsDoubleExecute()
        {
            var accountId = Guid.NewGuid();
            var ai = new AiAction(accountId, "BTCUSDT", Tadaol.Domain.Entities.AiActionType.Recommendation, 0.9m, 45000m, 0.01m, "Strong buy signal", "TestModel");

            ai.Execute();

            Assert.True(ai.IsExecuted);
            Assert.NotNull(ai.ExecutedAt);

            Assert.Throws<InvalidOperationException>(() => ai.Execute());
        }
    }
}
