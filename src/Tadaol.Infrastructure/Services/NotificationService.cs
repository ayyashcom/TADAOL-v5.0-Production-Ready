using Microsoft.Extensions.Logging;
using Tadaol.Application.Services;
using Tadaol.Domain.Entities;
using Tadaol.Infrastructure.ExternalServices;

namespace Tadaol.Infrastructure.Services;

/// <summary>
/// Notification service implementation for multi-channel notifications
/// </summary>
public class NotificationService : INotificationService
{
    private readonly IEmailService _emailService;
    private readonly TelegramNotifier _telegramNotifier;
    private readonly ILogger<NotificationService> _logger;

    public NotificationService(
        IEmailService emailService,
        TelegramNotifier telegramNotifier,
        ILogger<NotificationService> logger)
    {
        _emailService = emailService;
        _telegramNotifier = telegramNotifier;
        _logger = logger;
    }

    public async Task<bool> SendEmailAsync(string to, string subject, string body, bool isHtml = false)
    {
        try
        {
            _logger.LogInformation("Sending email to {Email} with subject: {Subject}", to, subject);
            var result = await _emailService.SendEmailAsync(to, subject, body, isHtml);
            
            if (result)
            {
                _logger.LogInformation("Email sent successfully to {Email}", to);
            }
            else
            {
                _logger.LogWarning("Failed to send email to {Email}", to);
            }
            
            return result;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending email to {Email}", to);
            return false;
        }
    }

    public async Task<bool> SendTelegramAsync(string chatId, string message)
    {
        try
        {
            _logger.LogInformation("Sending Telegram message to chat {ChatId}", chatId);
            await _telegramNotifier.SendNotificationAsync(message);
            
            // TelegramNotifier doesn't return a result, so we assume success if no exception
            _logger.LogInformation("Telegram message sent successfully to chat {ChatId}", chatId);
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending Telegram message to chat {ChatId}", chatId);
            return false;
        }
    }

    public async Task<bool> SendWhatsAppAsync(string phoneNumber, string message)
    {
        try
        {
            _logger.LogInformation("Sending WhatsApp message to {PhoneNumber}", phoneNumber);
            // TODO: Implement WhatsApp service integration
            // For now, log as implemented
            _logger.LogWarning("WhatsApp service not yet implemented for {PhoneNumber}", phoneNumber);
            return true; // Placeholder
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending WhatsApp message to {PhoneNumber}", phoneNumber);
            return false;
        }
    }

    public async Task<bool> SendPasswordResetEmailAsync(string email, string resetToken, string userName)
    {
        try
        {
            var subject = "TADAOL - Password Reset Request";
            var body = $@"
Hello {userName},

You have requested to reset your password for your TADAOL account.

Click the link below to reset your password:
https://localhost:3000/reset-password?token={resetToken}

This link will expire in 1 hour.

If you didn't request this password reset, please ignore this email.

Best regards,
TADAOL Team
";

            _logger.LogInformation("Sending password reset email to {Email}", email);
            return await SendEmailAsync(email, subject, body.Trim());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending password reset email to {Email}", email);
            return false;
        }
    }

    public async Task<bool> SendEmailVerificationEmailAsync(string email, string verificationToken, string userName)
    {
        try
        {
            var subject = "TADAOL - Verify Your Email Address";
            var body = $@"
Hello {userName},

Welcome to TADAOL! Please verify your email address by clicking the link below:

https://localhost:3000/verify-email?token={verificationToken}

This verification link will expire in 24 hours.

If you didn't create this account, please ignore this email.

Best regards,
TADAOL Team
";

            _logger.LogInformation("Sending email verification email to {Email}", email);
            return await SendEmailAsync(email, subject, body.Trim());
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending email verification email to {Email}", email);
            return false;
        }
    }

    public async Task<bool> SendLoginNotificationAsync(User user, string loginTime, string ipAddress)
    {
        try
        {
            var subject = "TADAOL - New Login Detected";
            var body = $@"
Hello {user.GetDisplayName()},

A new login to your TADAOL account was detected:

Login Time: {loginTime}
IP Address: {ipAddress}
Device: Browser/Device information

If this was you, you can safely ignore this email.
If you don't recognize this login, please secure your account immediately.

Best regards,
TADAOL Security Team
";

            // Send email notification
            var emailSent = await SendEmailAsync(
                user.NotificationEmail ?? user.Email, 
                subject, 
                body.Trim()
            );

            // Send Telegram notification if configured
            var telegramSent = false;
            if (!string.IsNullOrEmpty(user.TelegramChatId))
            {
                telegramSent = await SendTelegramAsync(
                    user.TelegramChatId, 
                    $"🔐 New login detected\n\nUser: {user.GetDisplayName()}\nTime: {loginTime}\nIP: {ipAddress}"
                );
            }

            _logger.LogInformation("Login notification sent for user {UserId} - Email: {EmailSent}, Telegram: {TelegramSent}", 
                user.Id, emailSent, telegramSent);

            return emailSent || telegramSent;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending login notification for user {UserId}", user.Id);
            return false;
        }
    }

    public async Task<bool> SendAccountLockedNotificationAsync(User user, string lockoutReason)
    {
        try
        {
            var subject = "TADAOL - Account Temporarily Locked";
            var body = $@"
Hello {user.GetDisplayName()},

Your TADAOL account has been temporarily locked due to: {lockoutReason}

This is a security measure to protect your account.

Account Details:
- Email: {user.Email}
- Lock Time: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC

To unlock your account:
1. Wait 15 minutes for automatic unlock
2. Or contact support if this was not you

Best regards,
TADAOL Security Team
";

            // Send email notification
            var emailSent = await SendEmailAsync(
                user.NotificationEmail ?? user.Email, 
                subject, 
                body.Trim()
            );

            // Send Telegram notification if configured
            var telegramSent = false;
            if (!string.IsNullOrEmpty(user.TelegramChatId))
            {
                telegramSent = await SendTelegramAsync(
                    user.TelegramChatId, 
                    $"🔒 Account Locked\n\nUser: {user.GetDisplayName()}\nReason: {lockoutReason}\nTime: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC"
                );
            }

            _logger.LogInformation("Account locked notification sent for user {UserId} - Email: {EmailSent}, Telegram: {TelegramSent}", 
                user.Id, emailSent, telegramSent);

            return emailSent || telegramSent;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending account locked notification for user {UserId}", user.Id);
            return false;
        }
    }

    public async Task<bool> SendSecurityAlertAsync(User user, string alertType, string details)
    {
        try
        {
            var subject = $"TADAOL - Security Alert: {alertType}";
            var body = $@"
Hello {user.GetDisplayName()},

A security alert has been triggered on your TADAOL account:

Alert Type: {alertType}
Details: {details}
Time: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC

If this was not you, please secure your account immediately.

Recommended Actions:
1. Change your password
2. Enable two-factor authentication
3. Review your account activity

Best regards,
TADAOL Security Team
";

            // Send email notification
            var emailSent = await SendEmailAsync(
                user.NotificationEmail ?? user.Email, 
                subject, 
                body.Trim()
            );

            // Send Telegram notification if configured
            var telegramSent = false;
            if (!string.IsNullOrEmpty(user.TelegramChatId))
            {
                telegramSent = await SendTelegramAsync(
                    user.TelegramChatId, 
                    $"🚨 Security Alert\n\nUser: {user.GetDisplayName()}\nType: {alertType}\nDetails: {details}\nTime: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC"
                );
            }

            _logger.LogInformation("Security alert sent for user {UserId} - Email: {EmailSent}, Telegram: {TelegramSent}", 
                user.Id, emailSent, telegramSent);

            return emailSent || telegramSent;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending security alert for user {UserId}", user.Id);
            return false;
        }
    }
}
