namespace Tadaol.Infrastructure.Settings
{
    /// <summary>
    /// FCS API configuration settings
    /// Purpose: Configure Forex and Crypto data streaming for demo accounts
    /// </summary>
    public class FCSApiSettings
    {
        /// <summary>
        /// FCS API WebSocket endpoint URL
        /// </summary>
        public string WebSocketUrl { get; set; } = "wss://fcsapi.com/v3/stream";

        /// <summary>
        /// FCS API REST endpoint URL
        /// </summary>
        public string RestApiUrl { get; set; } = "https://fcsapi.com/v3";

        /// <summary>
        /// API key for FCS service
        /// </summary>
        public string ApiKey { get; set; } = string.Empty;

        /// <summary>
        /// Enable/disable FCS API service
        /// </summary>
        public bool Enabled { get; set; } = true;

        /// <summary>
        /// Connection timeout in milliseconds
        /// </summary>
        public int ConnectionTimeoutMs { get; set; } = 5000;

        /// <summary>
        /// Reconnection interval in milliseconds
        /// </summary>
        public int ReconnectionIntervalMs { get; set; } = 1000;

        /// <summary>
        /// Maximum reconnection attempts
        /// </summary>
        public int MaxReconnectionAttempts { get; set; } = 5;

        /// <summary>
        /// Default depth for bid/ask data
        /// </summary>
        public int DefaultDepth { get; set; } = 10;

        /// <summary>
        /// Supported asset classes
        /// </summary>
        public List<string> SupportedAssetClasses { get; set; } = new()
        {
            "crypto",
            "forex",
            "indices",
            "commodities"
        };

        /// <summary>
        /// Rate limiting requests per minute
        /// </summary>
        public int RateLimitPerMinute { get; set; } = 100;

        /// <summary>
        /// Enable caching for market data
        /// </summary>
        public bool EnableCaching { get; set; } = true;

        /// <summary>
        /// Cache expiration in seconds
        /// </summary>
        public int CacheExpirationSeconds { get; set; } = 30;

        /// <summary>
        /// Enable logging for debugging
        /// </summary>
        public bool EnableLogging { get; set; } = false;

        /// <summary>
        /// Log file path (if logging enabled)
        /// </summary>
        public string LogFilePath { get; set; } = "logs/fcs-api.log";
    }
}
