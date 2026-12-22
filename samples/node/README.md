# Workshop API: Node.js Track

Express API for the Azure App Service workshop labs. It runs on the `NODE:24-lts` Linux runtime.

## Prerequisites

- [Node.js 24 LTS](https://nodejs.org/) with npm
- Choose one deployment path in Lab 01: VS Code with **Azure App Service**, or Azure Developer CLI (`azd` 1.40.2 or later).

Check the runtime:

```powershell
node --version
```

The output must be `v24` or later.

## Build and Run Locally

JavaScript has no compile step. "Building" means installing the dependencies listed in `package.json`. Run these commands from this folder (the one that contains `server.js`):

```powershell
npm install
npm start
```

Expect `Workshop API listening on http://localhost:5000`. Set the `PORT` environment variable to use another port.

In a second terminal, test the routes:

```powershell
Invoke-RestMethod http://localhost:5000/health
Invoke-RestMethod http://localhost:5000/
Measure-Command { Invoke-RestMethod http://localhost:5000/work } | Select-Object TotalSeconds
```

`/work` takes about 2 seconds of CPU on a worker thread, so `/health` stays responsive while it runs. `/fail` returns HTTP 500 on purpose. `/blob` returns HTTP 503 until you complete Lab 04. Stop the app with <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Deploy to App Service

Deploy `server.js`, `package.json`, and the generated `package-lock.json` using your selected Lab 01 deployment tab. Keep `node_modules` and `.azure` local. With `SCM_DO_BUILD_DURING_DEPLOYMENT=true`, App Service runs `npm install` during deployment and starts the app with `npm start` on the port in `PORT`.

Application Insights uses the App Service Node.js agent (Lab 02), so the app has no telemetry package. Do not add one, or telemetry is duplicated.

## Routes

| Route | Behavior |
| --- | --- |
| `/` | Track, version, stage, and instance name |
| `/health` | HTTP 200 with `status: ok` |
| `/work` | About 2 seconds of CPU work |
| `/fail` | Intentional HTTP 500 |
| `/blob` | Reads `workshop/message.txt` with managed identity (Lab 04) |
| `/configuration-status` | Reports whether the Key Vault reference resolved (Lab 04) |
