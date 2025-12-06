@echo off
title TADAOL v5.0 - Stop Services

echo ========================================
echo TADAOL v5.0 - Stopping Services
echo ========================================
echo.

echo [INFO] Stopping TADAOL services...

:: Stop .NET processes
echo [1/3] Stopping Backend (.NET processes)...
tasklist /fi "imagename eq dotnet.exe" | find "dotnet.exe" >nul
if %errorlevel% equ 0 (
    taskkill /f /im dotnet.exe >nul 2>&1
    echo [SUCCESS] Backend stopped
) else (
    echo [INFO] Backend was not running
)

:: Stop Node.js processes
echo [2/3] Stopping Frontend (Node.js processes)...
tasklist /fi "imagename eq node.exe" | find "node.exe" >nul
if %errorlevel% equ 0 (
    taskkill /f /im node.exe >nul 2>&1
    echo [SUCCESS] Frontend stopped
) else (
    echo [INFO] Frontend was not running
)

:: Stop processes on specific ports
echo [3/3] Checking ports...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":7001"') do (
    taskkill /f /pid %%a >nul 2>&1
    echo [INFO] Killed process on port 7001
)

for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":3000"') do (
    taskkill /f /pid %%a >nul 2>&1
    echo [INFO] Killed process on port 3000
)

echo.
echo ========================================
echo ALL SERVICES STOPPED
echo ========================================
echo.

:: Show final status
timeout /t 2 /nobreak >nul

:: Check if anything is still running
netstat -an | findstr ":7001" >nul 2>&1
if %errorlevel% equ 0 (
    echo [WARNING] Port 7001 still in use
) else (
    echo [SUCCESS] Port 7001 is free
)

netstat -an | findstr ":3000" >nul 2>&1
if %errorlevel% equ 0 (
    echo [WARNING] Port 3000 still in use
) else (
    echo [SUCCESS] Port 3000 is free
)

echo.
echo TADAOL services have been stopped successfully.
pause
