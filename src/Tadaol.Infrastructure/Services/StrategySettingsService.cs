using Microsoft.EntityFrameworkCore;
using Tadaol.Domain.Entities;
using Tadaol.Domain.Interfaces;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Services
{
    /// <summary>
    /// Service for managing strategy settings
    /// </summary>
    public class StrategySettingsService : IStrategySettingsService
    {
        private readonly TadaolDbContext _context;

        public StrategySettingsService(TadaolDbContext context)
        {
            _context = context;
        }

        public async Task<StrategySettings?> GetByUserAndAccountAsync(string userId, Guid accountId)
        {
            return await _context.StrategySettings
                .FirstOrDefaultAsync(s => s.UserId == userId && s.AccountId == accountId);
        }

        public async Task<StrategySettings> SaveAsync(StrategySettings settings)
        {
            if (!Validate(settings))
            {
                throw new ArgumentException("Invalid strategy settings");
            }

            var existing = await GetByUserAndAccountAsync(settings.UserId, settings.AccountId);
            
            if (existing != null)
            {
                // Update existing
                existing.ClassName = settings.ClassName;
                existing.Name = settings.Name;
                existing.Timeframe = settings.Timeframe;
                existing.EmaShortPeriod = settings.EmaShortPeriod;
                existing.EmaLongPeriod = settings.EmaLongPeriod;
                existing.RequiredDataPoints = settings.RequiredDataPoints;
                existing.IsExpertMode = settings.IsExpertMode;
                existing.UpdateTimestamp();
                
                await _context.SaveChangesAsync();
                return existing;
            }
            else
            {
                // Create new
                settings.Id = Guid.NewGuid();
                settings.CreatedAt = DateTime.UtcNow;
                settings.UpdatedAt = DateTime.UtcNow;
                
                _context.StrategySettings.Add(settings);
                await _context.SaveChangesAsync();
                return settings;
            }
        }

        public async Task<bool> DeleteAsync(Guid id)
        {
            var settings = await _context.StrategySettings.FindAsync(id);
            if (settings == null)
                return false;

            _context.StrategySettings.Remove(settings);
            await _context.SaveChangesAsync();
            return true;
        }

        public bool Validate(StrategySettings settings)
        {
            return settings != null &&
                   !string.IsNullOrWhiteSpace(settings.UserId) &&
                   settings.AccountId != Guid.Empty &&
                   !string.IsNullOrWhiteSpace(settings.ClassName) &&
                   !string.IsNullOrWhiteSpace(settings.Name) &&
                   !string.IsNullOrWhiteSpace(settings.Timeframe) &&
                   settings.EmaShortPeriod > 0 &&
                   settings.EmaLongPeriod > 0 &&
                   settings.EmaShortPeriod < settings.EmaLongPeriod &&
                   settings.RequiredDataPoints > 0;
        }
    }
}
