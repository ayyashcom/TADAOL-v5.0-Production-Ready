using Tadaol.Domain.Entities;

namespace Tadaol.Application.Services;

/// <summary>
/// Notification service interface for multi-channel notifications
/// </summary>
public interface INotificationService
{
    /// <summary>
    /// Send email notification
    /// </summary>
    Task<bool> SendEmailAsync(string to, string subject, string body, bool isHtml = false);
    
    /// <summary>
    /// Send Telegram notification
    /// </summary>
    Task<bool> SendTelegramAsync(string chatId, string message);
    
    /// <summary>
    /// Send WhatsApp notification
    /// </summary>
    Task<bool> SendWhatsAppAsync(string phoneNumber, string message);
    
    /// <summary>
    /// Send password reset email
    /// </summary>
    Task<bool> SendPasswordResetEmailAsync(string email, string resetToken, string userName);
    
    /// <summary>
    /// Send email verification email
    /// </summary>
    Task<bool> SendEmailVerificationEmailAsync(string email, string verificationToken, string userName);
    
    /// <summary>
    /// Send login notification
    /// </summary>
    Task<bool> SendLoginNotificationAsync(User user, string loginTime, string ipAddress);
    
    /// <summary>
    /// Send account locked notification
    /// </summary>
    Task<bool> SendAccountLockedNotificationAsync(User user, string lockoutReason);
    
    /// <summary>
    /// Send security alert notification
    /// </summary>
    Task<bool> SendSecurityAlertAsync(User user, string alertType, string details);
}
