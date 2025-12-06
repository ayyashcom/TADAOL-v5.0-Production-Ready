using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;
using Tadaol.Infrastructure.Persistence;

namespace Tadaol.Infrastructure.Persistence
{
    /// <summary>
    /// Design-time DbContext factory for Entity Framework Core migrations
    /// </summary>
    public class TadaolDbContextFactory : IDesignTimeDbContextFactory<TadaolDbContext>
    {
        public TadaolDbContext CreateDbContext(string[] args)
        {
            var optionsBuilder = new DbContextOptionsBuilder<TadaolDbContext>();
            
            // Get connection from environment or use default SQL Server
            var connectionString = Environment.GetEnvironmentVariable("DB_CONNECTION") 
                ?? "Server=localhost\\SQLEXPRESS;Database=tadaol_db;Trusted_Connection=True;MultipleActiveResultSets=true;TrustServerCertificate=true";
                
            optionsBuilder.UseSqlServer(connectionString);
            
            return new TadaolDbContext(optionsBuilder.Options);
        }
    }
}
