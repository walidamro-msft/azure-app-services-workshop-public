# Workshop API: .NET Track

ASP.NET Core minimal API for the Azure App Service workshop labs. It targets .NET 10 and runs on the `DOTNETCORE:10.0` Linux runtime.

## Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0)
- VS Code with the **C# Dev Kit** and **Azure App Service** extensions

Check the SDK:

```powershell
dotnet --version
```

The version must start with `10.`.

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

Deploy the `publish` folder, not this source folder. In VS Code, right-click `publish` and choose **Deploy to Web App**.

## Routes

| Route | Behavior |
| --- | --- |
| `/` | Track, version, stage, and instance name |
| `/health` | HTTP 200 with `status: ok` |
| `/work` | About 2 seconds of CPU work |
| `/fail` | Intentional HTTP 500 |
| `/blob` | Reads `workshop/message.txt` with managed identity (Lab 04) |
| `/configuration-status` | Reports whether the Key Vault reference resolved (Lab 04) |
