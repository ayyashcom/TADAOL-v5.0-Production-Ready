FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080

FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy everything first
COPY . .

# Restore and build
RUN dotnet restore "./src/Tadaol.API/Tadaol.API.csproj"
WORKDIR "/src/src/Tadaol.API"
RUN dotnet build "Tadaol.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "Tadaol.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Tadaol.API.dll"]
