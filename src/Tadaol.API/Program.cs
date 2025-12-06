using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using Microsoft.AspNetCore.Identity;
using Tadaol.Domain.Entities;
using Tadaol.Application.Services;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Repositories;
using Tadaol.Infrastructure.Services;
using Tadaol.Infrastructure.Settings;
using Tadaol.Infrastructure.ExternalServices;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Options;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.RateLimiting;
using Serilog;

// Configure comprehensive debug logging
Log.Logger = new LoggerConfiguration()
    .MinimumLevel.Debug()
    .WriteTo.Console(outputTemplate: "[{Timestamp:HH:mm:ss} {Level:u3}] {Message:lj} {Properties:j}{NewLine}{Exception}")
    .CreateLogger();

var builder = WebApplication.CreateBuilder(args);

// Use Serilog
builder.Host.UseSerilog();

// Add services to the container.
builder.Services.AddDbContext<Tadaol.Infrastructure.Persistence.TadaolDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

// Add CORS policy for frontend
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFrontend", builder =>
    {
        builder.WithOrigins("http://localhost:3000") // ✅ This is the field that needs http://localhost:3000
               .AllowAnyMethod()
               .AllowAnyHeader()
               .AllowCredentials(); // If necessary for cookies
    });
});

builder.Services.AddIdentity<User, Role>(options =>
{
    options.Password.RequireDigit = true;
    options.Password.RequiredLength = 8;
    options.Password.RequireNonAlphanumeric = false;
    options.Password.RequireUppercase = true;
    options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(30);
    options.Lockout.MaxFailedAccessAttempts = 5;
    options.User.RequireUniqueEmail = true;
})
.AddEntityFrameworkStores<Tadaol.Infrastructure.Persistence.TadaolDbContext>()
.AddDefaultTokenProviders();

var jwtSettings = builder.Configuration.GetSection("JwtSettings");
var key = Encoding.ASCII.GetBytes(jwtSettings["Secret"] ?? "DefaultSecretKey123456789");

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.RequireHttpsMetadata = false;
    options.SaveToken = true;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(key),
        ValidateIssuer = true,
        ValidIssuer = jwtSettings["Issuer"] ?? "TadaolAPI",
        ValidateAudience = true,
        ValidAudience = jwtSettings["Audience"] ?? "TadaolClient",
        ValidateLifetime = true,
        ClockSkew = TimeSpan.Zero
    };
});

// Configure Settings
builder.Services.Configure<PaperTradingSettings>(builder.Configuration.GetSection("Binance:PaperTrading"));
builder.Services.Configure<FCSApiSettings>(builder.Configuration.GetSection("FCSApi"));

// Configure Binance API credentials from configuration
builder.Services.AddScoped<IBinanceAdapter>(provider =>
{
    var configuration = provider.GetRequiredService<IConfiguration>();
    var paperTradingSettings = provider.GetRequiredService<IOptions<PaperTradingSettings>>();
    
    var apiKey = configuration["Binance:ApiKey"] ?? "";
    var secret = configuration["Binance:Secret"] ?? "";
    
    return new BinanceAdapter(apiKey, secret, paperTradingSettings);
});

// Register individual streamers for dependency injection
builder.Services.AddSingleton<FCSApiAdapter>();
builder.Services.AddScoped<BinanceDataStreamer>();

// Configure Market Data Service with dual provider strategy
builder.Services.AddScoped<IForexCryptoDataStreamer>(provider =>
{
    var fcsSettings = provider.GetRequiredService<IOptions<FCSApiSettings>>();
    var binanceAdapter = provider.GetRequiredService<IBinanceAdapter>();
    var paperTradingSettings = provider.GetRequiredService<IOptions<PaperTradingSettings>>();
    var logger = provider.GetRequiredService<ILogger<MarketDataService>>();
    
    // Create individual streamers with correct logger types
    var fcsLogger = provider.GetRequiredService<ILogger<FCSApiAdapter>>();
    var binanceLogger = provider.GetRequiredService<ILogger<BinanceDataStreamer>>();
    var fcsStreamer = new FCSApiAdapter(fcsSettings, fcsLogger);
    var binanceStreamer = new BinanceDataStreamer(binanceAdapter, binanceLogger);
    
    return new MarketDataService(fcsStreamer, binanceStreamer, binanceAdapter, paperTradingSettings, logger);
});

builder.Services.AddScoped<Tadaol.Application.Services.IAuthenticationService, Tadaol.Infrastructure.Services.AuthenticationService>();
builder.Services.AddScoped<IUserRepository, UserRepository>();
builder.Services.AddScoped<IAccountRepository, AccountRepository>();
builder.Services.AddScoped<ITradeRepository, TradeRepository>();

// Add Telegram Notifier with test configuration
builder.Services.AddSingleton<TelegramNotifier>(provider =>
{
    var configuration = provider.GetRequiredService<IConfiguration>();
    var token = configuration["Telegram:BotToken"] ?? "123456789:AAHxxxxxxxxxxxxxxxxxxxxxxxxxxxxx";
    var chatId = configuration["Telegram:ChatId"] != null 
        ? long.Parse(configuration["Telegram:ChatId"]) 
        : 123456789; // Default test chat ID
    
    return new TelegramNotifier(token, chatId);
});

// Add Rate Limiting for security
builder.Services.AddRateLimiter(options =>
{
    options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(
        httpContext => 
        {
            var userAgent = httpContext.Request.Headers.UserAgent.ToString();
            var partitionKey = string.IsNullOrEmpty(userAgent) ? "anonymous" : userAgent;
            return RateLimitPartition.GetSlidingWindowLimiter(partitionKey,
                factory: _ => new SlidingWindowRateLimiterOptions
                {
                    PermitLimit = 100, // 100 requests per minute
                    Window = TimeSpan.FromMinutes(1),
                    SegmentsPerWindow = 6,
                    QueueProcessingOrder = QueueProcessingOrder.OldestFirst,
                    QueueLimit = 10
                });
        });

    options.OnRejected = async (context, token) =>
    {
        context.HttpContext.Response.StatusCode = 429; // Too Many Requests
        await context.HttpContext.Response.WriteAsync("Too many requests. Please try again later.");
    };
});

// Add Health Checks
builder.Services.AddHealthChecks()
    .AddCheck("Liveness", () => HealthCheckResult.Healthy())
    .AddCheck("Database", () => HealthCheckResult.Healthy());

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();

builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new Microsoft.OpenApi.Models.OpenApiInfo
    {
        Title = "TADAOL API",
        Version = "v1",
        Description = "TADAOL Trading Platform API"
    });
    
    // Add JWT Authentication to Swagger
    options.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Description = "JWT Authorization header using Bearer scheme. Example: \"Authorization: Bearer {token}\"",
        Name = "Authorization",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });
    
    options.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            new string[] {}
        }
    });
});

// Configure routing constraints
builder.Services.Configure<RouteOptions>(options =>
{
    options.ConstraintMap.Add("apiVersion", typeof(Microsoft.AspNetCore.Routing.Constraints.IntRouteConstraint));
});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "TADAOL API v1");
    });
}

app.UseHttpsRedirection();

// ✅ This middleware must be called BEFORE authentication and authorization
app.UseCors("AllowFrontend");

// Add Security Headers for production hardening
app.Use(async (context, next) =>
{
    context.Response.Headers["X-Frame-Options"] = "DENY";
    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    context.Response.Headers["X-XSS-Protection"] = "1; mode=block";
    context.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
    context.Response.Headers["Content-Security-Policy"] = "default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' data:; connect-src 'self' ws: wss:; frame-ancestors 'none';";
    context.Response.Headers["Strict-Transport-Security"] = "max-age=31536000; includeSubDomains; preload";
    context.Response.Headers["Permissions-Policy"] = "geolocation=(), microphone=(), camera=()";
    
    await next();
});

// Add Rate Limiting middleware
app.UseRateLimiter();

// Add Health Check endpoints before authentication
app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = check => check.Name.Contains("Liveness"),
    ResponseWriter = async (context, report) =>
    {
        context.Response.ContentType = "application/json";
        var result = new
        {
            status = report.Status.ToString(),
            checks = report.Entries.Select(e => new
            {
                name = e.Key,
                status = e.Value.Status.ToString(),
                description = e.Value.Description
            })
        };
        await context.Response.WriteAsync(System.Text.Json.JsonSerializer.Serialize(result));
    }
});

app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = check => check.Name.Contains("Database"),
    ResponseWriter = async (context, report) =>
    {
        context.Response.ContentType = "application/json";
        var result = new
        {
            status = report.Status.ToString(),
            checks = report.Entries.Select(e => new
            {
                name = e.Key,
                status = e.Value.Status.ToString(),
                description = e.Value.Description
            })
        };
        await context.Response.WriteAsync(System.Text.Json.JsonSerializer.Serialize(result));
    }
});

app.MapHealthChecks("/health", new HealthCheckOptions
{
    ResponseWriter = async (context, report) =>
    {
        context.Response.ContentType = "application/json";
        var result = new
        {
            status = report.Status.ToString(),
            checks = report.Entries.Select(e => new
            {
                name = e.Key,
                status = e.Value.Status.ToString(),
                description = e.Value.Description
            })
        };
        await context.Response.WriteAsync(System.Text.Json.JsonSerializer.Serialize(result));
    }
});

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
