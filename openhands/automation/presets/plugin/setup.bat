@echo off
REM Install the OpenHands SDK from PyPI into an isolated virtual environment.
REM Windows counterpart of setup.sh (the automation service runs the dispatch
REM command via cmd.exe on Windows, so a .bat is required for presets there).
setlocal
set "PYTHON_JSON=python"

where python3 >nul 2>nul
if %errorlevel%==0 set "PYTHON_JSON=python3"
if "%PYTHON_JSON%"=="python" (
    where python >nul 2>nul
    if %errorlevel%==0 set "PYTHON_JSON=python"
)

echo [setup] Fetching SDK version from automation service
set "SDK_VERSION="
for /f "usebackq delims=" %%i in (`%PYTHON_JSON% -c "import sys, json, urllib.request; print(json.load(urllib.request.urlopen('%AUTOMATION_API_URL%/sdk-version'))['version'])"`) do set "SDK_VERSION=%%i"
if "%SDK_VERSION%"=="" (
    echo [setup] ERROR: Failed to fetch SDK version from %AUTOMATION_API_URL%/sdk-version 1>&2
    exit /b 1
)

echo [setup] Creating isolated virtual environment
uv venv .venv --python ">=3.12" --quiet
if errorlevel 1 exit /b 1

echo [setup] Installing OpenHands SDK from PyPI (version: %SDK_VERSION%)
uv pip install --quiet "openhands-sdk==%SDK_VERSION%" "openhands-tools==%SDK_VERSION%" "openhands-workspace==%SDK_VERSION%"
if errorlevel 1 exit /b 1

echo [setup] Done
endlocal