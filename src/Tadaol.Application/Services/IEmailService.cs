namespace Tadaol.Application.Services;

/// <summary>
/// Email service interface for sending emails
/// </summary>
public interface IEmailService
{
    /// <summary>
    /// Send email asynchronously
    /// </summary>
    Task<bool> SendEmailAsync(string to, string subject, string body, bool isHtml = false);
    
    /// <summary>
    /// Send template email
    /// </summary>
    Task<bool> SendTemplateEmailAsync(string to, string subject, string templateName, object templateData);
    
    /// <summary>
    /// Send email with attachments
    /// </summary>
    Task<bool> SendEmailWithAttachmentsAsync(string to, string subject, string body, 
        List<EmailAttachment> attachments, bool isHtml = false);
}

/// <summary>
/// Email attachment representation
/// </summary>
public class EmailAttachment
{
    public string FileName { get; set; } = string.Empty;
    public string ContentType { get; set; } = string.Empty;
    public byte[] Content { get; set; } = Array.Empty<byte>();
}
