# Multi-stage Dockerfile for TADAOL Platform - API
# Targets: .NET 9
# Best practices: Security, minimal image size, caching optimization

# Stage 1: Build
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS builder

WORKDIR /src

# Set environment variables for build
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1
ENV DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1
ENV DOTNET_EnableWriteXorExecute=0

# Copy solution file first
COPY ["TadaolTradingPlatform.sln", "./"]

# Copy all project files (src/)
COPY ["src/Tadaol.Domain/Tadaol.Domain.csproj", "src/Tadaol.Domain/"]
COPY ["src/Tadaol.AI/Tadaol.AI.csproj", "src/Tadaol.AI/"]
COPY ["src/Tadaol.Infrastructure/Tadaol.Infrastructure.csproj", "src/Tadaol.Infrastructure/"]
COPY ["src/Tadaol.Application/Tadaol.Application.csproj", "src/Tadaol.Application/"]
COPY ["src/Tadaol.API/Tadaol.API.csproj", "src/Tadaol.API/"]
COPY ["src/Tadaol.Backtest/Tadaol.Backtest.csproj", "src/Tadaol.Backtest/"]
COPY ["src/SharedKernel/SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/AiContext/AiContext.csproj", "src/AiContext/"]
COPY ["src/TradingContext/TradingContext.csproj", "src/TradingContext/"]
COPY ["src/UserContext/UserContext.csproj", "src/UserContext/"]

# Copy test projects
COPY ["tests/Tadaol.Domain.Tests/Tadaol.Domain.Tests.csproj", "tests/Tadaol.Domain.Tests/"]
COPY ["tests/Tadaol.AI.Tests/Tadaol.AI.Tests.csproj", "tests/Tadaol.AI.Tests/"]
COPY ["tests/Tadaol.Infrastructure.Tests/Tadaol.Infrastructure.Tests.csproj", "tests/Tadaol.Infrastructure.Tests/"]
COPY ["tests/Tadaol.Application.Tests/Tadaol.Application.Tests.csproj", "tests/Tadaol.Application.Tests/"]
COPY ["tests/Tadaol.API.IntegrationTests/Tadaol.API.IntegrationTests.csproj", "tests/Tadaol.API.IntegrationTests/"]

# Restore dependencies with retry logic
RUN dotnet restore "TadaolTradingPlatform.sln" --verbosity minimal || \
    (echo "First restore failed, retrying..." && sleep 5 && dotnet restore "TadaolTradingPlatform.sln" --verbosity minimal) || \
    (echo "Second restore failed, retrying once more..." && sleep 10 && dotnet restore "TadaolTradingPlatform.sln" --verbosity minimal)

# Copy all source code
COPY ["src/", "src/"]
COPY ["tests/", "tests/"]

# Build (Release mode for production)
RUN dotnet build "TadaolTradingPlatform.sln" -c Release --no-restore --verbosity minimal

# Publish API
RUN dotnet publish "src/Tadaol.API/Tadaol.API.csproj" -c Release -o /app/publish --no-build --no-restore

# Stage 2: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS runtime

WORKDIR /app

# Install curl and other utilities for health checks
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*

# Copy published app from builder
COPY --from=builder /app/publish .

# Create non-root user for security
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

# Expose ports
EXPOSE 7001

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:7001/health || exit 1

# Environment variables
ENV ASPNETCORE_URLS=http://+:7001
ENV ASPNETCORE_ENVIRONMENT=Production
ENV DOTNET_EnableDiagnostics=0
ENV DOTNET_ReadyToRun=true
ENV DOTNET_TieredCompilation=true
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1

# Entrypoint
ENTRYPOINT ["dotnet", "Tadaol.API.dll"]
