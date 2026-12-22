# Workshop API: .NET Track

ASP.NET Core minimal API for the Azure App Service workshop labs. It targets .NET 11 and runs on the `dotnet:11` Linux runtime.

## Prerequisites

- [.NET 11 SDK](https://dotnet.microsoft.com/download/dotnet/11.0)
- Choose one deployment path in Lab 01: VS Code with **C# Dev Kit** and **Azure App Service**, or Azure Developer CLI (`azd` 1.40.2 or later).

Check the SDK:

```powershell
dotnet --version
```

The version must start with `11.`.

## Build and Run Locally

Run these commands from this folder (the one that contains `WorkshopApi.csproj`):

```powershell
dotnet restore
dotnet build --configuration Release
dotnet run --no-launch-profile --urls http://localhost:5000
```

In a second terminal, test the routes:

```powershell
Invoke-RestMethod http://localhost:5000/health
Invoke-RestMethod http://localhost:5000/
Measure-Command { Invoke-RestMethod http://localhost:5000/work } | Select-Object TotalSeconds
```

`/work` takes about 2 seconds. `/fail` returns HTTP 500 on purpose. `/blob` returns HTTP 503 until you complete Lab 04. Stop the app with <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Publish for App Service

```powershell
dotnet publish --configuration Release --output .\publish
```

Use only the contents of `publish` for deployment. Follow the selected Lab 01 deployment tab. Keep `.azure` local and never upload the project root.

## Telemetry

App Service's no-code Application Insights agent supports only .NET LTS releases, and .NET 11 is a Standard Term Support (STS) release. The app therefore uses the in-code [Microsoft OpenTelemetry Distro](https://learn.microsoft.com/azure/azure-monitor/app/opentelemetry-enable?tabs=aspnetcore) (`Microsoft.OpenTelemetry`). It sends telemetry only when the `APPLICATIONINSIGHTS_CONNECTION_STRING` app setting exists, which you add in Lab 02. Do not also enable the App Service agent.

## Routes

| Route | Behavior |
| --- | --- |
| `/` | Track, version, stage, and instance name |
| `/health` | HTTP 200 with `status: ok` |
| `/work` | About 2 seconds of CPU work |
| `/fail` | Intentional HTTP 500 |
| `/blob` | Reads `workshop/message.txt` with managed identity (Lab 04) |
| `/configuration-status` | Reports whether the Key Vault reference resolved (Lab 04) |
