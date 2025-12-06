using MediatR;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;

namespace Tadaol.Application.Behaviors;

public class PerformanceMonitorBehavior<TRequest, TResponse> : IPipelineBehavior<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
{
    public async Task<TResponse> Handle(
        TRequest request, 
        RequestHandlerDelegate<TResponse> next, 
        CancellationToken cancellationToken)
    {
        var stopwatch = Stopwatch.StartNew();
        
        try
        {
            var response = await next();
            stopwatch.Stop();

            if (stopwatch.ElapsedMilliseconds > 100)
            {
                Console.WriteLine($"⚠️  Performance KPI Exceeded: {stopwatch.ElapsedMilliseconds}ms for {typeof(TRequest).Name}");
            }

            return response;
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            Console.WriteLine($"❌ Error in {typeof(TRequest).Name} after {stopwatch.ElapsedMilliseconds}ms: {ex.Message}");
            throw;
        }
    }
}
