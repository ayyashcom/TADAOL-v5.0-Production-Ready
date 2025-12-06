using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;

namespace Tadaol.API.Controllers
{
    /// <summary>
    /// API controller for system defaults management
    /// Provides endpoints for system-wide configuration settings
    /// </summary>
    [ApiController]
    [Route("api/v1.0/[controller]")]
    [Authorize(Roles = "Admin")]
    public class SystemDefaultsController : ControllerBase
    {
        private readonly ISystemDefaultRepository _systemDefaultRepository;
        private readonly ILogger<SystemDefaultsController> _logger;

        public SystemDefaultsController(
            ISystemDefaultRepository systemDefaultRepository,
            ILogger<SystemDefaultsController> logger)
        {
            _systemDefaultRepository = systemDefaultRepository;
            _logger = logger;
        }

        /// <summary>
        /// Get all system defaults
        /// </summary>
        [HttpGet]
        public async Task<ActionResult<IEnumerable<SystemDefault>>> GetAll()
        {
            try
            {
                var defaults = await _systemDefaultRepository.GetAllAsync();
                return Ok(defaults);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving system defaults");
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Get system default by key
        /// </summary>
        [HttpGet("{settingKey}")]
        public async Task<ActionResult<SystemDefault>> GetByKey(string settingKey)
        {
            try
            {
                var setting = await _systemDefaultRepository.GetByKeyAsync(settingKey);
                if (setting == null)
                    return NotFound(new { error = $"Setting '{settingKey}' not found" });

                return Ok(setting);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving system default {SettingKey}", settingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Get system default value
        /// </summary>
        [HttpGet("{settingKey}/value")]
        [AllowAnonymous]
        public async Task<ActionResult<string>> GetValue(string settingKey, [FromQuery] string? defaultValue = null)
        {
            try
            {
                var value = await _systemDefaultRepository.GetValueAsync(settingKey, defaultValue);
                return Ok(new { key = settingKey, value = value });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving system default value {SettingKey}", settingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Get system defaults by category
        /// </summary>
        [HttpGet("category/{category}")]
        public async Task<ActionResult<IEnumerable<SystemDefault>>> GetByCategory(SettingCategory category)
        {
            try
            {
                var settings = await _systemDefaultRepository.GetByCategoryAsync(category);
                return Ok(settings);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving system defaults by category {Category}", category);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Get critical system defaults
        /// </summary>
        [HttpGet("critical")]
        public async Task<ActionResult<IEnumerable<SystemDefault>>> GetCriticalSettings()
        {
            try
            {
                var settings = await _systemDefaultRepository.GetCriticalSettingsAsync();
                return Ok(settings);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving critical system defaults");
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Get settings summary for admin dashboard
        /// </summary>
        [HttpGet("summary")]
        public async Task<ActionResult<IEnumerable<SystemDefaultSummary>>> GetSummary()
        {
            try
            {
                var summary = await _systemDefaultRepository.GetSummaryAsync();
                return Ok(summary);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error retrieving system defaults summary");
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Add or update system default
        /// </summary>
        [HttpPost]
        public async Task<ActionResult<SystemDefault>> AddOrUpdate([FromBody] SystemDefault systemDefault)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(systemDefault.SettingKey))
                    return BadRequest(new { error = "Setting key is required" });

                if (string.IsNullOrWhiteSpace(systemDefault.SettingValue))
                    return BadRequest(new { error = "Setting value is required" });

                var result = await _systemDefaultRepository.AddOrUpdateAsync(systemDefault);
                _logger.LogInformation("System default {SettingKey} updated by user", systemDefault.SettingKey);
                
                return CreatedAtAction(nameof(GetByKey), new { settingKey = result.SettingKey }, result);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error adding/updating system default {SettingKey}", systemDefault.SettingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Update system default value
        /// </summary>
        [HttpPut("{settingKey}")]
        public async Task<ActionResult> UpdateValue(string settingKey, [FromBody] UpdateValueRequest request)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(request.NewValue))
                    return BadRequest(new { error = "New value is required" });

                var success = await _systemDefaultRepository.UpdateValueAsync(settingKey, request.NewValue, request.FallbackValue);
                if (!success)
                    return NotFound(new { error = $"Setting '{settingKey}' not found" });

                _logger.LogInformation("System default {SettingKey} value updated by user", settingKey);
                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error updating system default value {SettingKey}", settingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Delete system default
        /// </summary>
        [HttpDelete("{settingKey}")]
        public async Task<ActionResult> Delete(string settingKey)
        {
            try
            {
                var success = await _systemDefaultRepository.DeleteAsync(settingKey);
                if (!success)
                    return NotFound(new { error = $"Setting '{settingKey}' not found" });

                _logger.LogInformation("System default {SettingKey} deleted by user", settingKey);
                return NoContent();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error deleting system default {SettingKey}", settingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Validate all critical settings have valid values
        /// </summary>
        [HttpGet("validate")]
        public async Task<ActionResult<object>> ValidateCriticalSettings()
        {
            try
            {
                var (IsValid, MissingSettings) = await _systemDefaultRepository.ValidateCriticalSettingsAsync();
                
                return Ok(new
                {
                    isValid = IsValid,
                    missingSettings = MissingSettings,
                    totalMissing = MissingSettings.Count
                });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error validating critical system defaults");
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Initialize default system settings
        /// </summary>
        [HttpPost("initialize")]
        public async Task<ActionResult> InitializeDefaults()
        {
            try
            {
                await _systemDefaultRepository.InitializeDefaultsAsync();
                _logger.LogInformation("System defaults initialized by admin user");
                return Ok(new { message = "System defaults initialized successfully" });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error initializing system defaults");
                return StatusCode(500, new { error = "Internal server error" });
            }
        }

        /// <summary>
        /// Check if setting exists
        /// </summary>
        [HttpGet("{settingKey}/exists")]
        public async Task<ActionResult<bool>> Exists(string settingKey)
        {
            try
            {
                var exists = await _systemDefaultRepository.ExistsAsync(settingKey);
                return Ok(new { exists, key = settingKey });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error checking if system default exists {SettingKey}", settingKey);
                return StatusCode(500, new { error = "Internal server error" });
            }
        }
    }

    /// <summary>
    /// Request model for updating system default value
    /// </summary>
    public class UpdateValueRequest
    {
        public string NewValue { get; set; } = string.Empty;
        public string? FallbackValue { get; set; }
    }
}
