using Tadaol.Domain.Entities;

namespace Tadaol.Domain.Interfaces
{
    /// <summary>
    /// Repository interface for MarketData entity
    /// </summary>
    public interface IMarketDataRepository
    {
        Task<MarketData?> GetByIdAsync(Guid id, CancellationToken ct = default);
        Task<MarketData?> GetLatestAsync(string symbol, CancellationToken ct = default);
        Task<IEnumerable<MarketData>> GetBySymbolAsync(string symbol, CancellationToken ct = default);
        Task<IEnumerable<MarketData>> GetHistoryAsync(string symbol, DateTime startDate, DateTime endDate, CancellationToken ct = default);
        Task<MarketData> AddAsync(MarketData marketData, CancellationToken ct = default);
        Task<MarketData> UpdateAsync(MarketData marketData, CancellationToken ct = default);
        Task DeleteAsync(Guid id, CancellationToken ct = default);
        Task<IEnumerable<MarketData>> GetPagedAsync(int page, int pageSize, string? symbol = null, CancellationToken ct = default);
        Task<int> CountAsync(string? symbol = null, CancellationToken ct = default);
        Task<IEnumerable<MarketData>> GetByDateRangeAsync(DateTime startDate, DateTime endDate, CancellationToken ct = default);
    }
}
