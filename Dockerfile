# Base image is a single ARG so the demo changes one line:
#   clean PR  -> aspnet:8.0 (default below)
#   vulnerable PR -> aspnet:6.0 (EOL, known HIGH/CRITICAL CVEs)
# demo Mercor
ARG RUNTIME_IMAGE=mcr.microsoft.com/dotnet/aspnet:6.0@sha256:e70c493f8af7f95bf459cb2b15c7e7a6173228929c2b7a9a6836b19377890e78
ARG SDK_IMAGE=mcr.microsoft.com/dotnet/sdk:8.0

FROM ${SDK_IMAGE} AS build
WORKDIR /src
COPY src/ ./
RUN dotnet publish App.csproj -c Release -o /app/publish --no-self-contained

FROM ${RUNTIME_IMAGE} AS final
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
COPY --from=build /app/publish .
USER app
ENTRYPOINT ["dotnet", "App.dll"]