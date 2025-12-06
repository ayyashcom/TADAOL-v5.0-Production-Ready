using DotNetEnv;

namespace Tadaol.Infrastructure.Configuration;

public static class AppSettings
{
    public static string BinanceApiKey => Env.GetString("BINANCE_API_KEY");
    public static string BinanceSecret => Env.GetString("BINANCE_SECRET");
    public static string TelegramToken => Env.GetString("TELEGRAM_TOKEN");
    public static long TelegramChatId => long.Parse(Env.GetString("TELEGRAM_CHAT_ID", "0"));
    public static string RedisConnection => Env.GetString("REDIS_CONNECTION", "localhost:6379");
    public static string DatabaseConnection => Env.GetString("DATABASE_CONNECTION") ?? Env.GetString("DATABASE_URL") ?? "Host=localhost;Port=5433;Database=tadaol_db;Username=postgres;Password=12345;IncludeErrorDetail=true;";
    public static string AiModelPath => Env.GetString("AI_MODEL_PATH", "./models/trading_model.zip");
    public static string LogLevel => Env.GetString("LOG_LEVEL", "Information");
    public static bool EnableAudit => bool.Parse(Env.GetString("ENABLE_AUDIT", "true"));
    
    // Performance settings from Python requirements
    public static int MaxConcurrentOrders => int.Parse(Env.GetString("MAX_CONCURRENT_ORDERS", "10"));
    public static int OrderTimeoutSeconds => int.Parse(Env.GetString("ORDER_TIMEOUT_SECONDS", "30"));
    public static float MaxOrderSize => float.Parse(Env.GetString("MAX_ORDER_SIZE", "10000"));
}
