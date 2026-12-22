# Workshop API: Python Track

Flask API for the Azure App Service workshop labs. It runs on the `PYTHON:3.13` Linux runtime with Gunicorn.

## Prerequisites

- [Python 3.13](https://www.python.org/downloads/)
- Choose one deployment path in Lab 01: VS Code with **Python** and **Azure App Service**, or Azure Developer CLI (`azd` 1.40.2 or later).

Check the interpreter:

```powershell
py -3.13 --version
```

On macOS or Linux, use `python3.13 --version`.

## Build and Run Locally

Python has no compile step. "Building" means creating a virtual environment and installing the dependencies. Run these commands from this folder (the one that contains `app.py`):

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m flask --app app run --port 5000
```

On macOS or Linux, use `python3.13 -m venv .venv` and `.venv/bin/python` instead of `.\.venv\Scripts\python.exe`.

In a second terminal, test the routes:

```powershell
Invoke-RestMethod http://localhost:5000/health
Invoke-RestMethod http://localhost:5000/
Measure-Command { Invoke-RestMethod http://localhost:5000/work } | Select-Object TotalSeconds
```

`/work` takes about 2 seconds. `/fail` returns HTTP 500 on purpose. `/blob` returns HTTP 503 until you complete Lab 04. Stop the app with <kbd>Ctrl</kbd>+<kbd>C</kbd>.

## Deploy to App Service

Deploy only `app.py` and `requirements.txt` using your selected Lab 01 deployment tab. Keep `.azure` local. App Service installs `requirements.txt` during deployment when the app setting `SCM_DO_BUILD_DURING_DEPLOYMENT=true` is set, and starts the app with:

```text
gunicorn --bind=0.0.0.0:8000 --workers=1 --threads=4 --timeout=120 app:app
```

Do not deploy `.venv` or `__pycache__`.

## Routes

| Route | Behavior |
| --- | --- |
| `/` | Track, version, stage, and instance name |
| `/health` | HTTP 200 with `status: ok` |
| `/work` | About 2 seconds of CPU work |
| `/fail` | Intentional HTTP 500 |
| `/blob` | Reads `workshop/message.txt` with managed identity (Lab 04) |
| `/configuration-status` | Reports whether the Key Vault reference resolved (Lab 04) |
