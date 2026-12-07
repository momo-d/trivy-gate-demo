# Base image is a single ARG so the demo changes one line:
#   clean PR  -> aspnet:8.0 (default below)
#   vulnerable PR -> aspnet:6.0 (EOL, known HIGH/CRITICAL CVEs)
ARG RUNTIME_IMAGE=mcr.microsoft.com/dotnet/aspnet:8.0
ARG SDK_IMAGE=mcr.microsoft.com/dotnet/sdk:8.0

FROM ${SDK_IMAGE} AS build
WORKDIR /src
COPY src/ ./
RUN dotnet publish App.csproj -c Release -o /app/publish --no-self-contained

FROM ${RUNTIME_IMAGE} AS final
#added apt-get update and upgrade to fix vulnerabilities in base image 
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
COPY --from=build /app/publish .
USER app
ENTRYPOINT ["dotnet", "App.dll"]