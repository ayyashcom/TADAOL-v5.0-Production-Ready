using Microsoft.AspNetCore.Mvc;
using TradingContext.Application.Features.PlaceOrder;

namespace TradingContext.API.Endpoints;

public static class PlaceOrderEndpoint
{
    public static void MapPlaceOrderEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapPost("/api/trading/orders", async (
            PlaceOrderCommand command,
            IMediator mediator,
            CancellationToken cancellationToken) =>
        {
            var result = await mediator.Send(command, cancellationToken);
            return Results.Ok(result);
        })
        .WithName("PlaceOrder")
        .WithTags("Trading")
        .Produces<PlaceOrderResponse>(StatusCodes.Status200OK)
        .ProducesProblem(StatusCodes.Status400BadRequest)
        .ProducesProblem(StatusCodes.Status500InternalServerError)
        .WithSummary("Place a new trading order")
        .WithDescription("Places a new order for the specified account with the given parameters.");
    }
}
