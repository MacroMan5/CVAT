@echo off
title CVAT Setup
color 0A

echo ============================================
echo     CVAT + Nuclio - One-Click Setup
echo ============================================
echo.

set "ROOT=%~dp0"

:: Check Docker
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Docker is not running. Please start Docker Desktop first.
    pause
    exit /b 1
)

:: Clone CVAT if not present
if not exist "%ROOT%cvat" (
    echo [1/3] Cloning official CVAT repository...
    git clone https://github.com/cvat-ai/cvat.git "%ROOT%cvat"
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to clone CVAT.
        pause
        exit /b 1
    )
    echo       OK!
    echo.
) else (
    echo [1/3] CVAT already cloned, skipping.
    echo.
)

:: Copy overlay files
echo [2/3] Applying overlay configuration...
copy /Y "%ROOT%overlay\docker-compose.override.yml" "%ROOT%cvat\docker-compose.override.yml" >nul
if not exist "%ROOT%cvat\dockerfiles" mkdir "%ROOT%cvat\dockerfiles"
copy /Y "%ROOT%overlay\dockerfiles\nuclio-dashboard.Dockerfile" "%ROOT%cvat\dockerfiles\nuclio-dashboard.Dockerfile" >nul
echo       OK!
echo.

:: Build Nuclio image
echo [3/3] Building custom Nuclio image...
cd /d "%ROOT%cvat"
docker compose build nuclio
if %errorlevel% neq 0 (
    echo [ERROR] Nuclio build failed.
    pause
    exit /b 1
)
echo       OK!
echo.

echo ============================================
echo   Setup complete!
echo.
echo   Run launch-cvat.bat to start CVAT.
echo   CVAT will be at http://localhost:8080
echo   Nuclio dashboard at http://localhost:8070
echo ============================================
pause
