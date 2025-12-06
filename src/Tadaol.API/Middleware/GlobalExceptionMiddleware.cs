using System.Net;
using System.Text.Json;
using Serilog;

namespace Tadaol.API.Middleware;

public class GlobalExceptionMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<GlobalExceptionMiddleware> _logger;

    public GlobalExceptionMiddleware(RequestDelegate next, ILogger<GlobalExceptionMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Global Exception: {Message}", ex.Message);
            
            await HandleExceptionAsync(context, ex);
        }
    }

    private static async Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        context.Response.Clear();
        context.Response.ContentType = "application/json";
        
        var response = exception switch
        {
            ArgumentException => CreateErrorResponse(context, "Bad Request", exception.Message, HttpStatusCode.BadRequest),
            InvalidOperationException => CreateErrorResponse(context, "Invalid Operation", exception.Message, HttpStatusCode.BadRequest),
            UnauthorizedAccessException => CreateErrorResponse(context, "Unauthorized", exception.Message, HttpStatusCode.Unauthorized),
            TimeoutException => CreateErrorResponse(context, "Timeout", exception.Message, HttpStatusCode.RequestTimeout),
            _ => CreateErrorResponse(context, "Internal Server Error", "An unexpected error occurred", HttpStatusCode.InternalServerError)
        };

        context.Response.StatusCode = (int)response.StatusCode;
        
        var jsonResponse = JsonSerializer.Serialize(response, new JsonSerializerOptions
        {
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase
        });

        await context.Response.WriteAsync(jsonResponse);
    }

    private static ErrorResponse CreateErrorResponse(HttpContext context, string error, string message, HttpStatusCode statusCode)
    {
        return new ErrorResponse
        {
            Error = error,
            Message = message,
            StatusCode = (int)statusCode,
            Timestamp = DateTime.UtcNow,
            RequestId = context.TraceIdentifier,
            Path = context.Request.Path
        };
    }
}

public class ErrorResponse
{
    public string Error { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public int StatusCode { get; set; }
    public DateTime Timestamp { get; set; }
    public string RequestId { get; set; } = string.Empty;
    public string Path { get; set; } = string.Empty;
}

public static class ExceptionMiddlewareExtensions
{
    public static IApplicationBuilder UseGlobalExceptionHandler(this IApplicationBuilder builder)
    {
        return builder.UseMiddleware<GlobalExceptionMiddleware>();
    }
}
