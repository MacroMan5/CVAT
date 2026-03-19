@echo off
title CVAT Launcher
color 0A

echo ============================================
echo           CVAT - Launching...
echo ============================================
echo.

set "ROOT=%~dp0"

:: Check setup
if not exist "%ROOT%cvat\docker-compose.override.yml" (
    echo [!] CVAT not set up yet. Run setup.bat first.
    pause
    exit /b 1
)

cd /d "%ROOT%cvat"

:: Check Docker is running
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Docker is not running. Starting Docker Desktop...
    start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    echo     Waiting for Docker...
    :wait_docker
    timeout /t 3 /nobreak >nul
    docker info >nul 2>&1
    if %errorlevel% neq 0 goto wait_docker
    echo     Docker is ready!
    echo.
)

:: Build Nuclio image if missing
docker image inspect cvat/nuclio-dashboard:1.13.0-docker29 >nul 2>&1
if %errorlevel% neq 0 (
    echo [1/4] Building Nuclio image ^(first launch^)...
    docker compose build nuclio
    if %errorlevel% neq 0 (
        echo [ERROR] Nuclio build failed.
        pause
        exit /b 1
    )
    echo       OK!
    echo.
)

:: Start CVAT
echo [2/4] Starting CVAT containers...
docker compose up -d
if %errorlevel% neq 0 (
    echo [ERROR] docker compose up failed.
    pause
    exit /b 1
)
echo       OK!
echo.

:: Wait for CVAT to be ready
echo [3/4] Waiting for CVAT to be ready...
:wait_cvat
timeout /t 2 /nobreak >nul
curl -s -o nul -w "%%{http_code}" http://localhost:8080/api/server/about | findstr "200" >nul 2>&1
if %errorlevel% neq 0 goto wait_cvat
echo       CVAT is ready!
echo.

:: Open browser
echo [4/4] Opening browser...
start "" "http://localhost:8080"
echo.

echo ============================================
echo   CVAT is running on http://localhost:8080
echo   Nuclio dashboard on http://localhost:8070
echo   Close this window to stop CVAT.
echo ============================================
echo.

:: Wait for user to close, then stop CVAT
pause
echo.
echo Stopping CVAT...
docker compose down
echo Done!
timeout /t 2 /nobreak >nul
