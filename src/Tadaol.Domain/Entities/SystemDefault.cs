namespace Tadaol.Domain.Entities
{
    /// <summary>
    /// System-wide default settings for multi-tenant platform
    /// Serves as single source of truth for system configuration
    /// </summary>
    public class SystemDefault
    {
        public Guid Id { get; set; }
        
        /// <summary>
        /// Unique key for setting
        /// </summary>
        public string SettingKey { get; set; } = string.Empty;
        
        /// <summary>
        /// Setting value
        /// </summary>
        public string SettingValue { get; set; } = string.Empty;
        
        /// <summary>
        /// Fallback value to prevent failures
        /// </summary>
        public string? FallbackValue { get; set; }
        
        /// <summary>
        /// Setting type (string, number, boolean, json)
        /// </summary>
        public SettingType SettingType { get; set; } = SettingType.String;
        
        /// <summary>
        /// Description of setting
        /// </summary>
        public string? Description { get; set; }
        
        /// <summary>
        /// Category (general, security, trading, ai)
        /// </summary>
        public SettingCategory Category { get; set; } = SettingCategory.General;
        
        /// <summary>
        /// Whether this setting is critical for system operation
        /// </summary>
        public bool IsCritical { get; set; } = false;
        
        /// <summary>
        /// Whether this setting is encrypted
        /// </summary>
        public bool IsEncrypted { get; set; } = false;
        
        /// <summary>
        /// When setting was created
        /// </summary>
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        
        /// <summary>
        /// When setting was last updated
        /// </summary>
        public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
        
        // Parameterless constructor for EF Core
        protected SystemDefault() { }
        
        public SystemDefault(string settingKey, string settingValue, 
            SettingType settingType = SettingType.String, 
            SettingCategory category = SettingCategory.General,
            string? description = null, string? fallbackValue = null,
            bool isCritical = false, bool isEncrypted = false)
        {
            if (string.IsNullOrWhiteSpace(settingKey))
                throw new ArgumentException("Setting key cannot be empty", nameof(settingKey));
            
            if (string.IsNullOrWhiteSpace(settingValue))
                throw new ArgumentException("Setting value cannot be empty", nameof(settingValue));
            
            SettingKey = settingKey;
            SettingValue = settingValue;
            SettingType = settingType;
            Category = category;
            Description = description;
            FallbackValue = fallbackValue;
            IsCritical = isCritical;
            IsEncrypted = isEncrypted;
            CreatedAt = DateTime.UtcNow;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Update setting value
        /// </summary>
        public void UpdateValue(string newValue, string? fallbackValue = null)
        {
            if (string.IsNullOrWhiteSpace(newValue))
                throw new ArgumentException("New value cannot be empty", nameof(newValue));
            
            SettingValue = newValue;
            if (!string.IsNullOrEmpty(fallbackValue))
                FallbackValue = fallbackValue;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get effective value (with fallback)
        /// </summary>
        public string GetEffectiveValue()
        {
            // Return the explicit setting value if present; otherwise use the fallback or empty string
            if (!string.IsNullOrEmpty(SettingValue))
                return SettingValue;

            return FallbackValue ?? string.Empty;
        }
        
        /// <summary>
        /// Check if setting has valid value
        /// </summary>
        public bool HasValidValue()
        {
            return !string.IsNullOrEmpty(GetEffectiveValue());
        }
        
        /// <summary>
        /// Get value as boolean
        /// </summary>
        public bool GetAsBoolean()
        {
            var value = GetEffectiveValue();
            return bool.TryParse(value, out var result) ? result : false;
        }
        
        /// <summary>
        /// Get value as integer
        /// </summary>
        public int GetAsInteger()
        {
            var value = GetEffectiveValue();
            return int.TryParse(value, out var result) ? result : 0;
        }
        
        /// <summary>
        /// Get value as decimal
        /// </summary>
        public decimal GetAsDecimal()
        {
            var value = GetEffectiveValue();
            return decimal.TryParse(value, out var result) ? result : 0m;
        }
        
        /// <summary>
        /// Get value as double
        /// </summary>
        public double GetAsDouble()
        {
            var value = GetEffectiveValue();
            return double.TryParse(value, out var result) ? result : 0.0;
        }
        
        /// <summary>
        /// Mark setting as critical
        /// </summary>
        public void MarkAsCritical()
        {
            IsCritical = true;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Mark setting as encrypted
        /// </summary>
        public void MarkAsEncrypted()
        {
            IsEncrypted = true;
            UpdatedAt = DateTime.UtcNow;
        }
        
        /// <summary>
        /// Get setting summary
        /// </summary>
        public SystemDefaultSummary GetSummary()
        {
            return new SystemDefaultSummary
            {
                SettingKey = SettingKey,
                SettingType = SettingType.ToString(),
                Category = Category.ToString(),
                Description = Description,
                IsCritical = IsCritical,
                IsEncrypted = IsEncrypted,
                HasValidValue = HasValidValue(),
                UpdatedAt = UpdatedAt
            };
        }
    }
    
    /// <summary>
    /// Setting types
    /// </summary>
    public enum SettingType
    {
        String,
        Integer,
        Decimal,
        Boolean,
        Json,
        Encrypted
    }
    
    /// <summary>
    /// Setting categories
    /// </summary>
    public enum SettingCategory
    {
        General,
        Security,
        Trading,
        Risk,
        AI,
        Notifications,
        Database,
        System
    }
    
    /// <summary>
    /// Summary of system default setting
    /// </summary>
    public class SystemDefaultSummary
    {
        public string SettingKey { get; set; } = string.Empty;
        public string SettingType { get; set; } = string.Empty;
        public string Category { get; set; } = string.Empty;
        public string? Description { get; set; }
        public bool IsCritical { get; set; }
        public bool IsEncrypted { get; set; }
        public bool HasValidValue { get; set; }
        public DateTime UpdatedAt { get; set; }
        public int TotalSettings { get; set; }
        public int CriticalSettings { get; set; }
        public DateTime LastUpdated { get; set; }
    }
}
