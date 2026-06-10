FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY FeelSpectrum.sln .
COPY src/FeelSpectrum.Core/FeelSpectrum.Core.csproj src/FeelSpectrum.Core/
COPY src/FeelSpectrum.Infrastructure/FeelSpectrum.Infrastructure.csproj src/FeelSpectrum.Infrastructure/
COPY src/FeelSpectrum.API/FeelSpectrum.API.csproj src/FeelSpectrum.API/
RUN dotnet restore

COPY . .
RUN dotnet publish src/FeelSpectrum.API -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_URLS=http://+:5000
EXPOSE 5000

ENTRYPOINT ["dotnet", "FeelSpectrum.API.dll"]
