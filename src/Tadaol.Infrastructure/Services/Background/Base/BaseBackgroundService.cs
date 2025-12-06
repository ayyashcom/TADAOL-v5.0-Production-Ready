using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Configuration;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Infrastructure.Services.Background.Base
{
    /// <summary>
    /// Base class for all background services in TADAOL system
    /// Provides common functionality for logging, configuration, and lifecycle management
    /// </summary>
    public abstract class BaseBackgroundService : BackgroundService
    {
        protected readonly ILogger<BaseBackgroundService> _logger;
        protected readonly IConfiguration _configuration;
        protected readonly string _serviceName;

        protected BaseBackgroundService(
            ILogger<BaseBackgroundService> logger,
            IConfiguration configuration,
            string serviceName)
        {
            _logger = logger ?? throw new ArgumentNullException(nameof(logger));
            _configuration = configuration ?? throw new ArgumentNullException(nameof(configuration));
            _serviceName = serviceName ?? throw new ArgumentNullException(nameof(serviceName));
        }

        /// <summary>
        /// Main execution method for the background service
        /// </summary>
        /// <param name="stoppingToken">Cancellation token for graceful shutdown</param>
        /// <returns>Task representing the async operation</returns>
        protected override async Task ExecuteAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Starting background service: {ServiceName}", _serviceName);

            try
            {
                // Initialize the service
                await InitializeAsync(stoppingToken);

                // Main execution loop
                while (!stoppingToken.IsCancellationRequested)
                {
                    try
                    {
                        await ExecuteServiceAsync(stoppingToken);
                    }
                    catch (Exception ex)
                    {
                        _logger.LogError(ex, "Error in {ServiceName} execution cycle", _serviceName);
                        
                        // Wait before retry to prevent rapid error loops
                        await Task.Delay(GetErrorRetryDelay(), stoppingToken);
                    }

                    // Wait for next execution
                    await Task.Delay(GetExecutionInterval(), stoppingToken);
                }
            }
            catch (OperationCanceledException)
            {
                _logger.LogInformation("Background service {ServiceName} is shutting down", _serviceName);
            }
            catch (Exception ex)
            {
                _logger.LogCritical(ex, "Critical error in {ServiceName}", _serviceName);
                throw;
            }
            finally
            {
                await CleanupAsync(stoppingToken);
                _logger.LogInformation("Background service {ServiceName} stopped", _serviceName);
            }
        }

        /// <summary>
        /// Initialize the service (override in derived classes)
        /// </summary>
        /// <param name="stoppingToken">Cancellation token</param>
        /// <returns>Task representing the async operation</returns>
        protected virtual async Task InitializeAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Initializing {ServiceName}", _serviceName);
            await Task.CompletedTask;
        }

        /// <summary>
        /// Main service execution logic (must be overridden in derived classes)
        /// </summary>
        /// <param name="stoppingToken">Cancellation token</param>
        /// <returns>Task representing the async operation</returns>
        protected abstract Task ExecuteServiceAsync(CancellationToken stoppingToken);

        /// <summary>
        /// Cleanup resources (override in derived classes)
        /// </summary>
        /// <param name="stoppingToken">Cancellation token</param>
        /// <returns>Task representing the async operation</returns>
        protected virtual async Task CleanupAsync(CancellationToken stoppingToken)
        {
            _logger.LogDebug("Cleaning up {ServiceName}", _serviceName);
            await Task.CompletedTask;
        }

        /// <summary>
        /// Get the execution interval for this service
        /// Default: 1 minute
        /// </summary>
        /// <returns>TimeSpan for execution interval</returns>
        protected virtual TimeSpan GetExecutionInterval()
        {
            var intervalSeconds = _configuration.GetValue($"{_serviceName}:IntervalSeconds", 60);
            return TimeSpan.FromSeconds(intervalSeconds);
        }

        /// <summary>
        /// Get the error retry delay
        /// Default: 30 seconds
        /// </summary>
        /// <returns>TimeSpan for error retry delay</returns>
        protected virtual TimeSpan GetErrorRetryDelay()
        {
            var retrySeconds = _configuration.GetValue($"{_serviceName}:ErrorRetrySeconds", 30);
            return TimeSpan.FromSeconds(retrySeconds);
        }

        /// <summary>
        /// Check if the service is enabled
        /// </summary>
        /// <returns>True if service is enabled</returns>
        protected virtual bool IsServiceEnabled()
        {
            return _configuration.GetValue($"{_serviceName}:Enabled", true);
        }

        /// <summary>
        /// Get service-specific configuration value
        /// </summary>
        /// <typeparam name="T">Type of the configuration value</typeparam>
        /// <param name="key">Configuration key (without service name prefix)</param>
        /// <param name="defaultValue">Default value if not found</param>
        /// <returns>Configuration value</returns>
        protected T GetServiceConfig<T>(string key, T defaultValue = default)
        {
            return _configuration.GetValue($"{_serviceName}:{key}", defaultValue);
        }

        /// <summary>
        /// Log performance metrics for the service
        /// </summary>
        /// <param name="operation">Operation name</param>
        /// <param name="duration">Operation duration</param>
        /// <param name="recordCount">Number of records processed</param>
        protected void LogPerformance(string operation, TimeSpan duration, int recordCount = 0)
        {
            var metrics = new
            {
                ServiceName = _serviceName,
                Operation = operation,
                DurationMs = duration.TotalMilliseconds,
                RecordCount = recordCount,
                Timestamp = DateTime.UtcNow
            };

            _logger.LogInformation("Service performance: {@Metrics}", metrics);

            // Check KPI thresholds
            if (duration.TotalMilliseconds > GetPerformanceThreshold())
            {
                _logger.LogWarning(
                    "Performance threshold exceeded for {ServiceName}.{Operation}: {Duration}ms > {Threshold}ms",
                    _serviceName, operation, duration.TotalMilliseconds, GetPerformanceThreshold());
            }
        }

        /// <summary>
        /// Get performance threshold in milliseconds
        /// Default: 200ms for background services
        /// </summary>
        /// <returns>Performance threshold in milliseconds</returns>
        protected virtual double GetPerformanceThreshold()
        {
            return _configuration.GetValue($"{_serviceName}:PerformanceThresholdMs", 200.0);
        }

        /// <summary>
        /// Handle and log exceptions with proper context
        /// </summary>
        /// <param name="exception">Exception to handle</param>
        /// <param name="context">Context information</param>
        protected void HandleException(Exception exception, string context)
        {
            var errorInfo = new
            {
                ServiceName = _serviceName,
                Context = context,
                ExceptionType = exception.GetType().Name,
                Message = exception.Message,
                StackTrace = exception.StackTrace,
                Timestamp = DateTime.UtcNow
            };

            _logger.LogError(exception, "Service error: {@ErrorInfo}", errorInfo);
        }

        /// <summary>
        /// Public method to execute a single cycle of background service (for admin controller)
        /// </summary>
        /// <param name="stoppingToken">Cancellation token</param>
        /// <returns>Task representing the execution cycle</returns>
        public async Task ExecuteSingleCycleAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Starting single execution cycle for {ServiceName}", _serviceName);

            try
            {
                // Initialize if needed
                await InitializeAsync(stoppingToken);
                
                // Execute one cycle
                await ExecuteServiceAsync(stoppingToken);
                
                _logger.LogInformation("Completed single execution cycle for {ServiceName}", _serviceName);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error in single execution cycle for {ServiceName}", _serviceName);
                throw;
            }
        }

        /// <summary>
        /// Public method to execute background service manually (for admin controller)
        /// </summary>
        /// <param name="stoppingToken">Cancellation token</param>
        /// <returns>Task representing the execution</returns>
        public async Task ExecuteManuallyAsync(CancellationToken stoppingToken)
        {
            _logger.LogInformation("Starting manual execution for {ServiceName}", _serviceName);

            try
            {
                // Initialize if needed
                await InitializeAsync(stoppingToken);
                
                // Execute one cycle
                await ExecuteServiceAsync(stoppingToken);
                
                _logger.LogInformation("Completed manual execution for {ServiceName}", _serviceName);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error in manual execution for {ServiceName}", _serviceName);
                throw;
            }
        }
    }
}
