using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using System.Net;
using System.Net.Mail;
using System.Text;
using Tadaol.Application.Services;

namespace Tadaol.Infrastructure.Services;

/// <summary>
/// Email service implementation using SMTP
/// </summary>
public class EmailService : IEmailService
{
    private readonly ILogger<EmailService> _logger;
    private readonly IConfiguration _configuration;

    public EmailService(
        ILogger<EmailService> logger,
        IConfiguration configuration)
    {
        _logger = logger;
        _configuration = configuration;
    }

    public async Task<bool> SendEmailAsync(string to, string subject, string body, bool isHtml = false)
    {
        try
        {
            _logger.LogInformation("Preparing to send email to {Email} with subject: {Subject}", to, subject);

            var smtpSettings = GetSmtpSettings();
            if (smtpSettings == null)
            {
                _logger.LogError("SMTP settings not configured");
                return false;
            }

            using var client = new SmtpClient(smtpSettings.Host, smtpSettings.Port)
            {
                EnableSsl = smtpSettings.EnableSsl,
                Credentials = new NetworkCredential(smtpSettings.Username, smtpSettings.Password)
            };

            using var message = new MailMessage
            {
                From = new MailAddress(smtpSettings.FromEmail, smtpSettings.FromName),
                Subject = subject,
                Body = body,
                IsBodyHtml = isHtml
            };

            message.To.Add(new MailAddress(to));

            await client.SendMailAsync(message);
            
            _logger.LogInformation("Email sent successfully to {Email}", to);
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending email to {Email}", to);
            return false;
        }
    }

    public async Task<bool> SendTemplateEmailAsync(string to, string subject, string templateName, object templateData)
    {
        try
        {
            var body = await GenerateEmailTemplateAsync(templateName, templateData);
            return await SendEmailAsync(to, subject, body, true);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending template email to {Email}", to);
            return false;
        }
    }

    public async Task<bool> SendEmailWithAttachmentsAsync(string to, string subject, string body, 
        List<EmailAttachment> attachments, bool isHtml = false)
    {
        try
        {
            _logger.LogInformation("Preparing to send email with attachments to {Email}", to);

            var smtpSettings = GetSmtpSettings();
            if (smtpSettings == null)
            {
                _logger.LogError("SMTP settings not configured");
                return false;
            }

            using var client = new SmtpClient(smtpSettings.Host, smtpSettings.Port)
            {
                EnableSsl = smtpSettings.EnableSsl,
                Credentials = new NetworkCredential(smtpSettings.Username, smtpSettings.Password)
            };

            using var message = new MailMessage
            {
                From = new MailAddress(smtpSettings.FromEmail, smtpSettings.FromName),
                Subject = subject,
                Body = body,
                IsBodyHtml = isHtml
            };

            message.To.Add(new MailAddress(to));

            // Add attachments
            foreach (var attachment in attachments)
            {
                var attachmentStream = new MemoryStream(attachment.Content);
                message.Attachments.Add(new Attachment(attachmentStream, attachment.FileName, attachment.ContentType));
            }

            await client.SendMailAsync(message);
            
            _logger.LogInformation("Email with attachments sent successfully to {Email}", to);
            return true;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error sending email with attachments to {Email}", to);
            return false;
        }
    }

    private SmtpSettings? GetSmtpSettings()
    {
        try
        {
            var smtpSection = _configuration.GetSection("SmtpSettings");
            if (!smtpSection.Exists())
            {
                _logger.LogWarning("SMTP settings section not found in configuration");
                return null;
            }

            return new SmtpSettings
            {
                Host = smtpSection["Host"] ?? "localhost",
                Port = Convert.ToInt32(smtpSection["Port"] ?? "587"),
                Username = smtpSection["Username"] ?? string.Empty,
                Password = smtpSection["Password"] ?? string.Empty,
                FromEmail = smtpSection["FromEmail"] ?? "noreply@tadaol.com",
                FromName = smtpSection["FromName"] ?? "TADAOL Team",
                EnableSsl = Convert.ToBoolean(smtpSection["EnableSsl"] ?? "true")
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading SMTP settings from configuration");
            return null;
        }
    }

    private async Task<string> GenerateEmailTemplateAsync(string templateName, object templateData)
    {
        try
        {
            // For now, return a simple template
            // In a real implementation, you would read from template files or use a template engine
            switch (templateName.ToLower())
            {
                case "welcome":
                    return $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
    <title>Welcome to TADAOL</title>
</head>
<body style='font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f5f5f5;'>
    <div style='max-width: 600px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);'>
        <h1 style='color: #333; text-align: center;'>Welcome to TADAOL!</h1>
        <p style='color: #666; line-height: 1.6;'>Thank you for joining our platform. We're excited to have you on board!</p>
        <div style='text-align: center; margin-top: 30px;'>
            <a href='https://localhost:3000/dashboard' style='background-color: #007bff; color: white; padding: 12px 24px; text-decoration: none; border-radius: 4px; font-weight: bold;'>Go to Dashboard</a>
        </div>
    </div>
</body>
</html>";

                case "password-reset":
                    return $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
    <title>Password Reset - TADAOL</title>
</head>
<body style='font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f5f5f5;'>
    <div style='max-width: 600px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);'>
        <h1 style='color: #333; text-align: center;'>Password Reset Request</h1>
        <p style='color: #666; line-height: 1.6;'>You requested to reset your password. Click the button below to continue:</p>
        <div style='text-align: center; margin-top: 30px;'>
            <a href='{{ResetLink}}' style='background-color: #dc3545; color: white; padding: 12px 24px; text-decoration: none; border-radius: 4px; font-weight: bold;'>Reset Password</a>
        </div>
        <p style='color: #999; font-size: 12px; text-align: center; margin-top: 30px;'>This link will expire in 1 hour.</p>
    </div>
</body>
</html>";

                default:
                    return $@"
<!DOCTYPE html>
<html>
<head>
    <meta charset='utf-8'>
    <title>{templateName}</title>
</head>
<body style='font-family: Arial, sans-serif; margin: 0; padding: 20px; background-color: #f5f5f5;'>
    <div style='max-width: 600px; margin: 0 auto; background-color: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);'>
        <h1 style='color: #333;'>{templateName}</h1>
        <p style='color: #666; line-height: 1.6;'>{templateData}</p>
    </div>
</body>
</html>";
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error generating email template: {TemplateName}", templateName);
            return $"<p>Error generating template: {ex.Message}</p>";
        }
    }
}

/// <summary>
/// SMTP configuration settings
/// </summary>
public class SmtpSettings
{
    public string Host { get; set; } = string.Empty;
    public int Port { get; set; } = 587;
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string FromEmail { get; set; } = string.Empty;
    public string FromName { get; set; } = string.Empty;
    public bool EnableSsl { get; set; } = true;
}
